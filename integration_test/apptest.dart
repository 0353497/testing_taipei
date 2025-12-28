// ignore_for_file: avoid_print

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:testing_taipei/main.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  final Duration delayDuration = Duration(milliseconds: 1);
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
      "Dec 16 '25",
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

    await tester.scrollUntilVisible(
      find.text('E-Pay'),
      500,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pumpAndSettle();

    await tester.tap(
      find.ancestor(of: find.text('E-Pay'), matching: find.byType(ListTile)),
    );
    await tester.pumpAndSettle();
    await nextStep('Click the E-Pay radio button');

    await tester.scrollUntilVisible(
      find.text('Book now'),
      500,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Book now'));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 500));
    await nextStep('Click the "Book now" button ');

    final yesButton = find.byKey(Key('dialog_yes_button'));
    expect(yesButton, findsOneWidget);
    await tester.tap(yesButton);
    await tester.pumpAndSettle();
    await nextStep(
      'Click "Yes" in the pop-up window to confirm your reservation.',
    );

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 500));

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    await nextStep('Click the back button to the Home page');

    await tester.tap(find.byIcon(Icons.person));
    await tester.pumpAndSettle();
    await nextStep("Click top right corner icon");

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    await nextStep('Click the back button to the Home page');

    await tester.enterText(find.byType(SearchBar), "");
    await tester.pumpAndSettle();

    final filterIcon = find.byIcon(Icons.filter_list);
    final filterOffIcon = find.byIcon(Icons.filter_list_off);
    final iconToTap = tester.any(filterIcon) ? filterIcon : filterOffIcon;

    await tester.tap(iconToTap);
    await tester.pumpAndSettle();
    await nextStep('Click the "Filter List" icon');

    await tester.tap(find.byKey(ValueKey(3)));
    await tester.tap(find.byKey(ValueKey(3)));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(Slider), Offset(47, 0));
    await tester.pumpAndSettle();

    await nextStep(
      " Select a Rating of 4.5 stars and a Dist of 6.9, then press the search key on the keyboard.",
    );

    await tester.scrollUntilVisible(
      find.text("Residence Pierre & Vacances Premium les Crets"),
      500,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pumpAndSettle();

    final hotelCard = find.ancestor(
      of: find.text("Residence Pierre & Vacances Premium les Crets"),
      matching: find.byType(Card),
    );

    final bookButtonInCard = find.descendant(
      of: hotelCard,
      matching: find.text("Book"),
    );

    await tester.tap(bookButtonInCard);
    await tester.pumpAndSettle();
    await nextStep(
      'Click the listing item "Residence Pierre & Vacances Premium les Crets',
    );

    await tester.tap(find.byKey(Key("roomSelection")));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text("Two-Bedroom Apartment - Open Mountain View"),
      1200,
      scrollable: find.byType(Scrollable).last,
    );

    await tester.tap(find.text("Two-Bedroom Apartment - Open Mountain View"));
    await tester.pumpAndSettle();

    await nextStep(
      'Click the Room selection label button & Scroll down the room list to the "Two-Bedroom Apartment - Open Mountain View" item & Click the item',
    );

    await tester.enterText(
      find.widgetWithText(TextFormField, 'First Name'),
      "Taylor",
    );
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Last Name'),
      "Hutchinson",
    );
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Check-in Date'),
      "Dec 21 '25",
    );
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Check-out Date'),
      "23/12/25",
    );
    await tester.pumpAndSettle();

    for (int i = 0; i < 4; i++) {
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

    for (int i = 0; i < 8; i++) {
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
    await nextStep(
      """Enter check-in date & Enter check-out date & Enter the number of adults & Enter the number of children""",
    );

    await tester.scrollUntilVisible(
      find.textContaining('For business with a meeting room'),
      500,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pumpAndSettle();

    await tester.tap(
      find.ancestor(
        of: find.textContaining('For business with a meeting room'),
        matching: find.byType(ListTile),
      ),
    );
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text("Book now"),
      500,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pumpAndSettle(const Duration(milliseconds: 500));
    await tester.tap(find.text('Book now'));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 500));

    await tester.tap(find.byKey(Key('dialog_yes_button')));
    await tester.pumpAndSettle();
    await nextStep(
      """Click For business with a meeting room radio button & Click the "Book now" button & Click "Yes" in the pop-up window""",
    );

    await tester.tap(find.byIcon(Icons.calendar_month));
    await tester.pumpAndSettle();
    await nextStep('Click the "Calendar Clock" icon');

    await tester.tap(find.byIcon(Icons.calendar_month));
    await tester.pumpAndSettle();
    await nextStep('Click the "Calendar Clock" icon');

    await tester.tap(find.byIcon(Icons.calendar_month));
    await tester.pumpAndSettle();
    await nextStep('Click the "Calendar Clock" icon');

    await tester.tap(find.byIcon(Icons.attach_money));
    await tester.pumpAndSettle();
    await nextStep('Click the "Attach Money" icon');

    await tester.tap(find.byIcon(Icons.attach_money));
    await tester.pumpAndSettle();
    await nextStep('Click the "Attach Money" icon');

    await tester.tap(find.byIcon(Icons.attach_money));
    await tester.pumpAndSettle();
    await nextStep('Click the "Attach Money" icon');

    await tester.pumpAndSettle();
    await tester.tap(find.text("My Booking CAL"));
    await tester.pumpAndSettle();

    await tester.pumpAndSettle();
    await tester.tap(find.text("My Booking CAL"));
    await tester.pumpAndSettle();
    await nextStep('Click the "My Booking CAL" button');

    await tester.tap(find.byIcon(Icons.arrow_forward_ios));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.arrow_forward_ios));
    await tester.pumpAndSettle();
    await nextStep(
      'Click the control to move to the NEXT month in the calendar',
    );

    await tester.tap(find.byIcon(Icons.arrow_back_ios));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.arrow_back_ios));
    await tester.pumpAndSettle();
    await nextStep('Display two highlighted booking dates in October');

    await tester.tap(find.byIcon(Icons.arrow_forward_ios));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.arrow_forward_ios));
    await tester.pumpAndSettle();

    await tester.tap(find.text('21'));
    await tester.pumpAndSettle();
    await nextStep('Click December 21 to view booking records');

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    await nextStep('Go back My Booking CAL');

    await tester.tap(find.text("My Booking CAL"));
    await tester.pumpAndSettle();
    await nextStep('Display My Booking CAL');

    final currentMonthText = find.text('December 2025');
    if (!tester.any(currentMonthText)) {
      await tester.tap(find.byIcon(Icons.arrow_forward_ios));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.arrow_forward_ios));
      await tester.pumpAndSettle();
    }

    await tester.tap(find.text('15'));
    await tester.pumpAndSettle();
    await nextStep('Click December 15 to view booking records');
  });
}
