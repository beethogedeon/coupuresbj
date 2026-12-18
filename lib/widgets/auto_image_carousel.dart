import 'dart:async';

import 'package:coupurebj/barrel.dart';

class AutoImageCarousel extends StatefulWidget {
  final List<String> imagePaths;
  final double height;
  final Duration interval;
  final Duration transitionDuration;

  const AutoImageCarousel({
    super.key,
    required this.imagePaths,
    required this.height,
    this.interval = const Duration(seconds: 4),
    this.transitionDuration = const Duration(milliseconds: 600),
  });

  @override
  State<AutoImageCarousel> createState() => _AutoImageCarouselState();
}

class _AutoImageCarouselState extends State<AutoImageCarousel> {
  static const int _initialMultiplier = 1000;
  late final PageController _pageController;
  late int _virtualPage;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _virtualPage = widget.imagePaths.length * _initialMultiplier;
    _pageController = PageController(initialPage: _virtualPage);
    _startAutoPlay();
  }

  void _startAutoPlay() {
    _timer?.cancel();
    if (widget.imagePaths.length <= 1) return;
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
    if (widget.imagePaths.isEmpty) return shrink;

    return SizedBox(
      width: double.infinity,
      height: widget.height,
      child: PageView.builder(
        controller: _pageController,
        onPageChanged: (page) => _virtualPage = page,
        itemBuilder: (context, index) {
          final path = widget.imagePaths[index % widget.imagePaths.length];
          return Image.asset(
            path,
            width: double.infinity,
            height: widget.height,
            fit: BoxFit.cover,
          );
        },
      ),
    );
  }
}
