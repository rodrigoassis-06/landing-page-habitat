import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';
import 'package:uniqswims_lp/l10n/app_localizations.dart';
import 'package:uniqswims_lp/shared/animations/scroll_progress_builder.dart';
import 'package:uniqswims_lp/shared/animations/sticky_scroll_section.dart';

class WhyChooseWidget extends StatelessWidget {
  final Key? sectionKey;

  const WhyChooseWidget({super.key, this.sectionKey});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final tt = theme.textTheme;
    final screenSize = MediaQuery.sizeOf(context);
    final isMobile = screenSize.width < 768;
    final l10n = AppLocalizations.of(context)!;

    final reasons = [
      {
        "title": l10n.whyChooseSpecialized,
        "desc": l10n.whyChooseSpecializedDesc,
      },
      {
        "title": l10n.whyChooseInnovation,
        "desc": l10n.whyChooseInnovationDesc,
      },
      {
        "title": l10n.whyChooseLicensing,
        "desc": l10n.whyChooseLicensingDesc,
      },
    ];

    final phoneWidget = RepaintBoundary(
      child: Image.asset(
        'assets/images/mockup_celular.png',
        fit: BoxFit.contain,
        height: isMobile ? 360 : 500,
        cacheWidth: isMobile ? 480 : 640,
        filterQuality: FilterQuality.medium,
      ),
    );

    final reasonWidgets = reasons
        .map(
          (r) => RepaintBoundary(
            child: _ListReasonItem(item: r, colorScheme: cs, textTheme: tt),
          ),
        )
        .toList();

    final titleText = RepaintBoundary(
      child: Text(
        l10n.whyChooseTitle,
        style: (tt.headlineMedium ??
                const TextStyle(
                  fontSize: 34,
                  fontWeight: FontWeight.bold,
                ))
            .copyWith(color: cs.onSurface),
      ),
    );

    if (isMobile) {
      return Container(
        key: sectionKey,
        width: double.infinity,
        color: cs.surface,
        padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 20),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: ScrollProgressBuilder(
            builder: (context, progress, _) {
              final phoneT = scrollInterval(progress, 0.05, 0.36);
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildTitle(cs, titleText, progress),
                  const SizedBox(height: 32),
                  Transform.translate(
                    offset: Offset(0, lerpDouble(24, 0, phoneT)!),
                    child: Center(child: phoneWidget),
                  ),
                  const SizedBox(height: 32),
                  ...List.generate(reasonWidgets.length, (index) {
                    final start = 0.12 + index * 0.10;
                    final itemT = scrollInterval(progress, start, start + 0.26);
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 24),
                      child: Transform.translate(
                        offset: Offset(0, lerpDouble(20, 0, itemT)!),
                        child: reasonWidgets[index],
                      ),
                    );
                  }),
                ],
              );
            },
          ),
        ),
      );
    }

    final desktopHeight = math.max(760.0, screenSize.height * 0.92);

    return KeyedSubtree(
      key: sectionKey,
      child: Container(
        width: double.infinity,
        color: cs.surface,
        child: StickyScrollSection(
          pinDistance: 340,
          contentHeight: desktopHeight,
          builder: (context, pinProgress) {
            final phoneScale = lerpDouble(0.92, 1.03, pinProgress)!;
            final phoneAngle = lerpDouble(-0.05, 0.02, pinProgress)!;
            final phoneTranslateY = lerpDouble(16, -16, pinProgress)!;

            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 64, horizontal: 48),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1200),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildTitle(cs, titleText, pinProgress),
                      const SizedBox(height: 36),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            flex: 6,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children:
                                  List.generate(reasonWidgets.length, (index) {
                                final start = index * 0.18;
                                final itemT = scrollInterval(
                                  pinProgress,
                                  start,
                                  start + 0.35,
                                );
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 28),
                                  child: Transform.translate(
                                    offset:
                                        Offset(lerpDouble(-20, 0, itemT)!, 0),
                                    child: reasonWidgets[index],
                                  ),
                                );
                              }),
                            ),
                          ),
                          const SizedBox(width: 40),
                          Expanded(
                            flex: 5,
                            child: Center(
                              child: Transform.translate(
                                offset: Offset(0, phoneTranslateY),
                                child: Transform.rotate(
                                  angle: phoneAngle,
                                  child: Transform.scale(
                                    scale: phoneScale,
                                    child: phoneWidget,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildTitle(
    ColorScheme cs,
    Widget titleText,
    double progress,
  ) {
    final barScale = lerpDouble(0.35, 1.0, progress)!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Transform.scale(
          alignment: Alignment.centerLeft,
          scaleX: barScale,
          child: Container(
            width: 64,
            height: 4,
            color: cs.onSurface,
            margin: const EdgeInsets.only(bottom: 12),
          ),
        ),
        titleText,
      ],
    );
  }
}

class _ListReasonItem extends StatelessWidget {
  final Map<String, String> item;
  final ColorScheme colorScheme;
  final TextTheme textTheme;

  const _ListReasonItem({
    required this.item,
    required this.colorScheme,
    required this.textTheme,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(left: 16),
      decoration: BoxDecoration(
        border: Border(
          left: BorderSide(
            color: colorScheme.onSurface.withValues(alpha: 0.45),
            width: 2,
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            item['title'] ?? '',
            style: (textTheme.titleLarge ??
                    const TextStyle(fontSize: 22, fontWeight: FontWeight.w800))
                .copyWith(
              color: colorScheme.onSurface,
              fontSize: 22,
              fontWeight: FontWeight.w800,
              height: 1.25,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            item['desc'] ?? '',
            style: (textTheme.bodyMedium ?? const TextStyle(fontSize: 15))
                .copyWith(
              color: colorScheme.onSurface.withValues(alpha: 0.78),
              fontSize: 15,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }
}
