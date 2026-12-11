import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:idiomer/core/constants/app_durations.dart';

/// Swipeable [PageView] container for [StatefulShellRoute] branches that keeps
/// horizontal swipe gestures and [StatefulNavigationShell.currentIndex] in sync.
class SwipeableBranchContainer extends StatefulWidget {
  final StatefulNavigationShell navigationShell;
  final List<Widget> children;

  const SwipeableBranchContainer({
    super.key,
    required this.navigationShell,
    required this.children,
  });

  @override
  State<SwipeableBranchContainer> createState() =>
      _SwipeableBranchContainerState();
}

class _SwipeableBranchContainerState extends State<SwipeableBranchContainer> {
  late final PageController _pageController;
  int _activeProgrammaticAnimations = 0;
  int? _lastSwipedIndex;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(
      initialPage: widget.navigationShell.currentIndex,
    );
  }

  @override
  void didUpdateWidget(covariant SwipeableBranchContainer oldWidget) {
    super.didUpdateWidget(oldWidget);
    final targetIndex = widget.navigationShell.currentIndex;
    if (targetIndex == oldWidget.navigationShell.currentIndex) return;

    if (_lastSwipedIndex == targetIndex) {
      _lastSwipedIndex = null;
      return;
    }
    _lastSwipedIndex = null;
    _animateToBranch(targetIndex);
  }

  Future<void> _animateToBranch(int targetIndex) async {
    if (!_pageController.hasClients) return;
    final currentPage = _pageController.page?.round();
    if (currentPage == targetIndex) return;

    _activeProgrammaticAnimations++;
    try {
      await _pageController.animateToPage(
        targetIndex,
        duration: AppDurations.medium,
        curve: Curves.easeOutCubic,
      );
    } finally {
      if (_activeProgrammaticAnimations > 0) {
        _activeProgrammaticAnimations--;
      }
    }
  }

  void _onPageChanged(int index) {
    if (_activeProgrammaticAnimations > 0) return;
    if (index == widget.navigationShell.currentIndex) return;
    _lastSwipedIndex = index;
    widget.navigationShell.goBranch(index);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final outerMediaQuery = MediaQuery.of(context);
    final baseTouchSlop =
        outerMediaQuery.gestureSettings.touchSlop ?? kTouchSlop;

    // Give the horizontal PageView a higher drag slop than inner vertical
    // lists so slightly diagonal list scrolls do not accidentally swipe tabs.
    return MediaQuery(
      data: outerMediaQuery.copyWith(
        gestureSettings: DeviceGestureSettings(touchSlop: baseTouchSlop * 2.5),
      ),
      child: PageView(
        controller: _pageController,
        onPageChanged: _onPageChanged,
        children: [
          for (final child in widget.children)
            MediaQuery(key: child.key, data: outerMediaQuery, child: child),
        ],
      ),
    );
  }
}
