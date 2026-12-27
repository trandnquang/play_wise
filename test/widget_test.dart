import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:play_wise/core/constants/app_strings.dart';
import 'package:play_wise/features/auth/screens/login_screen.dart';
import 'package:play_wise/features/auth/screens/splash_screen.dart';
import 'package:play_wise/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  testWidgets('SplashScreen navigates to LoginScreen and Guest Mode opens AppShell', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const PlayWiseApp(
        home: SplashScreen(minimumDuration: Duration(milliseconds: 50)),
      ),
    );

    expect(find.text(AppStrings.appName), findsOneWidget);

    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.text('Tiếp tục với Chế độ Khách'), findsOneWidget);

    await tester.tap(find.text('Tiếp tục với Chế độ Khách'));
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.tabDiscover), findsWidgets);
    expect(find.text(AppStrings.tabWishlist), findsWidgets);
    expect(find.text(AppStrings.tabProfile), findsWidgets);
  });

  testWidgets('LoginScreen shows Vietnamese validation messages when empty', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const PlayWiseApp(home: LoginScreen()));

    await tester.tap(find.widgetWithText(FilledButton, 'Đăng nhập'));
    await tester.pump();

    expect(find.text('Vui lòng nhập địa chỉ email.'), findsOneWidget);
    expect(find.text('Vui lòng nhập mật khẩu.'), findsOneWidget);
  });
}
