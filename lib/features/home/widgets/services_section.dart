import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:carousel_slider_plus/carousel_slider_plus.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:uniqswims_lp/l10n/app_localizations.dart';
import 'package:uniqswims_lp/shared/animations/scroll_progress_builder.dart';
import 'package:uniqswims_lp/shared/animations/sticky_scroll_section.dart';

class ServicesSection extends StatelessWidget {
  final Key? sectionKey;
  final VoidCallback? onContactPressed;

  const ServicesSection({super.key, this.sectionKey, this.onContactPressed});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final tt = theme.textTheme;
    final l10n = AppLocalizations.of(context)!;

    const services = [
      _ServiceItem(
        title: 'Construção de Identidade',
        description:
            'Criamos marcas autorais, universo visual e posicionamento estratégico que transmitem valor imediato e constroem autoridade no seu mercado.',
        imagePath: 'assets/images/servico_identidade.jpg',
        alignment: Alignment.center,
        route: '/contact',
      ),
      _ServiceItem(
        title: 'Otimização de Processos',
        description:
            'Mapeamos gargalos operacionais e desenhamos fluxos inteligentes com automações para economizar tempo, reduzir custos e acelerar sua entrega.',
        imagePath: 'assets/images/servico_processos.jpg',
        alignment: Alignment.center,
        route: '/contact',
      ),
      _ServiceItem(
        title: 'Sistemas Sob Medida',
        description:
            'Desenvolvemos plataformas web, portais de clientes e ERPs/CRMs de ponta a ponta, projetados exatamente para as regras do seu cliente.',
        imagePath: 'assets/images/servico_sistemas.jpg',
        alignment: Alignment.center,
        route: '/contact',
      ),
      _ServiceItem(
        title: 'Suporte & Evolução',
        description:
            'Garantimos acompanhamento técnico contínuo, monitoramento, melhorias constantes e sustentação para que seu ecossistema nunca pare.',
        imagePath: 'assets/images/servico_suporte.jpg',
        alignment: Alignment(0, -0.35),
        route: '/contact',
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final maxWidth = constraints.maxWidth;
        final isMobile = maxWidth < 800;

        final headerWidget = RepaintBoundary(child: _buildHeader(cs, tt, l10n));

        if (isMobile) {
          final cardWidgets = services
              .map(
                (service) => _ServiceCard(
                  title: service.title,
                  description: service.description,
                  imagePath: service.imagePath,
                  alignment: service.alignment,
                  route: service.route,
                  onTap: onContactPressed,
                  colorScheme: cs,
                  textTheme: tt,
                ),
              )
              .toList();

          return _buildMobileSection(
            cs: cs,
            headerWidget: headerWidget,
            cardWidgets: cardWidgets,
            maxWidth: maxWidth,
          );
        }

        const cardWidth = 370.0;
        const cardGap = 24.0;
        final totalTrackWidth =
            services.length * cardWidth + (services.length - 1) * cardGap;
        final visibleWidth = math.min(maxWidth - 96, 1200.0);
        final maxShift = math.max(0.0, totalTrackWidth - visibleWidth);

        // Pré-constrói a faixa inteira dos 4 cards em um único RepaintBoundary
        final trackWidget = RepaintBoundary(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(services.length, (index) {
              final service = services[index];
              return Padding(
                padding: EdgeInsets.only(
                  right: index < services.length - 1 ? cardGap : 0,
                ),
                child: SizedBox(
                  width: cardWidth,
                  height: 410,
                  child: _ServiceCard(
                    title: service.title,
                    description: service.description,
                    imagePath: service.imagePath,
                    alignment: service.alignment,
                    route: service.route,
                    onTap: onContactPressed,
                    colorScheme: cs,
                    textTheme: tt,
                  ),
                ),
              );
            }),
          ),
        );

        final screenHeight = MediaQuery.sizeOf(context).height;
        final desktopHeight = math.max(660.0, screenHeight * 0.86);

        return KeyedSubtree(
          key: sectionKey,
          child: Container(
            width: double.infinity,
            color: cs.surface,
            child: StickyScrollSection(
              pinDistance: 460,
              contentHeight: desktopHeight,
              builder: (context, pinProgress) {
                final shiftX = lerpDouble(0.0, -maxShift, pinProgress)!;

                return Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 56,
                    horizontal: 48,
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1200),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          headerWidget,
                          const SizedBox(height: 28),
                          SizedBox(
                            height: 420,
                            width: double.infinity,
                            child: ClipRect(
                              child: SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                physics: const NeverScrollableScrollPhysics(),
                                child: Transform.translate(
                                  offset: Offset(shiftX, 0),
                                  child: trackWidget,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(2),
                            child: SizedBox(
                              height: 3,
                              width: 220,
                              child: LinearProgressIndicator(
                                value:
                                    (0.15 + pinProgress * 0.85).clamp(0.0, 1.0),
                                backgroundColor:
                                    cs.onSurface.withValues(alpha: 0.12),
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  cs.onSurface,
                                ),
                              ),
                            ),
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
      },
    );
  }

  Widget _buildMobileSection({
    required ColorScheme cs,
    required Widget headerWidget,
    required List<Widget> cardWidgets,
    required double maxWidth,
  }) {
    final itemsToShow = maxWidth < 600 ? 1 : 2;
    final viewportFraction = 1 / itemsToShow;
    final carouselWidget = RepaintBoundary(
      child: CarouselSlider.builder(
        itemCount: cardWidgets.length,
        itemBuilder: (context, index, realIndex) => cardWidgets[index],
        options: CarouselOptions(
          viewportFraction: viewportFraction,
          enableInfiniteScroll: false,
          enlargeCenterPage: false,
          height: itemsToShow == 1 ? 400 : 420,
          padEnds: false,
        ),
      ),
    );

    return Container(
      key: sectionKey,
      width: double.infinity,
      color: cs.surface,
      padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 20),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1200),
        child: ScrollProgressBuilder(
          builder: (context, progress, _) {
            final cardsT = scrollInterval(progress, 0.08, 0.42);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                headerWidget,
                const SizedBox(height: 20),
                Transform.translate(
                  offset: Offset(lerpDouble(24, 0, cardsT)!, 0),
                  child: carouselWidget,
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeader(ColorScheme cs, TextTheme tt, AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 64,
          height: 4,
          color: cs.onSurface,
          margin: const EdgeInsets.only(bottom: 12),
        ),
        Text(
          l10n.servicesTitle,
          style: (tt.headlineMedium ??
                  const TextStyle(
                    fontSize: 34,
                    fontWeight: FontWeight.bold,
                  ))
              .copyWith(color: cs.onSurface),
        ),
      ],
    );
  }
}

class _ServiceCard extends StatelessWidget {
  final String title;
  final String description;
  final String imagePath;
  final Alignment alignment;
  final String route;
  final VoidCallback? onTap;
  final ColorScheme colorScheme;
  final TextTheme textTheme;

  const _ServiceCard({
    required this.title,
    required this.description,
    required this.imagePath,
    required this.alignment,
    required this.route,
    this.onTap,
    required this.colorScheme,
    required this.textTheme,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4.0, vertical: 6.0),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap ?? () => context.go(route),
        child: Container(
          decoration: BoxDecoration(
            color: colorScheme.surface,
            borderRadius: BorderRadius.circular(12),
            border:
                Border.all(color: colorScheme.onSurface.withValues(alpha: 0.10)),
          ),
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: 180,
                width: double.infinity,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: _buildImage(imagePath, alignment),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: (textTheme.titleLarge ??
                        const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ))
                    .copyWith(color: colorScheme.onSurface),
              ),
              const SizedBox(height: 8),
              Text(
                description,
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
                style: (textTheme.bodyMedium ?? const TextStyle(fontSize: 14))
                    .copyWith(
                  color: colorScheme.onSurface.withValues(alpha: 0.85),
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static const ColorFilter _greyscaleFilter = ColorFilter.matrix(<double>[
    0.2126, 0.7152, 0.0722, 0, 0,
    0.2126, 0.7152, 0.0722, 0, 0,
    0.2126, 0.7152, 0.0722, 0, 0,
    0,      0,      0,      1, 0,
  ]);

  Widget _buildImage(String cardImgPath, Alignment imgAlignment) {
    return ColorFiltered(
      colorFilter: _greyscaleFilter,
      child: Image.asset(
        cardImgPath,
        fit: BoxFit.cover,
        alignment: imgAlignment,
        cacheWidth: 640,
        gaplessPlayback: true,
        filterQuality: FilterQuality.medium,
        errorBuilder: (context, error, stackTrace) {
          return Container(
            color: colorScheme.surface,
            child: const Center(
              child: Icon(Icons.broken_image, color: Colors.white24, size: 48),
            ),
          );
        },
      ),
    );
  }
}

class _ServiceItem {
  final String title;
  final String description;
  final String imagePath;
  final Alignment alignment;
  final String route;

  const _ServiceItem({
    required this.title,
    required this.description,
    required this.imagePath,
    this.alignment = Alignment.center,
    required this.route,
  });
}
