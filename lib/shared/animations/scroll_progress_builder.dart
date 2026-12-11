import 'package:flutter/material.dart';

/// Mapeia um progresso global [0.0..1.0] para um sub-intervalo [begin..end]
/// aplicando opcionalmente uma [Curve] de suavização.
double scrollInterval(
  double progress,
  double begin,
  double end, {
  Curve curve = Curves.easeOutCubic,
}) {
  if (end <= begin) return progress >= end ? 1.0 : 0.0;
  final raw = ((progress - begin) / (end - begin)).clamp(0.0, 1.0);
  return curve.transform(raw);
}

/// Calcula continuamente o progresso de rolagem da seção na viewport (`0.0` ao
/// entrar na base da tela até `1.0` ao sair pelo topo) usando [ValueNotifier]
/// e [RepaintBoundary] para manter 60fps no Flutter Web sem rebuilds pesados.
class ScrollProgressBuilder extends StatefulWidget {
  final Widget Function(BuildContext context, double progress, Widget? child)
      builder;
  final Widget? child;
  final ValueChanged<double>? onProgressChanged;

  const ScrollProgressBuilder({
    super.key,
    required this.builder,
    this.child,
    this.onProgressChanged,
  });

  @override
  State<ScrollProgressBuilder> createState() => _ScrollProgressBuilderState();
}

class _ScrollProgressBuilderState extends State<ScrollProgressBuilder> {
  final GlobalKey _key = GlobalKey();
  ScrollPosition? _scrollPosition;
  late final ValueNotifier<double> _progressNotifier;

  @override
  void initState() {
    super.initState();
    _progressNotifier = ValueNotifier<double>(0.0);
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
    _progressNotifier.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!mounted) return;

    final renderObject = _key.currentContext?.findRenderObject() as RenderBox?;
    if (renderObject == null || !renderObject.hasSize) return;

    final topY = renderObject.localToGlobal(Offset.zero).dy;
    final widgetHeight = renderObject.size.height;
    final screenHeight = MediaQuery.of(context).size.height;
    final totalTravel = screenHeight + widgetHeight;

    if (totalTravel <= 0) return;

    final progress = ((screenHeight - topY) / totalTravel).clamp(0.0, 1.0);
    if ((progress - _progressNotifier.value).abs() > 0.002) {
      _progressNotifier.value = progress;
      widget.onProgressChanged?.call(progress);
    }
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      key: _key,
      child: ValueListenableBuilder<double>(
        valueListenable: _progressNotifier,
        builder: widget.builder,
        child: widget.child,
      ),
    );
  }
}
