import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:tarot_flutter/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // flutter_secure_storage has no native plugin in widget tests; mock its
  // method channel to behave like empty storage (no token).
  const channel = MethodChannel('plugins.it_nomads.com/flutter_secure_storage');

  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      switch (call.method) {
        case 'read':
          return null;
        case 'readAll':
          return <String, String>{};
        default:
          return null;
      }
    });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  testWidgets('App boots to the login screen when unauthenticated',
      (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: TarotApp()));
    // Let async token-restore + redirect + first frames settle.
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 500));

    // Login screen shows the Thai tagline.
    expect(find.text('ไพ่ทาโรต์พยากรณ์ด้วย AI'), findsOneWidget);
  });
}
