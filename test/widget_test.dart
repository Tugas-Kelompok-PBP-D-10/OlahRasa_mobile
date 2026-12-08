import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:olahrasa_mobile/pages/landing_page.dart';

void main() {
  testWidgets('Landing page renders correctly', (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: LandingPage(onLogin: () {}, onRegister: () {}),
      ),
    );

    expect(find.text('Welcome to'), findsOneWidget);
    expect(find.text('OlahRasa'), findsOneWidget);
    expect(find.text('GET STARTED'), findsOneWidget);
    expect(find.text('LOG IN'), findsOneWidget);
  });

  testWidgets('Landing page login button works', (WidgetTester tester) async {
    bool loginPressed = false;

    await tester.pumpWidget(
      MaterialApp(
        home: LandingPage(
          onLogin: () {
            loginPressed = true;
          },
          onRegister: () {},
        ),
      ),
    );

    await tester.ensureVisible(find.text('LOG IN'));
    await tester.tap(find.text('LOG IN'));
    await tester.pump();

    expect(loginPressed, isTrue);
  });

  testWidgets('Landing page register button works', (
    WidgetTester tester,
  ) async {
    bool registerPressed = false;

    await tester.pumpWidget(
      MaterialApp(
        home: LandingPage(
          onLogin: () {},
          onRegister: () {
            registerPressed = true;
          },
        ),
      ),
    );

    await tester.ensureVisible(find.text('GET STARTED'));
    await tester.tap(find.text('GET STARTED'));
    await tester.pump();

    expect(registerPressed, isTrue);
  });
}
