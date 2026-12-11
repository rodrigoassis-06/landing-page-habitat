import 'package:flutter/material.dart';

/// Seção que "trava" (sticky/pinned) na viewport durante um trecho de rolagem
/// [pinDistance], expondo [pinProgress] (`0.0` ao travar no topo até `1.0` ao
/// destravar) para dirigir animações contínuas estilo scrollytelling.
class StickyScrollSection extends StatefulWidget {
  final double pinDistance;
  final double? contentHeight;
  final Widget Function(BuildContext context, double pinProgress) builder;

  const StickyScrollSection({
    super.key,
    this.pinDistance = 360,
    this.contentHeight,
    required this.builder,
  });

  @override
  State<StickyScrollSection> createState() => _StickyScrollSectionState();
}

class _StickyScrollSectionState extends State<StickyScrollSection> {
  final GlobalKey _key = GlobalKey();
  ScrollPosition? _scrollPosition;
  late final ValueNotifier<({double offsetY, double progress})> _stateNotifier;

  @override
  void initState() {
    super.initState();
    _stateNotifier = ValueNotifier((offsetY: 0.0, progress: 0.0));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final newScrollPosition = Scrollable.maybeOf(context)?.position;
    if (!identical(_scrollPosition, newScrollPosition)) {
      _scrollPosition?.removeListener(_onScroll);
      _scrollPosition = newScrollPosition;
      _scrollPosition?.addListener(_onScroll);
    }

    WidgetsBinding.instance.addPostFrameCallback((_) => _onScroll());
  }

  @override
  void dispose() {
    _scrollPosition?.removeListener(_onScroll);
    _scrollPosition = null;
    _stateNotifier.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!mounted || widget.pinDistance <= 0) return;

    final renderObject = _key.currentContext?.findRenderObject() as RenderBox?;
    if (renderObject == null || !renderObject.hasSize) return;

    final topY = renderObject.localToGlobal(Offset.zero).dy;
    final offsetY = (-topY).clamp(0.0, widget.pinDistance);
    final progress = (offsetY / widget.pinDistance).clamp(0.0, 1.0);

    final current = _stateNotifier.value;
    if ((offsetY - current.offsetY).abs() > 0.25 ||
        (progress - current.progress).abs() > 0.0005) {
      _stateNotifier.value = (offsetY: offsetY, progress: progress);
    }
  }

  @override
  Widget build(BuildContext context) {
    final height = widget.contentHeight ?? MediaQuery.of(context).size.height;

    if (widget.pinDistance <= 0) {
      return widget.builder(context, 1.0);
    }

    return RepaintBoundary(
      key: _key,
      child: SizedBox(
        width: double.infinity,
        height: height + widget.pinDistance,
        child: ValueListenableBuilder<({double offsetY, double progress})>(
          valueListenable: _stateNotifier,
          builder: (context, state, _) {
            return Align(
              alignment: Alignment.topCenter,
              child: Transform.translate(
                offset: Offset(0, state.offsetY),
                child: SizedBox(
                  width: double.infinity,
                  height: height,
                  child: widget.builder(context, state.progress),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
