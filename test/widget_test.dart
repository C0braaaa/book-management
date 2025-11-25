// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_book_management/main.dart';
import 'package:flutter_book_management/pages/splash_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() async {
    // Thiết lập giá trị giả lập cho SharedPreferences
    SharedPreferences.setMockInitialValues({
      'isFirstTime': true,
      'isLoggedIn': false,
    });
  });

  testWidgets('Kiểm tra ứng dụng bắt đầu với SplashPage', (WidgetTester tester) async {
    // Khởi tạo widget và kích hoạt frame
    await tester.pumpWidget(const MyApp());

    // Kiểm tra xem ứng dụng có bắt đầu với MaterialApp và SplashPage
    expect(find.byType(MaterialApp), findsOneWidget);
    expect(find.byType(SplashPage), findsOneWidget);

    // Đợi timer của splash screen (3 giây)
    await tester.pump(const Duration(seconds: 3));
    
    // Xử lý các frame còn lại
    await tester.pumpAndSettle();
  });
}
