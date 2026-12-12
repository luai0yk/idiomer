import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:idiomer/core/constants/app_icons.dart';
import 'package:idiomer/core/utils/extensions/context_extension.dart';
import 'package:idiomer/core/utils/extensions/responsive_values.dart';
import 'package:idiomer/features/app_update/presentation/cubit/app_update_cubit.dart';
import 'package:idiomer/shared/widgets/misc/my_bottom_navigation_bar.dart';

class AppShellPage extends StatefulWidget {
  final StatefulNavigationShell navigationShell;

  const AppShellPage({super.key, required this.navigationShell});

  @override
  State<AppShellPage> createState() => _AppShellPageState();
}

class _AppShellPageState extends State<AppShellPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      try {
        context.read<AppUpdateCubit>().startPeriodicChecks();
      } catch (_) {
        // AppUpdateCubit may be absent in isolated shell widget tests.
      }
    });
  }

  void _onItemSelected(int index) {
    widget.navigationShell.goBranch(
      index,
      initialLocation: index == widget.navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colorScheme = context.colorScheme;

    return Scaffold(
      extendBody: true,
      body: widget.navigationShell,
      bottomNavigationBar: MyBottomNavigationBar(
        border: Border(
          top: BorderSide(
            color: colorScheme.outlineVariant.withValues(alpha: 0.4),
          ),
        ),
        borderRadius: .directional(
          topStart: .circular(context.radiusXl),
          topEnd: .circular(context.radiusXl),
        ),
        itemBorderRadius: .circular(context.radiusXl * 0.85),
        padding: context.insetsAllS,
        withBlur: false,
        selectedForegroundColor: colorScheme.primary,
        itemOrientation: .horizontal,
        displayMode: .showSelectedTitle,
        itemAnimation: .slide,
        items: [
          MyBottomNavigationBarItem(
            title: l10n.home,
            icon: const Icon(AppIcons.home),
            selectedIcon: const Icon(AppIcons.homeFilled),
          ),
          MyBottomNavigationBarItem(
            title: l10n.explore,
            icon: const Icon(AppIcons.content),
            selectedIcon: const Icon(AppIcons.contentFilled),
          ),
          MyBottomNavigationBarItem(
            title: l10n.flashcards,
            icon: const Icon(AppIcons.flashcards),
            selectedIcon: const Icon(AppIcons.flashcardsFilled),
          ),
          MyBottomNavigationBarItem(
            title: l10n.favorites,
            icon: const Icon(AppIcons.favorite),
            selectedIcon: const Icon(AppIcons.favoriteFilled),
          ),
        ],
        currentIndex: widget.navigationShell.currentIndex,
        onItemSelected: _onItemSelected,
      ),
    );
  }
}
