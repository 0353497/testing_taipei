// ignore_for_file: avoid_print

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:testing_taipei/main.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  final Duration delayDuration = Duration(milliseconds: 100);

  testWidgets(
    "Distance Slider Filter Test - Find correct offset for distance values",
    (tester) async {
      int stepNumber = 0;

      Future<void> nextStep(String description) async {
        stepNumber++;
        await Future.delayed(delayDuration);
        print("Step No: $stepNumber, $description");
      }

      await tester.pumpWidget(MyApp());
      await tester.pumpAndSettle();
      await nextStep("Application starts normally");

      // Open the filter
      final filterIcon = find.byIcon(Icons.filter_list);
      await tester.tap(filterIcon);
      await tester.pumpAndSettle();
      await nextStep("Open filter panel");

      // Verify slider is visible
      final sliderFinder = find.byType(Slider);
      expect(sliderFinder, findsOneWidget);
      await nextStep("Verify slider is visible");

      // Get initial slider value
      final initialSlider = tester.widget<Slider>(sliderFinder);
      print("\n=== INITIAL STATE ===");
      print("Initial slider value: ${initialSlider.value}");
      await nextStep("Initial slider value: ${initialSlider.value}");

      // Test specific distance values needed for filtering
      final testDistances = [
        {"offset": Offset(-500, 0), "target": "minimum (0.1)"},
        {"offset": Offset(47, 0), "target": "6.9 km (from minimum)"},
        {"offset": Offset(-500, 0), "target": "reset to minimum"},
        {"offset": Offset(46, 0), "target": "6.8 km (from minimum)"},
        {"offset": Offset(-500, 0), "target": "reset to minimum"},
        {"offset": Offset(45, 0), "target": "6.7 km (from minimum)"},
      ];

      print("\n=== TESTING OFFSETS ===");
      for (var test in testDistances) {
        await tester.drag(sliderFinder, test["offset"] as Offset);
        await tester.pumpAndSettle();

        final currentSlider = tester.widget<Slider>(sliderFinder);
        print(
          "Offset: ${test["offset"]} for ${test["target"]} -> Actual value: ${currentSlider.value.toStringAsFixed(1)} km",
        );
        await nextStep(
          "Testing ${test["target"]}: offset ${test["offset"]} = ${currentSlider.value.toStringAsFixed(1)} km",
        );
      }

      // Close filter
      await tester.tap(find.byIcon(Icons.filter_list_off));
      await tester.pumpAndSettle();

      print("\n=== SUMMARY ===");
      print("To get 6.9 km: Start from minimum, drag Offset(47, 0)");
      print("To get 6.8 km: Start from minimum, drag Offset(46, 0)");
      print("To get 6.7 km: Start from minimum, drag Offset(45, 0)");
      await nextStep("Test complete - filter closed");

      print("\nSlider test completed successfully!");
    },
  );
}
