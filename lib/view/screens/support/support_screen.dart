import 'dart:async';
import 'dart:io';
import '../../../data/support/crash_reporter.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';
import '../../../data/support/support_service.dart';
import '../../base/custom_app_bar.dart';

class SupportScreen extends StatefulWidget {
  final bool compose;
  final String? ticketId;
  const SupportScreen({super.key, this.compose = false, this.ticketId});
  @override
  State<SupportScreen> createState() => _SupportScreenState();
}

class _SupportScreenState extends State<SupportScreen> {
  late Future<dynamic> reports;
  String filter = 'All';
  @override
  void initState() {
    super.initState();
    reports = SupportService.json('tickets');
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (widget.ticketId != null) {
        open(widget.ticketId!);
      } else if (widget.compose && SupportService.available) {
        create();
      }
    });
  }

  void reload() {
    if (mounted) {
      setState(() {
        reports = SupportService.json('tickets');
      });
    }
  }

  Future<void> create() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const _Composer()),
    );
    reload();
  }

  Future<void> open(String id) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => _Ticket(id: id)),
    );
    reload();
  }

  bool closed(dynamic item) => ['closed', 'resolved'].contains(item['status']);
  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: c.surface,
      appBar: CustomAppBar(title: 'Support', isBackButtonExist: true),
      body: SafeArea(
        child: FutureBuilder<dynamic>(
          future: reports,
          builder: (context, s) {
            final items = (s.data?['items'] as List?) ?? [];
            final visible = items
                .where(
                  (x) =>
                      filter == 'All' ||
                      (filter == 'Active' ? !closed(x) : closed(x)),
                )
                .toList();
            return RefreshIndicator(
              onRefresh: () async {
                reload();
                try {
                  await reports;
                } catch (_) {}
              },
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'HELP & FEEDBACK',
                              style: TextStyle(
                                color: c.primary,
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 2,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'We’re here for you.',
                              style: Theme.of(context).textTheme.headlineMedium
                                  ?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -1.2,
                                  ),
                            ),
                          ],
                        ),
                      ),
                      IconButton.filledTonal(
                        onPressed: () async {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => _Notifications(onOpen: open),
                            ),
                          );
                          reload();
                        },
                        icon: const Icon(Icons.notifications_none_rounded),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Report a problem, suggest an improvement or follow up with our team.',
                    style: TextStyle(color: c.onSurfaceVariant, height: 1.5),
                  ),
                  const SizedBox(height: 22),
                  InkWell(
                    borderRadius: BorderRadius.circular(28),
                    onTap: SupportService.available ? create : null,
                    child: Container(
                      padding: const EdgeInsets.all(22),
                      decoration: BoxDecoration(
                        color: c.primaryContainer,
                        borderRadius: BorderRadius.circular(28),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 56,
                            height: 56,
                            decoration: BoxDecoration(
                              color: c.primary,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Icon(
                              Icons.edit_note_rounded,
                              color: c.onPrimary,
                              size: 32,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Start a report',
                                  style: TextStyle(
                                    color: c.onPrimaryContainer,
                                    fontSize: 19,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                Text(
                                  'Tell us what happened',
                                  style: TextStyle(color: c.onPrimaryContainer),
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            Icons.arrow_forward_rounded,
                            color: c.onPrimaryContainer,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: _Metric(
                          label: 'Active reports',
                          value: items.where((x) => !closed(x)).length,
                          icon: Icons.forum_outlined,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _Metric(
                          label: 'Completed',
                          value: items.where(closed).length,
                          icon: Icons.task_alt_rounded,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 28),
                  Text(
                    'Your conversations',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final f in ['All', 'Active', 'Completed'])
                        ChoiceChip(
                          label: Text(f),
                          selected: filter == f,
                          onSelected: (_) => setState(() {
                            filter = f;
                          }),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (s.connectionState != ConnectionState.done)
                    const LinearProgressIndicator()
                  else if (s.hasError)
                    TextButton.icon(
                      onPressed: reload,
                      icon: const Icon(Icons.refresh),
                      label: Text(
                        SupportService.available
                            ? 'Could not load reports · Retry'
                            : 'Production authentication required',
                      ),
                    )
                  else if (visible.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 30),
                      child: Column(
                        children: [
                          Icon(
                            Icons.forum_outlined,
                            size: 44,
                            color: c.outline,
                          ),
                          const SizedBox(height: 12),
                          const Text('No conversations here yet.'),
                        ],
                      ),
                    ),
                  for (final item in visible)
                    TweenAnimationBuilder<double>(
                      key: ValueKey(item['id']),
                      tween: Tween(begin: 0, end: 1),
                      duration: const Duration(milliseconds: 320),
                      builder: (context, v, child) => Opacity(
                        opacity: v,
                        child: Transform.translate(
                          offset: Offset(0, 12 * (1 - v)),
                          child: child,
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Material(
                          color: c.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(22),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(22),
                            onTap: () => open(item['id'].toString()),
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Row(
                                children: [
                                  CircleAvatar(
                                    backgroundColor: c.secondaryContainer,
                                    child: Icon(
                                      closed(item)
                                          ? Icons.check_rounded
                                          : Icons.chat_bubble_outline_rounded,
                                      color: c.onSecondaryContainer,
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          item['title'].toString(),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w700,
                                            fontSize: 16,
                                          ),
                                        ),
                                        const SizedBox(height: 7),
                                        Text(
                                          item['status']
                                              .toString()
                                              .replaceAll('_', ' ')
                                              .toUpperCase(),
                                          style: TextStyle(
                                            color: c.primary,
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const Icon(Icons.chevron_right_rounded),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  const SizedBox(height: 20),
                  ExpansionTile(
                    title: const Text('Reliability & privacy'),
                    leading: const Icon(Icons.shield_outlined),
                    children: [
                      SwitchListTile(
                        title: const Text('Share critical crash diagnostics'),
                        value: CrashReporter.enabled,
                        onChanged: (v) async {
                          await CrashReporter.setConsent(v);
                          if (mounted) setState(() {});
                        },
                      ),
                      if (CrashReporter.testMode)
                        TextButton(
                          onPressed: () => unawaited(CrashReporter.test()),
                          child: const Text('Send controlled test report'),
                        ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  final String label;
  final int value;
  final IconData icon;
  const _Metric({required this.label, required this.value, required this.icon});
  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: c.surfaceContainerLow,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: c.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: c.primary),
          const SizedBox(height: 12),
          Text(
            '$value',
            style: Theme.of(
              context,
            ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          Text(label, style: TextStyle(color: c.onSurfaceVariant)),
        ],
      ),
    );
  }
}

class _Composer extends StatefulWidget {
  const _Composer();
  @override
  State<_Composer> createState() => _ComposerState();
}

class _ComposerState extends State<_Composer> {
  final title = TextEditingController(), description = TextEditingController();
  final files = <XFile>[];
  final requestId = const Uuid().v4();
  String category = 'bug';
  String? ticketId, error;
  bool busy = false, diagnostics = false;
  double progress = 0;
  String? titleError, descriptionError;
  @override
  void dispose() {
    title.dispose();
    description.dispose();
    super.dispose();
  }

  Future<void> pick() async {
    try {
      final selected = await ImagePicker().pickMultiImage(
        maxWidth: 2560,
        maxHeight: 2560,
        imageQuality: 90,
      );
      if (!mounted || busy) return;
      for (final f in selected) {
        if (await f.length() > 6 * 1024 * 1024) {
          if (mounted) {
            setState(() {
              error = 'Some images exceed 6 MiB.';
            });
          }
          continue;
        }
        if (!mounted || busy) return;
        if (files.length < 10 && !files.any((x) => x.path == f.path)) {
          files.add(f);
        }
      }
      if (mounted) setState(() {});
    } catch (e) {
      if (mounted) setState(() => error = 'Unable to select images.');
    }
  }

  Future<void> submit() async {
    if (busy) return;
    if (ticketId == null) {
      setState(() {
        titleError = title.text.trim().length < 3
            ? 'Title must contain at least 3 characters.'
            : null;
        descriptionError = description.text.trim().length < 5
            ? 'Description must contain at least 5 characters.'
            : null;
      });
      if (titleError != null || descriptionError != null) return;
    }
    setState(() {
      busy = true;
      error = null;
    });
    try {
      if (ticketId == null) {
        final r = await SupportService.json(
          'tickets',
          body: {
            'request_id': requestId,
            'category': category,
            'title': title.text.trim(),
            'description': description.text.trim(),
            if (diagnostics) 'diagnostics': await SupportService.diagnostics(),
          },
        );
        ticketId = r['id'].toString();
      }
      while (files.isNotEmpty) {
        await SupportService.json(
          'tickets/$ticketId/attachments',
          file: File(files.first.path),
          onProgress: (v) {
            if (mounted) {
              setState(() {
                progress = v;
              });
            }
          },
        );
        files.removeAt(0);
        if (mounted) {
          setState(() {
            progress = 0;
          });
        }
      }
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        setState(
          () => error = ticketId == null
              ? e.toString()
              : 'Report saved. Remaining attachments could not be uploaded. $e',
        );
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: CustomAppBar(title: 'New report', isBackButtonExist: true),
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            'Tell us what happened',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 6),
          const Text('Your report is private. Screenshots are optional.'),
          const SizedBox(height: 24),
          DropdownButtonFormField<String>(
            initialValue: category,
            decoration: const InputDecoration(labelText: 'Report type'),
            items: const [
              DropdownMenuItem(value: 'bug', child: Text('Bug report')),
              DropdownMenuItem(value: 'feature', child: Text('Suggestion')),
              DropdownMenuItem(
                value: 'content',
                child: Text('Content correction'),
              ),
              DropdownMenuItem(value: 'other', child: Text('Other')),
            ],
            onChanged: busy || ticketId != null
                ? null
                : (v) => setState(() => category = v!),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: title,
            enabled: !busy && ticketId == null,
            maxLength: 160,
            decoration: InputDecoration(
              labelText: 'Title',
              hintText: 'A short summary of the problem',
              errorText: titleError,
              border: const OutlineInputBorder(),
            ),
          ),
          TextField(
            controller: description,
            enabled: !busy && ticketId == null,
            maxLength: 8000,
            minLines: 5,
            maxLines: 10,
            decoration: InputDecoration(
              labelText: 'Description',
              hintText: 'Tell us what happened or what could improve',
              errorText: descriptionError,
              border: const OutlineInputBorder(),
              alignLabelWithHint: true,
            ),
          ),
          CheckboxListTile(
            value: diagnostics,
            onChanged: busy || ticketId != null
                ? null
                : (v) => setState(() => diagnostics = v ?? false),
            title: const Text('Include basic app diagnostics'),
            subtitle: diagnostics
                ? FutureBuilder<Map<String, dynamic>>(
                    future: SupportService.diagnostics(),
                    builder: (context, s) => Text(
                      s.hasData
                          ? s.data!.entries
                                .map(
                                  (e) =>
                                      '${e.key.replaceAll("_", " ")}: ${e.value}',
                                )
                                .join(' • ')
                          : s.hasError
                          ? 'Unable to load diagnostics'
                          : 'Collecting device information…',
                    ),
                  )
                : const Text(
                    'App version, device model, OS and theme. No personal identifiers.',
                  ),
          ),
          OutlinedButton.icon(
            onPressed: busy ? null : pick,
            icon: const Icon(Icons.add_photo_alternate_outlined),
            label: Text('Add images (${files.length}/10)'),
          ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final f in files)
                Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.file(
                        File(f.path),
                        width: 96,
                        height: 96,
                        fit: BoxFit.cover,
                      ),
                    ),
                    Positioned(
                      right: 0,
                      top: 0,
                      child: IconButton(
                        onPressed: busy
                            ? null
                            : () => setState(() => files.remove(f)),
                        icon: const Icon(Icons.cancel, color: Colors.white),
                      ),
                    ),
                  ],
                ),
            ],
          ),
          if (busy && ticketId != null && files.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              progress >= 1
                  ? 'Processing image on server…'
                  : 'Uploading image • ${(progress * 100).floor()}%',
            ),
            LinearProgressIndicator(value: progress >= 1 ? null : progress),
            const SizedBox(height: 8),
          ],
          if (error != null)
            Padding(
              padding: const EdgeInsets.all(8),
              child: Text(
                error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: busy ? null : submit,
            child: Text(
              busy
                  ? 'Submitting…'
                  : ticketId == null
                  ? 'Submit report'
                  : 'Retry attachments',
            ),
          ),
        ],
      ),
    ),
  );
}

class _Ticket extends StatefulWidget {
  final String id;
  const _Ticket({required this.id});
  @override
  State<_Ticket> createState() => _TicketState();
}

class _TicketState extends State<_Ticket> {
  Map<String, dynamic>? data;
  final reply = TextEditingController();
  final scroll = ScrollController();
  final pending = <XFile>[];
  double uploadProgress = 0;
  bool replySaved = false;
  Future<void> pickReply() async {
    try {
      final selected = await ImagePicker().pickMultiImage(
        maxWidth: 2560,
        maxHeight: 2560,
        imageQuality: 90,
      );
      for (final f in selected) {
        if (!mounted || busy) return;
        if (await f.length() > 6 * 1024 * 1024) {
          if (mounted) {
            setState(() {
              error = "Maximum 6 MiB per image";
            });
          }
          continue;
        }
        if (!mounted || busy) return;
        if (pending.length + ((data?["attachments"] as List?)?.length ?? 0) <
                10 &&
            !pending.any((x) => x.path == f.path)) {
          setState(() {
            pending.add(f);
          });
        }
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          error = "Unable to select images";
        });
      }
    }
  }

  Timer? timer;
  bool busy = false, loading = false;
  String? error;
  @override
  void initState() {
    super.initState();
    refresh();
    timer = Timer.periodic(const Duration(seconds: 15), (_) => refresh());
  }

  @override
  void dispose() {
    timer?.cancel();
    reply.dispose();
    scroll.dispose();
    super.dispose();
  }

  Future<void> refresh() async {
    if (loading || busy) return;
    loading = true;
    try {
      final result = await SupportService.json('tickets/${widget.id}');
      if (mounted) {
        setState(() {
          data = Map<String, dynamic>.from(result as Map);
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          error = e.toString();
        });
      }
    } finally {
      loading = false;
    }
  }

  Future<void> send() async {
    if (busy || loading || (reply.text.trim().isEmpty && pending.isEmpty)) {
      return;
    }
    setState(() {
      busy = true;
      error = null;
    });
    try {
      if (!replySaved && reply.text.trim().isNotEmpty) {
        final result = await SupportService.json(
          'tickets/${widget.id}/messages',
          body: {'body': reply.text.trim()},
        );
        replySaved = false;
        if (!mounted) return;
        setState(() {
          reply.clear();
          data = Map<String, dynamic>.from(result as Map);
        });
      }
      while (pending.isNotEmpty) {
        await SupportService.json(
          'tickets/${widget.id}/attachments',
          file: File(pending.first.path),
          onProgress: (v) {
            if (mounted) {
              setState(() {
                uploadProgress = v;
              });
            }
          },
        );
        pending.removeAt(0);
        if (!mounted) return;
        setState(() {
          uploadProgress = 0;
        });
      }
      replySaved = false;
      final result = await SupportService.json('tickets/${widget.id}');
      if (mounted) {
        setState(() {
          data = Map<String, dynamic>.from(result as Map);
        });
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && scroll.hasClients) {
            scroll.animateTo(
              scroll.position.maxScrollExtent,
              duration: const Duration(milliseconds: 350),
              curve: Curves.easeOutCubic,
            );
          }
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          error = e.toString();
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          busy = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final d = data;
    final c = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: CustomAppBar(title: 'Conversation', isBackButtonExist: true),
      body: SafeArea(
        child: d == null
            ? Center(
                child: error == null
                    ? const CircularProgressIndicator()
                    : TextButton(
                        onPressed: refresh,
                        child: const Text('Unable to load · Retry'),
                      ),
              )
            : Column(
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: c.surfaceContainerLow,
                      border: Border(
                        bottom: BorderSide(color: c.outlineVariant),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          d['title'].toString(),
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          d['status']
                              .toString()
                              .replaceAll('_', ' ')
                              .toUpperCase(),
                          style: TextStyle(
                            color: c.primary,
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: RefreshIndicator(
                      onRefresh: refresh,
                      child: ListView(
                        controller: scroll,
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.all(16),
                        children: [
                          _bubble(
                            context,
                            true,
                            d['description'].toString(),
                            d['created_at'],
                          ),
                          if ((d['attachments'] as List).isNotEmpty) ...[
                            Text(
                              'Shared images',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 10,
                              runSpacing: 10,
                              children: [
                                for (final a in d['attachments'] as List)
                                  _Attachment(
                                    key: ValueKey(a['id']),
                                    path:
                                        'tickets/${widget.id}/attachments/${a['id']}',
                                  ),
                              ],
                            ),
                          ],
                          const SizedBox(height: 16),
                          for (final m in d['messages'] as List)
                            _bubble(
                              context,
                              m['author'] == 'user',
                              m['body'].toString(),
                              m['created_at'],
                            ),
                        ],
                      ),
                    ),
                  ),
                  if (error != null)
                    Padding(
                      padding: const EdgeInsets.all(8),
                      child: Text(error!, style: TextStyle(color: c.error)),
                    ),
                  if (pending.isNotEmpty)
                    SizedBox(
                      height: 88,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.all(8),
                        children: [
                          for (final f in pending)
                            Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: Stack(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(14),
                                    child: Image.file(
                                      File(f.path),
                                      width: 72,
                                      height: 72,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                  Positioned(
                                    top: 0,
                                    right: 0,
                                    child: InkWell(
                                      onTap: busy
                                          ? null
                                          : () => setState(() {
                                              pending.remove(f);
                                            }),
                                      child: const Icon(
                                        Icons.cancel,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                  if (busy && pending.isNotEmpty) ...[
                    LinearProgressIndicator(value: uploadProgress),
                    Text(
                      uploadProgress >= 1
                          ? 'Processing image…'
                          : 'Uploading ${(uploadProgress * 100).round()}%',
                    ),
                  ],
                  if (!['closed', 'resolved'].contains(d['status']))
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: c.surface,
                        border: Border(
                          top: BorderSide(color: c.outlineVariant),
                        ),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          IconButton(
                            onPressed:
                                busy ||
                                    pending.length +
                                            (d["attachments"] as List).length >=
                                        10
                                ? null
                                : pickReply,
                            icon: const Icon(
                              Icons.add_photo_alternate_outlined,
                            ),
                          ),
                          Expanded(
                            child: TextField(
                              controller: reply,
                              enabled: !busy && !replySaved,
                              maxLength: 8000,
                              minLines: 1,
                              maxLines: 5,
                              decoration: InputDecoration(
                                hintText: 'Write a reply…',
                                counterText: '',
                                filled: true,
                                fillColor: c.surfaceContainerHighest,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(24),
                                  borderSide: BorderSide.none,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          IconButton.filled(
                            onPressed: busy || loading ? null : send,
                            icon: busy
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Icon(Icons.send_rounded),
                          ),
                        ],
                      ),
                    )
                  else
                    const Padding(
                      padding: EdgeInsets.all(16),
                      child: Text('This conversation is closed.'),
                    ),
                ],
              ),
      ),
    );
  }

  Widget _bubble(BuildContext context, bool own, String text, dynamic time) {
    final c = Theme.of(context).colorScheme;
    final date = DateTime.tryParse(time?.toString() ?? '')?.toLocal();
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Row(
        mainAxisAlignment: own
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!own) ...[
            CircleAvatar(
              backgroundColor: c.primaryContainer,
              child: Icon(Icons.support_agent, color: c.onPrimaryContainer),
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Column(
              crossAxisAlignment: own
                  ? CrossAxisAlignment.end
                  : CrossAxisAlignment.start,
              children: [
                Text(
                  own ? 'You' : 'Support team',
                  style: Theme.of(context).textTheme.labelMedium,
                ),
                const SizedBox(height: 5),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: own ? c.primaryContainer : c.surfaceContainerHighest,
                    borderRadius: BorderRadius.only(
                      topLeft: const Radius.circular(20),
                      topRight: const Radius.circular(20),
                      bottomLeft: Radius.circular(own ? 20 : 4),
                      bottomRight: Radius.circular(own ? 4 : 20),
                    ),
                  ),
                  child: SelectableText(
                    text,
                    style: TextStyle(
                      color: own ? c.onPrimaryContainer : c.onSurface,
                    ),
                  ),
                ),
                if (date != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 5),
                    child: Text(
                      '${date.day}/${date.month} · ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}',
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Attachment extends StatefulWidget {
  final String path;
  const _Attachment({super.key, required this.path});
  @override
  State<_Attachment> createState() => _AttachmentState();
}

class _AttachmentState extends State<_Attachment> {
  late var future = SupportService.request(widget.path);
  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: future,
    builder: (context, s) {
      final c = Theme.of(context).colorScheme;
      if (s.connectionState != ConnectionState.done) {
        return Container(
          width: 132,
          height: 132,
          decoration: BoxDecoration(
            color: c.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(18),
          ),
          child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
        );
      }
      if (!s.hasData || s.data!.statusCode != 200) {
        return SizedBox(
          width: 132,
          height: 132,
          child: TextButton.icon(
            onPressed: () => setState(() {
              future = SupportService.request(widget.path);
            }),
            icon: const Icon(Icons.refresh),
            label: const Text('Retry'),
          ),
        );
      }
      final bytes = s.data!.bodyBytes;
      return InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => Scaffold(
              backgroundColor: Colors.black,
              appBar: AppBar(
                backgroundColor: Colors.black,
                foregroundColor: Colors.white,
                title: const Text('Attachment'),
              ),
              body: Center(
                child: InteractiveViewer(
                  minScale: 0.5,
                  maxScale: 5,
                  child: Image.memory(bytes, fit: BoxFit.contain),
                ),
              ),
            ),
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: Stack(
            children: [
              Image.memory(
                bytes,
                width: 132,
                height: 132,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const SizedBox(
                  width: 132,
                  height: 132,
                  child: Icon(Icons.broken_image_outlined),
                ),
              ),
              const Positioned(
                right: 8,
                bottom: 8,
                child: CircleAvatar(
                  radius: 13,
                  backgroundColor: Colors.black54,
                  child: Icon(Icons.fullscreen, color: Colors.white, size: 17),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

class _Notifications extends StatefulWidget {
  final Future<void> Function(String) onOpen;
  const _Notifications({required this.onOpen});
  @override
  State<_Notifications> createState() => _NotificationsState();
}

class _NotificationsState extends State<_Notifications> {
  late Future<dynamic> data = SupportService.json('notifications');
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: CustomAppBar(title: 'Notifications', isBackButtonExist: true),
    body: FutureBuilder<dynamic>(
      future: data,
      builder: (context, s) {
        if (s.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (s.hasError) {
          return Center(
            child: TextButton(
              onPressed: () => setState(() {
                data = SupportService.json('notifications');
              }),
              child: const Text('Retry'),
            ),
          );
        }
        final rows = s.data as List;
        return ListView(
          children: [
            if (rows.isEmpty) const ListTile(title: Text('No notifications')),
            for (final n in rows)
              ListTile(
                leading: Icon(
                  n['read'] == true
                      ? Icons.notifications_none
                      : Icons.notifications_active,
                ),
                title: Text(n['text'].toString()),
                onTap: () async {
                  try {
                    await SupportService.json(
                      'notifications/${n['id']}/read',
                      body: {},
                    );

                    if (!mounted || !context.mounted) return;

                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => _Ticket(id: n['ticket_id'].toString()),
                      ),
                    );

                    if (mounted) {
                      setState(() {
                        data = SupportService.json('notifications');
                      });
                    }
                  } catch (_) {
                    if (mounted && context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Unable to open notification'),
                        ),
                      );
                    }
                  }
                },
              ),
          ],
        );
      },
    ),
  );
}
