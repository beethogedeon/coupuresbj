import 'dart:async';

import 'package:coupurebj/barrel.dart';

class CarouselSlide {
  final String assetPath;
  final String tag;
  final String title;

  const CarouselSlide({
    required this.assetPath,
    required this.tag,
    required this.title,
  });
}

class AutoImageCarousel extends StatefulWidget {
  final List<CarouselSlide> slides;
  final double? height;
  final Duration interval;
  final Duration transitionDuration;
  final double borderRadius;

  const AutoImageCarousel({
    super.key,
    required this.slides,
    this.height,
    this.interval = const Duration(seconds: 4),
    this.transitionDuration = const Duration(milliseconds: 550),
    this.borderRadius = 24,
  });

  @override
  State<AutoImageCarousel> createState() => _AutoImageCarouselState();
}

class _AutoImageCarouselState extends State<AutoImageCarousel> {
  static const int _initialMultiplier = 1000;
  late final PageController _pageController;
  late int _virtualPage;
  final _activeIndex = 0.rx;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _virtualPage = widget.slides.length * _initialMultiplier;
    _pageController = PageController(initialPage: _virtualPage);
    _startAutoPlay();
  }

  void _startAutoPlay() {
    _timer?.cancel();
    if (widget.slides.length <= 1) return;
    _timer = Timer.periodic(widget.interval, (_) {
      if (!mounted || !_pageController.hasClients) return;
      _virtualPage += 1;
      _pageController.animateToPage(
        _virtualPage,
        duration: widget.transitionDuration,
        curve: Curves.easeInOutCubic,
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.slides.isEmpty) return shrink;

    final h = widget.height ?? 160.sy;
    final radius = widget.borderRadius.autoCircular;

    return Stack(
      children: [
        PageView.builder(
          controller: _pageController,
          onPageChanged: (page) {
            _virtualPage = page;
            _activeIndex.set(page % widget.slides.length);
          },
          itemBuilder: (context, index) {
            final slide = widget.slides[index % widget.slides.length];
            return Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(
                  slide.assetPath,
                  fit: BoxFit.cover,
                ),
                shrink.container(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: const [0.25, 1.0],
                    colors: [
                      black.withValues(alpha: 0.05),
                      black.withValues(alpha: 0.68),
                    ],
                  ),
                ),
                [
                  slide.tag.styledText(
                    TS.w600
                        .size(10.sf)
                        .col(white.withValues(alpha: 0.82))
                        .spaceLetter(0.8),
                  ),
                  2.autoGap,
                  slide.title.styledText(
                    TS.w700.size(15.sf).col(white),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ]
                    .column(mainAxisSize: .min, crossAxisAlignment: .start)
                    .positioned(left: 16.sx, right: 16.sx, bottom: 22.sy),
              ],
            );
          },
        ),
        Rxb(() {
          final active = _activeIndex.value;
          return widget.slides
              .mapIndexed((i, _) {
                final isCurrent = i == active;
                return shrink.fastBox(
                  width: isCurrent ? 20.sx : 6.sx,
                  height: 3.sy,
                  color: isCurrent
                      ? white
                      : white.withValues(alpha: 0.42),
                  borderRadius: 100.autoCircular,
                  duration: 280.ms,
                );
              })
              .row(mainAxisSize: .min, spacing: 5.sx);
        }).positioned(left: 16.sx, bottom: 10.sy),
      ],
    ).sized(height: h).clipped(radius);
  }
}
