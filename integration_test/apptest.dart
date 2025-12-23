// ignore_for_file: avoid_print

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:testing_taipei/main.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  final Duration delayDuration = Duration(seconds: 1);
  testWidgets("The Alps' Hotel", (tester) async {
    int stepNumber = 0;

    Future<void> nextStep(String description) async {
      stepNumber++;
      await Future.delayed(delayDuration);
      print("Step No: $stepNumber,$description");
    }

    await tester.pumpWidget(MyApp());
    await tester.pumpAndSettle();
    await nextStep("Application starts normally");

    await tester.scrollUntilVisible(
      find.text("Appartement Meribel"),
      1200,
      scrollable: find.byType(Scrollable).last,
    );
    await nextStep("Scroll to the bottom of the hotel list");

    await tester.enterText(find.byType(SearchBar), "Appartement Meribel");
    await tester.pumpAndSettle();
    await nextStep(
      "Perform a search after entering the search term in the search bar",
    );

    await tester.tap(find.text("Book"));
    await tester.pumpAndSettle();
    await nextStep('Click the listing item "Appartement Meribel"');

    await tester.tap(find.byKey(Key("guestRevies")));
    await tester.pumpAndSettle();
    await nextStep("Click the Guest reviews tab button");

    await tester.scrollUntilVisible(
      find.text("Miles"),
      1200,
      scrollable: find.byType(Scrollable).last,
    );
    await nextStep(
      'Scroll down the Reviews list to the 4th Review (published by "Miles")',
    );

    await tester.tap(find.byKey(Key("roomSelection")));
    await tester.pumpAndSettle();
    await nextStep("Click the Room selection label button");

    await tester.scrollUntilVisible(
      find.byKey(Key("tapRoom")),
      1200,
      scrollable: find.byType(Scrollable).last,
    );
    await nextStep('Scroll down the room list to the "Great Family Room" item');

    await tester.tap(find.byKey(Key("tapRoom")));
    await tester.pumpAndSettle();
    await nextStep('Click the "Great Family Room" item');

    // Booking Confirmation Steps
    await tester.enterText(
      find.widgetWithText(TextFormField, 'First Name'),
      "Taylor",
    );
    await tester.pumpAndSettle();
    await nextStep('Enter First Name ');

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Last Name'),
      "Hutchinson",
    );
    await tester.pumpAndSettle();
    await nextStep('Enter Last Name ');

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Check-in Date'),
      "Dec 15 '25",
    );
    await tester.pumpAndSettle();
    await nextStep('Enter check-in date ');

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Check-out Date'),
      "02/12/25",
    );
    await tester.pumpAndSettle();
    await nextStep('Enter check-out ');

    for (int i = 0; i < 3; i++) {
      await tester.tap(
        find.descendant(
          of: find.ancestor(
            of: find.text('Adults'),
            matching: find.byType(Container),
          ),
          matching: find.byIcon(Icons.add),
        ),
      );
      await tester.pumpAndSettle();
    }
    await nextStep('Enter the number of adults ');

    for (int i = 0; i < 3; i++) {
      await tester.tap(
        find.descendant(
          of: find.ancestor(
            of: find.text('Children'),
            matching: find.byType(Container),
          ),
          matching: find.byIcon(Icons.add),
        ),
      );
      await tester.pumpAndSettle();
    }
    await nextStep('Enter the number of children ');

    await tester.tap(
      find.ancestor(of: find.text('E-Pay'), matching: find.byType(ListTile)),
    );
    await tester.pumpAndSettle();
    await nextStep('Click the E-Pay radio button');

    await tester.tap(find.text('Book now'));
    await tester.pumpAndSettle();
    await nextStep('Click the "Book now" button ');
  });
}
