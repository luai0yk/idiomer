import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:idiomer/app/theme/material_theme.dart';
import 'package:idiomer/core/utils/helpers/ui/app_navigator.dart';
import 'package:idiomer/core/utils/helpers/ui/toast_helper.dart';
import 'package:idiomer/shared/widgets/misc/my_toast.dart';

void main() {
  testWidgets('ToastHelper defaults to bottom and supports top position', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: AppNavigator.key,
        theme: const MaterialTheme().light(),
        home: const Scaffold(body: SizedBox.shrink()),
      ),
    );

    ToastHelper.show(msg: 'Bottom toast');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));

    final bottomToast = tester.widget<MyToast>(find.byType(MyToast));
    expect(bottomToast.position, ToastPosition.bottom);
    final bottomPositioned = tester.widget<Positioned>(
      find.descendant(
        of: find.byType(MyToast),
        matching: find.byType(Positioned),
      ),
    );
    expect(bottomPositioned.bottom, isNotNull);
    expect(bottomPositioned.top, isNull);

    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    ToastHelper.show(msg: 'Top toast', position: ToastPosition.top);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));

    final topToast = tester.widget<MyToast>(find.byType(MyToast));
    expect(topToast.position, ToastPosition.top);
    final topPositioned = tester.widget<Positioned>(
      find.descendant(
        of: find.byType(MyToast),
        matching: find.byType(Positioned),
      ),
    );
    expect(topPositioned.top, isNotNull);
    expect(topPositioned.bottom, isNull);

    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
  });
}
