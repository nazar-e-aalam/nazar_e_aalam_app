import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'remote_fx_config.dart';

/// One scheduled animation from the server manifest.
class RemoteFxItem {
  final String id;
  final List<String> placements;

  /// Kept exactly as sent, because they are part of the signature.
  final String start;
  final String end;
  final String url;
  final String signature;

  /// `overlay` (above the screen), `banner` (top) or `replace` (covers it).
  final String mode;
  final bool loop;

  const RemoteFxItem({
    required this.id,
    required this.placements,
    required this.start,
    required this.end,
    required this.url,
    required this.signature,
    required this.mode,
    required this.loop,
  });

  static RemoteFxItem? fromJson(Object? json) {
    if (json is! Map) return null;
    final id = json['id'], url = json['url'], sig = json['sig'];
    final places = json['placements'];
    if (id is! String || url is! String || sig is! String || places is! List) {
      return null;
    }
    return RemoteFxItem(
      id: id,
      placements: places.map((e) => '$e').toList(),
      start: '${json['start']}',
      end: '${json['end']}',
      url: url,
      signature: sig,
      mode: '${json['mode'] ?? 'overlay'}',
      loop: json['loop'] == true,
    );
  }

  bool get expired {
    final until = DateTime.tryParse(end);
    return until == null || DateTime.now().isAfter(until);
  }

  bool get active {
    final from = DateTime.tryParse(start);
    return from != null && !expired && !DateTime.now().isBefore(from);
  }

  String get fileName {
    final safe = '$id-$signature'.replaceAll(RegExp(r'[^A-Za-z0-9]'), '');
    final short = safe.length > 80 ? safe.substring(safe.length - 80) : safe;
    return '$short.fx';
  }
}

/// Server driven animations (Eid, Ramadan and so on).
///
/// The server only ever sends data (an encrypted, signed Lottie file), never
/// code. Files stay encrypted on disk and are decrypted in memory.
class RemoteFx {
  RemoteFx._();
  static final RemoteFx instance = RemoteFx._();

  static const _manifestKey = 'remote_fx_manifest';
  static const _maxBytes = 3 * 1024 * 1024;

  /// Bumped whenever the set of animations changes.
  final ValueNotifier<int> revision = ValueNotifier(0);

  List<RemoteFxItem> _items = const [];
  Future<void>? _cacheLoad;

  bool get enabled =>
      RemoteFxConfig.manifestUrl.isNotEmpty &&
      RemoteFxConfig.aesKey.isNotEmpty &&
      RemoteFxConfig.publicKey.isNotEmpty;

  /// Reads the saved manifest only; no network.
  Future<void> loadCache() => _cacheLoad ??= _readCache();

  Future<void> _readCache() async {
    if (!enabled) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_manifestKey);
      if (raw != null) _apply(raw);
    } catch (e) {
      debugPrint('Animation cache unreadable: $e');
    }
  }

  void _apply(String raw) {
    final json = jsonDecode(raw);
    final list = json is Map ? json['items'] : null;
    if (list is! List) return;
    _items = list
        .map(RemoteFxItem.fromJson)
        .whereType<RemoteFxItem>()
        .toList();
    revision.value++;
  }

  RemoteFxItem? activeFor(String placement) {
    for (final item in _items) {
      if (item.active && item.placements.contains(placement)) return item;
    }
    return null;
  }

  Future<Directory> _folder() async {
    final base = await getApplicationSupportDirectory();
    return Directory('${base.path}/remote_fx').create(recursive: true);
  }

  /// Fetches the manifest and downloads anything not yet cached.
  Future<void> refresh() async {
    if (!enabled) return;
    await loadCache();
    try {
      final response = await http
          .get(Uri.parse(RemoteFxConfig.manifestUrl))
          .timeout(const Duration(seconds: 15));
      if (response.statusCode != 200) return;
      final raw = utf8.decode(response.bodyBytes);
      final json = jsonDecode(raw);
      final list = json is Map ? json['items'] : null;
      if (list is! List) return;

      final folder = await _folder();
      final keep = <String>{};
      for (final item
          in list.map(RemoteFxItem.fromJson).whereType<RemoteFxItem>()) {
        if (item.expired) continue;
        keep.add(item.fileName);
        final file = File('${folder.path}/${item.fileName}');
        if (await file.exists()) continue;
        await _download(item, file);
      }
      await for (final entry in folder.list()) {
        if (entry is File && !keep.contains(entry.uri.pathSegments.last)) {
          await entry.delete();
        }
      }
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_manifestKey, raw);
      _apply(raw);
    } catch (e) {
      debugPrint('Animation refresh failed: $e');
    }
  }

  Future<void> _download(RemoteFxItem item, File file) async {
    final uri = Uri.tryParse(item.url);
    if (uri == null || uri.scheme != 'https') return;
    try {
      final response = await http.get(uri).timeout(const Duration(seconds: 30));
      final bytes = response.bodyBytes;
      if (response.statusCode != 200 || bytes.length > _maxBytes) return;
      if (!await _verified(item, bytes)) return;
      await file.writeAsBytes(bytes, flush: true);
    } catch (e) {
      debugPrint('Animation ${item.id} not downloaded: $e');
    }
  }

  /// The signature covers the schedule as well as the file, so neither can be
  /// swapped or replayed on other dates.
  Future<bool> _verified(RemoteFxItem item, Uint8List bytes) async {
    final header = utf8.encode(
      '${item.id}|${item.placements.join(',')}|${item.start}|${item.end}|',
    );
    return Ed25519().verify(
      [...header, ...bytes],
      signature: Signature(
        base64Decode(item.signature),
        publicKey: SimplePublicKey(
          base64Decode(RemoteFxConfig.publicKey),
          type: KeyPairType.ed25519,
        ),
      ),
    );
  }

  /// The decrypted Lottie file, or null when missing or tampered with.
  Future<Uint8List?> open(RemoteFxItem item) async {
    try {
      final file = File('${(await _folder()).path}/${item.fileName}');
      if (!await file.exists()) return null;
      final bytes = await file.readAsBytes();
      if (!await _verified(item, bytes)) return null;
      final clear = await AesGcm.with256bits().decrypt(
        SecretBox.fromConcatenation(bytes, nonceLength: 12, macLength: 16),
        secretKey: SecretKey(base64Decode(RemoteFxConfig.aesKey)),
      );
      return Uint8List.fromList(clear);
    } catch (e) {
      debugPrint('Animation ${item.id} not opened: $e');
      return null;
    }
  }
}
