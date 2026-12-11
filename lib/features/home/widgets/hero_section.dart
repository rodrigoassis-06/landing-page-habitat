import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:video_player/video_player.dart';
import 'package:uniqswims_lp/l10n/app_localizations.dart';
import 'package:uniqswims_lp/shared/animations/scroll_progress_builder.dart';

class HeroSection extends StatefulWidget {
  final VoidCallback onContactPressed;
  final VoidCallback? onPortfolioPressed;
  final Key? sectionKey;

  const HeroSection({
    super.key,
    required this.onContactPressed,
    this.onPortfolioPressed,
    this.sectionKey,
  });

  @override
  State<HeroSection> createState() => _HeroSectionState();
}

class _HeroSectionState extends State<HeroSection>
    with SingleTickerProviderStateMixin {
  VideoPlayerController? _controller;
  bool _videoReady = false;
  bool _isVideoPausedByScroll = false;

  late final AnimationController _introController;
  late final Animation<double> _introFade;
  late final Animation<Offset> _introSlide;

  @override
  void initState() {
    super.initState();
    _introController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    final curved = CurvedAnimation(
      parent: _introController,
      curve: Curves.easeOutCubic,
    );
    _introFade = curved;
    _introSlide = Tween<Offset>(
      begin: const Offset(0, 0.06),
      end: Offset.zero,
    ).animate(curved);
    _introController.forward();
    _initVideo();
  }

  Future<void> _initVideo() async {
    final controller = VideoPlayerController.asset(
      'assets/videos/hero_video.mp4',
    );

    try {
      await controller.initialize();
      if (!mounted) {
        await controller.dispose();
        return;
      }
      _controller = controller;
      await _controller!.setVolume(0.0);
      await _controller!.setLooping(true);
      await _controller!.play();

      if (mounted) {
        setState(() {
          _videoReady = true;
        });
      }
    } catch (e, st) {
      debugPrint('Hero video init failed: $e\n$st');
      await controller.dispose();
      if (mounted) {
        setState(() {
          _videoReady = false;
        });
      }
    }
  }

  void _handleScrollVisibility(double progress) {
    final controller = _controller;
    if (!_videoReady || controller == null || !controller.value.isInitialized) {
      return;
    }

    final shouldPause = progress >= 0.96;
    if (shouldPause && !_isVideoPausedByScroll) {
      _isVideoPausedByScroll = true;
      controller.pause();
    } else if (!shouldPause && _isVideoPausedByScroll) {
      _isVideoPausedByScroll = false;
      controller.play();
    }
  }

  @override
  void dispose() {
    _introController.dispose();
    _controller?.dispose();
    _controller = null;
    super.dispose();
  }

  Widget _buildVideoBackground() {
    if (_videoReady &&
        _controller != null &&
        _controller!.value.isInitialized) {
      return RepaintBoundary(
        child: SizedBox.expand(
          child: FittedBox(
            fit: BoxFit.cover,
            clipBehavior: Clip.none,
            child: SizedBox(
              width: _controller!.value.size.width,
              height: _controller!.value.size.height,
              child: VideoPlayer(_controller!),
            ),
          ),
        ),
      );
    }
    return Image.asset(
      'assets/images/hero_video_frame.jpg',
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) => const SizedBox.shrink(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 768;
        final double sectionHeight = isMobile
            ? 640.0
            : (MediaQuery.sizeOf(context).height * 0.85).clamp(560.0, 900.0);

        final bgLayer = _buildVideoBackground();

        final gradientLayer = IgnorePointer(
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin:
                    isMobile ? Alignment.topCenter : Alignment.centerLeft,
                end:
                    isMobile ? Alignment.bottomCenter : Alignment.centerRight,
                colors: [
                  Colors.black.withValues(alpha: 0.20),
                  Colors.black.withValues(alpha: 0.78),
                ],
              ),
            ),
          ),
        );

        final textContent = RepaintBoundary(
          child: FadeTransition(
            opacity: _introFade,
            child: SlideTransition(
              position: _introSlide,
              child: Padding(
                padding: EdgeInsets.symmetric(
                  vertical: isMobile ? 40 : 80,
                  horizontal: isMobile ? 24 : 48,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1200),
                    child: Row(
                      children: [
                        if (!isMobile)
                          const Expanded(flex: 5, child: SizedBox()),
                        Expanded(
                          flex: isMobile ? 1 : 6,
                          child: Align(
                            alignment: isMobile
                                ? Alignment.center
                                : Alignment.centerRight,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: isMobile
                                  ? CrossAxisAlignment.center
                                  : CrossAxisAlignment.end,
                              children: [
                                Text(
                                  l10n.heroTitle,
                                  textAlign: isMobile
                                      ? TextAlign.center
                                      : TextAlign.right,
                                  style: GoogleFonts.montserrat(
                                    fontSize: isMobile ? 36 : 48,
                                    fontWeight: FontWeight.w900,
                                    color: Colors.white,
                                    height: 1.05,
                                    letterSpacing: -1,
                                  ),
                                ),
                                const SizedBox(height: 20),
                                ConstrainedBox(
                                  constraints: BoxConstraints(
                                    maxWidth: isMobile ? 560 : 520,
                                  ),
                                  child: Text(
                                    l10n.heroSubtitle,
                                    textAlign: isMobile
                                        ? TextAlign.center
                                        : TextAlign.right,
                                    style: GoogleFonts.inter(
                                      fontSize: isMobile ? 16 : 18,
                                      color: Colors.white,
                                      height: 1.6,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 28),
                                OutlinedButton(
                                  onPressed: widget.onContactPressed,
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: Colors.white,
                                    side: const BorderSide(
                                      color: Colors.white,
                                      width: 1.5,
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 28,
                                      vertical: 16,
                                    ),
                                    shape: const RoundedRectangleBorder(
                                      borderRadius: BorderRadius.zero,
                                    ),
                                    textStyle: GoogleFonts.montserrat(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 1.2,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(l10n.heroCta),
                                      const SizedBox(width: 10),
                                      const Icon(
                                        Icons.arrow_forward,
                                        size: 18,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );

        return ClipRect(
          child: SizedBox(
            key: widget.sectionKey,
            width: double.infinity,
            height: sectionHeight,
            child: Stack(
              fit: StackFit.expand,
              children: [
                // Mantém o vídeo estático para não forçar re-projeção WebGL no scroll
                Positioned.fill(child: bgLayer),
                Positioned.fill(child: gradientLayer),
                ScrollProgressBuilder(
                  onProgressChanged: _handleScrollVisibility,
                  child: textContent,
                  builder: (context, progress, child) {
                    final exitT = scrollInterval(progress, 0.50, 0.96);
                    final textOffsetY = lerpDouble(0, -32, exitT)!;
                    return Transform.translate(
                      offset: Offset(0, textOffsetY),
                      child: child,
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
