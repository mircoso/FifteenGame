import 'package:fifteen_game/src/ui/donate_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('the donate button opens the Ko-fi page', (tester) async {
    const channel = MethodChannel('plugins.flutter.io/url_launcher');
    final opened = <Object?>[];
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(channel, (call) async {
      if (call.method == 'launch') opened.add((call.arguments as Map)['url']);
      return true;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));

    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: DonateButton(visible: true))),
    );
    await tester.tap(find.text('Donate'));
    await tester.pump();

    expect(opened, ['https://ko-fi.com/mircoso']);
  });

  testWidgets('the store apps show no donate button', (tester) async {
    // Tests do not run on the web, like the Android and iOS apps.
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: DonateButton())),
    );
    expect(find.text('Donate'), findsNothing);
  });
}
