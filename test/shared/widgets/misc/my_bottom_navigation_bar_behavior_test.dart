import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:idiomer/shared/widgets/misc/my_bottom_navigation_bar.dart';

void main() {
  Widget buildBar({
    required int currentIndex,
    bool expandItems = false,
    MyBottomNavigationBarItemOrientation itemOrientation =
        MyBottomNavigationBarItemOrientation.horizontal,
    MyBottomNavigationBarDisplayMode displayMode =
        MyBottomNavigationBarDisplayMode.showSelectedTitle,
    MyBottomNavigationBarAnimation itemAnimation =
        MyBottomNavigationBarAnimation.slide,
    TextDirection textDirection = TextDirection.ltr,
    ValueChanged<int>? onItemSelected,
  }) {
    return MaterialApp(
      home: Directionality(
        textDirection: textDirection,
        child: Scaffold(
          bottomNavigationBar: MyBottomNavigationBar(
            currentIndex: currentIndex,
            expandItems: expandItems,
            itemOrientation: itemOrientation,
            displayMode: displayMode,
            itemAnimation: itemAnimation,
            onItemSelected: onItemSelected ?? (_) {},
            items: const [
              MyBottomNavigationBarItem(
                title: 'Home',
                icon: Icon(Icons.home_outlined, key: ValueKey('icon_home')),
                selectedIcon: Icon(Icons.home),
              ),
              MyBottomNavigationBarItem(
                title: 'Explore',
                icon: Icon(
                  Icons.explore_outlined,
                  key: ValueKey('icon_explore'),
                ),
                selectedIcon: Icon(Icons.explore),
              ),
              MyBottomNavigationBarItem(
                title: 'Flashcards',
                icon: Icon(
                  Icons.style_outlined,
                  key: ValueKey('icon_flashcards'),
                ),
                selectedIcon: Icon(Icons.style),
              ),
              MyBottomNavigationBarItem(
                title: 'Favorites',
                icon: Icon(
                  Icons.favorite_border,
                  key: ValueKey('icon_favorites'),
                ),
                selectedIcon: Icon(Icons.favorite),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Rect itemRectForIcon(WidgetTester tester, String iconKey) {
    final inkWellFinder = find.ancestor(
      of: find.byKey(ValueKey(iconKey)),
      matching: find.byType(InkWell),
    );
    return tester.getRect(inkWellFinder.first);
  }

  testWidgets(
    'first and last items stay fixed when switching between middle items in LTR',
    (WidgetTester tester) async {
      await tester.pumpWidget(buildBar(currentIndex: 1));
      await tester.pumpAndSettle();

      final initialFirstRect = itemRectForIcon(tester, 'icon_home');
      final initialLastRect = itemRectForIcon(tester, 'icon_favorites');

      await tester.pumpWidget(buildBar(currentIndex: 2));
      await tester.pumpAndSettle();

      final afterFirstRect = itemRectForIcon(tester, 'icon_home');
      final afterLastRect = itemRectForIcon(tester, 'icon_favorites');

      expect(afterFirstRect.left, closeTo(initialFirstRect.left, 0.01));
      expect(afterLastRect.right, closeTo(initialLastRect.right, 0.01));

      // Also when switching from first to middle, last item stays pinned to right.
      await tester.pumpWidget(buildBar(currentIndex: 0));
      await tester.pumpAndSettle();
      expect(
        itemRectForIcon(tester, 'icon_favorites').right,
        closeTo(initialLastRect.right, 0.01),
      );
      expect(
        itemRectForIcon(tester, 'icon_home').left,
        closeTo(initialFirstRect.left, 0.01),
      );
    },
  );

  testWidgets(
    'first and last items stay fixed when switching between middle items in RTL',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        buildBar(currentIndex: 1, textDirection: TextDirection.rtl),
      );
      await tester.pumpAndSettle();

      final initialFirstRect = itemRectForIcon(tester, 'icon_home');
      final initialLastRect = itemRectForIcon(tester, 'icon_favorites');

      await tester.pumpWidget(
        buildBar(currentIndex: 2, textDirection: TextDirection.rtl),
      );
      await tester.pumpAndSettle();

      final afterFirstRect = itemRectForIcon(tester, 'icon_home');
      final afterLastRect = itemRectForIcon(tester, 'icon_favorites');

      expect(afterFirstRect.right, closeTo(initialFirstRect.right, 0.01));
      expect(afterLastRect.left, closeTo(initialLastRect.left, 0.01));
    },
  );

  testWidgets(
    'showSelectedTitle animates item width smoothly instead of snapping in one frame',
    (WidgetTester tester) async {
      await tester.pumpWidget(buildBar(currentIndex: 0));
      await tester.pumpAndSettle();

      final initialExploreRect = itemRectForIcon(tester, 'icon_explore');
      final initialBarHeight = tester
          .getRect(find.byType(MyBottomNavigationBar))
          .height;

      // Switch to Explore (index 1).
      await tester.pumpWidget(buildBar(currentIndex: 1));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 60));

      final midExploreRect = itemRectForIcon(tester, 'icon_explore');
      final midBarHeight = tester
          .getRect(find.byType(MyBottomNavigationBar))
          .height;

      await tester.pumpAndSettle();
      final finalExploreRect = itemRectForIcon(tester, 'icon_explore');

      expect(midExploreRect.width, greaterThan(initialExploreRect.width));
      expect(midExploreRect.width, lessThan(finalExploreRect.width));
      expect(midExploreRect.height, closeTo(initialExploreRect.height, 0.01));
      expect(midBarHeight, closeTo(initialBarHeight, 0.01));

      // Unselected titles are omitted from the tree once settled.
      expect(find.text('Home'), findsNothing);
      expect(find.text('Explore'), findsOneWidget);
      expect(find.text('Flashcards'), findsNothing);
      expect(find.text('Favorites'), findsNothing);
    },
  );

  testWidgets(
    'rapidly switching tabs mid-animation settles cleanly on final tab',
    (WidgetTester tester) async {
      await tester.pumpWidget(buildBar(currentIndex: 0));
      await tester.pumpAndSettle();

      await tester.pumpWidget(buildBar(currentIndex: 1));
      await tester.pump(const Duration(milliseconds: 100));

      await tester.pumpWidget(buildBar(currentIndex: 2));
      await tester.pump(const Duration(milliseconds: 100));

      await tester.pumpWidget(buildBar(currentIndex: 3));
      await tester.pumpAndSettle();

      expect(find.text('Home'), findsNothing);
      expect(find.text('Explore'), findsNothing);
      expect(find.text('Flashcards'), findsNothing);
      expect(find.text('Favorites'), findsOneWidget);
    },
  );

  testWidgets(
    'other dynamic display modes animate and settle with hidden parts omitted',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        buildBar(
          currentIndex: 0,
          displayMode: MyBottomNavigationBarDisplayMode.hideSelectedTitle,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Home'), findsNothing);
      expect(find.text('Explore'), findsOneWidget);

      await tester.pumpWidget(
        buildBar(
          currentIndex: 1,
          displayMode: MyBottomNavigationBarDisplayMode.hideSelectedIcon,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('icon_home')), findsOneWidget);
      expect(find.byKey(const ValueKey('icon_explore')), findsNothing);
      expect(find.text('Explore'), findsOneWidget);

      await tester.pumpWidget(
        buildBar(
          currentIndex: 2,
          displayMode: MyBottomNavigationBarDisplayMode.iconToTitle,
          itemAnimation: MyBottomNavigationBarAnimation.bounce,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('icon_flashcards')), findsNothing);
      expect(find.text('Flashcards'), findsOneWidget);
      expect(find.byKey(const ValueKey('icon_home')), findsOneWidget);
      expect(find.text('Home'), findsNothing);
    },
  );
}
