import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:uniqswims_lp/shared/animations/scroll_progress_builder.dart';

/// Seção de encerramento com a imagem da floresta em filtro escuro
/// e reveal da marca HABITAT conforme o usuário chega ao fim da página.
class BrandRevealSection extends StatelessWidget {
  const BrandRevealSection({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 768;
        final sectionHeight = isMobile ? 260.0 : 360.0;

        final bgImage = RepaintBoundary(
          child: Image.asset(
            'assets/images/habitat_forest_bg.jpg',
            fit: BoxFit.cover,
            cacheWidth: isMobile ? 900 : 1400,
            filterQuality: FilterQuality.medium,
            errorBuilder: (context, error, stackTrace) =>
                const SizedBox.shrink(),
          ),
        );

        final darkFilter = IgnorePointer(
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withValues(alpha: 0.72),
                  Colors.black.withValues(alpha: 0.58),
                  Colors.black.withValues(alpha: 0.85),
                ],
              ),
            ),
          ),
        );

        final wordmark = RepaintBoundary(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              'HABITAT',
              maxLines: 1,
              style: GoogleFonts.montserrat(
                fontSize: isMobile ? 84 : 180,
                fontWeight: FontWeight.w900,
                letterSpacing: isMobile ? 4 : 12,
                height: 0.9,
                color: Colors.white,
              ),
            ),
          ),
        );

        return ClipRect(
          child: SizedBox(
            width: double.infinity,
            height: sectionHeight,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Positioned.fill(child: bgImage),
                Positioned.fill(child: darkFilter),
                Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: isMobile ? 20 : 48,
                    ),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1200),
                      child: ScrollProgressBuilder(
                        child: wordmark,
                        builder: (context, progress, child) {
                          final revealT = scrollInterval(progress, 0.08, 0.48);
                          return Transform.translate(
                            offset: Offset(0, lerpDouble(56, 0, revealT)!),
                            child: Transform.scale(
                              scale: lerpDouble(0.92, 1.0, revealT)!,
                              child: child,
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
