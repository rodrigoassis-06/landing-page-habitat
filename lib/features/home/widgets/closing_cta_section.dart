import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:uniqswims_lp/shared/animations/hover_scale.dart';
import 'package:uniqswims_lp/shared/animations/scroll_progress_builder.dart';

class ClosingCtaSection extends StatelessWidget {
  final Key? sectionKey;
  final VoidCallback? onContactPressed;

  const ClosingCtaSection({
    super.key,
    this.sectionKey,
    this.onContactPressed,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 800;

        final titleWidget = RepaintBoundary(
          child: Text(
            'O próximo grande salto da sua marca começa no lugar certo.',
            style: GoogleFonts.montserrat(
              fontSize: isMobile ? 28 : 38,
              fontWeight: FontWeight.w800,
              color: const Color(0xFF111827),
              height: isMobile ? 1.25 : 1.2,
              letterSpacing: isMobile ? -0.3 : -0.5,
            ),
          ),
        );

        final bodyWidget = RepaintBoundary(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Não entregamos soluções genéricas nem descartáveis. Construímos o ecossistema ideal para a sua empresa operar com eficiência máxima, encantar clientes e dominar o seu mercado.',
                style: GoogleFonts.inter(
                  fontSize: isMobile ? 16 : 17,
                  color: const Color(0xFF374151),
                  height: isMobile ? 1.6 : 1.65,
                ),
              ),
              SizedBox(height: isMobile ? 28 : 32),
              _buildButton(context),
            ],
          ),
        );

        return Container(
          key: sectionKey,
          width: double.infinity,
          color: Colors.white,
          padding: EdgeInsets.symmetric(
            vertical: isMobile ? 56 : 100,
            horizontal: isMobile ? 24 : 48,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1200),
              child: ScrollProgressBuilder(
                builder: (context, progress, _) {
                  if (isMobile) {
                    final titleT = scrollInterval(progress, 0.05, 0.36);
                    final bodyT = scrollInterval(progress, 0.12, 0.44);
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Transform.translate(
                          offset: Offset(0, lerpDouble(20, 0, titleT)!),
                          child: titleWidget,
                        ),
                        const SizedBox(height: 20),
                        Transform.translate(
                          offset: Offset(0, lerpDouble(26, 0, bodyT)!),
                          child: bodyWidget,
                        ),
                      ],
                    );
                  }

                  final leftT = scrollInterval(progress, 0.06, 0.40);
                  final rightT = scrollInterval(progress, 0.12, 0.46);
                  final parallaxLeftY = lerpDouble(20, -12, progress)!;
                  final parallaxRightY = lerpDouble(32, -18, progress)!;

                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 6,
                        child: Transform.translate(
                          offset:
                              Offset(lerpDouble(-22, 0, leftT)!, parallaxLeftY),
                          child: titleWidget,
                        ),
                      ),
                      const SizedBox(width: 64),
                      Expanded(
                        flex: 5,
                        child: Transform.translate(
                          offset: Offset(
                              lerpDouble(22, 0, rightT)!, parallaxRightY),
                          child: bodyWidget,
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildButton(BuildContext context) {
    return HoverScale(
      scale: 1.02,
      child: OutlinedButton.icon(
        onPressed: onContactPressed,
        icon: const Icon(Icons.arrow_forward, size: 18),
        label: Text(
          'Iniciar meu projeto',
          style: GoogleFonts.montserrat(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.5,
          ),
        ),
        style: OutlinedButton.styleFrom(
          foregroundColor: const Color(0xFF111827),
          side: const BorderSide(color: Color(0xFF111827), width: 1.5),
          padding: const EdgeInsets.symmetric(
            horizontal: 24,
            vertical: 16,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      ),
    );
  }
}
