import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

import 'remote_fx.dart';

/// Put around any screen that may show a server animation. Touches pass
/// straight through it.
class RemoteFxLayer extends StatefulWidget {
  final String placement;
  final Widget child;
  const RemoteFxLayer({
    super.key,
    required this.placement,
    required this.child,
  });

  @override
  State<RemoteFxLayer> createState() => _RemoteFxLayerState();
}

class _RemoteFxLayerState extends State<RemoteFxLayer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this);
  RemoteFxItem? _item;
  Uint8List? _bytes;
  bool _done = false;

  @override
  void initState() {
    super.initState();
    RemoteFx.instance.revision.addListener(_pick);
    RemoteFx.instance.loadCache().then((_) => _pick());
  }

  @override
  void dispose() {
    RemoteFx.instance.revision.removeListener(_pick);
    _c.dispose();
    super.dispose();
  }

  Future<void> _pick() async {
    if (!mounted) return;
    final next = RemoteFx.instance.activeFor(widget.placement);
    if (next?.fileName == _item?.fileName && _bytes != null) return;
    _item = next;
    final bytes = next == null ? null : await RemoteFx.instance.open(next);
    if (!mounted || _item != next) return;
    setState(() {
      _bytes = bytes;
      _done = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final item = _item;
    final bytes = _bytes;
    final show =
        item != null &&
        bytes != null &&
        !_done &&
        !(MediaQuery.maybeOf(context)?.disableAnimations ?? false);
    final banner = item?.mode == 'banner';

    return Stack(
      fit: StackFit.passthrough,
      children: [
        widget.child,
        if (show)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            bottom: banner ? null : 0,
            height: banner ? 200 : null,
            child: IgnorePointer(
              child: RepaintBoundary(
                child: ColoredBox(
                  color: item.mode == 'replace'
                      ? Theme.of(context).scaffoldBackgroundColor
                      : Colors.transparent,
                  child: Lottie.memory(
                    bytes,
                    key: ValueKey(item.fileName),
                    controller: _c,
                    fit: banner ? BoxFit.contain : BoxFit.cover,
                    onLoaded: (composition) {
                      _c.duration = composition.duration;
                      if (item.loop) {
                        _c.repeat();
                      } else {
                        _c.forward(from: 0).whenComplete(() {
                          if (mounted) setState(() => _done = true);
                        });
                      }
                    },
                    errorBuilder: (_, _, _) => const SizedBox.shrink(),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
