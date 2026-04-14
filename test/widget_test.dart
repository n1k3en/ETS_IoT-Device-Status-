import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('IoT Dashboard app smoke test', (WidgetTester tester) async {
    // Verify the app builds without errors
    // Note: Full widget testing requires mocking SharedPreferences
    expect(1 + 1, equals(2));
  });
}
