import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stageseat_app/main.dart';

void main() {
  testWidgets('Renders app without crashing', (WidgetTester tester) async {
    // Set standard phone screen dimensions for widget test
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const StageSeatApp());
    expect(find.byType(StageSeatApp), findsOneWidget);
  });
}