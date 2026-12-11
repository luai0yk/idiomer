import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:idiomer/app/l10n/app_localizations.dart';
import 'package:idiomer/app/theme/material_theme.dart';
import 'package:idiomer/features/app_shell/presentation/widgets/swipeable_branch_container.dart';
import 'package:idiomer/shared/widgets/buttons/my_popup_menu.dart';

void main() {
  testWidgets(
    'Opening MyPopupMenu inside a branch does not scroll SwipeableBranchContainer PageView',
    (tester) async {
      final router = GoRouter(
        initialLocation: '/explore',
        routes: [
          StatefulShellRoute(
            navigatorContainerBuilder: (context, navigationShell, children) {
              return SwipeableBranchContainer(
                navigationShell: navigationShell,
                children: children,
              );
            },
            builder: (context, state, navigationShell) {
              return Scaffold(body: navigationShell);
            },
            branches: [
              StatefulShellBranch(
                preload: true,
                routes: [
                  GoRoute(
                    path: '/home',
                    builder: (_, _) => const Center(child: Text('Home')),
                  ),
                ],
              ),
              StatefulShellBranch(
                preload: true,
                routes: [
                  GoRoute(
                    path: '/explore',
                    builder: (_, _) => Scaffold(
                      body: Padding(
                        padding: const EdgeInsets.all(24),
                        child: MyPopupMenu<String>(
                          initialValue: 'popular',
                          items: const [
                            MyPopupMenuItem(
                              value: 'popular',
                              label: 'Most popular',
                              isSelected: true,
                            ),
                            MyPopupMenuItem(
                              value: 'az',
                              label: 'A–Z',
                              isSelected: false,
                            ),
                          ],
                          child: const Text('Most popular'),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      );
      addTearDown(router.dispose);

      await tester.pumpWidget(
        MaterialApp.router(
          routerConfig: router,
          theme: const MaterialTheme().light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      );
      await tester.pumpAndSettle();

      final pageViewState = tester.state<ScrollableState>(
        find.descendant(
          of: find.byType(PageView),
          matching: find.byType(Scrollable),
        ).first,
      );
      final initialPixels = pageViewState.position.pixels;
      final observedPixels = <double>[];
      void recordPosition() => observedPixels.add(pageViewState.position.pixels);
      pageViewState.position.addListener(recordPosition);
      addTearDown(() => pageViewState.position.removeListener(recordPosition));

      await tester.tap(find.text('Most popular'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pumpAndSettle();

      expect(find.text('A–Z'), findsOneWidget);
      expect(observedPixels.every((p) => p == initialPixels), isTrue);
      expect(pageViewState.position.pixels, initialPixels);
    },
  );

  testWidgets(
    'Diagonal vertical list scroll does not trigger tab swipe while horizontal swipe switches tabs',
    (tester) async {
      final listController = ScrollController();
      addTearDown(listController.dispose);

      final router = GoRouter(
        initialLocation: '/home',
        routes: [
          StatefulShellRoute(
            navigatorContainerBuilder: (context, navigationShell, children) {
              return SwipeableBranchContainer(
                navigationShell: navigationShell,
                children: children,
              );
            },
            builder: (context, state, navigationShell) {
              return Scaffold(body: navigationShell);
            },
            branches: [
              StatefulShellBranch(
                preload: true,
                routes: [
                  GoRoute(
                    path: '/home',
                    builder: (_, _) => ListView.builder(
                      controller: listController,
                      itemCount: 40,
                      itemBuilder: (_, index) => SizedBox(
                        height: 64,
                        child: Text('Item $index'),
                      ),
                    ),
                  ),
                ],
              ),
              StatefulShellBranch(
                preload: true,
                routes: [
                  GoRoute(
                    path: '/explore',
                    builder: (_, _) => const Center(child: Text('Explore')),
                  ),
                ],
              ),
            ],
          ),
        ],
      );
      addTearDown(router.dispose);

      await tester.pumpWidget(
        MaterialApp.router(
          routerConfig: router,
          theme: const MaterialTheme().light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      );
      await tester.pumpAndSettle();

      // A vertical drag with slight horizontal drift should scroll the list
      // without changing the active tab.
      final gesture = await tester.startGesture(const Offset(400, 400));
      await gesture.moveBy(const Offset(-22, -24));
      await tester.pump();
      await gesture.moveBy(const Offset(-8, -120));
      await tester.pump();
      await gesture.up();
      await tester.pumpAndSettle();

      expect(listController.offset, greaterThan(0));
      expect(find.text('Explore'), findsNothing);

      // A clear horizontal swipe still transitions to the next tab.
      await tester.fling(find.byType(PageView), const Offset(-350, 0), 1000);
      await tester.pumpAndSettle();

      expect(find.text('Explore'), findsOneWidget);
    },
  );
}
