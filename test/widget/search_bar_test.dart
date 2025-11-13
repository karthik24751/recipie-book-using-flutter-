import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flavorverse/widgets/search_bar.dart';

void main() {
  group('CustomSearchBar Widget Tests', () {
    testWidgets('should display hint text correctly', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CustomSearchBar(
              hintText: 'Search recipes...',
            ),
          ),
        ),
      );

      expect(find.text('Search recipes...'), findsOneWidget);
    });

    testWidgets('should show search icon', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CustomSearchBar(),
          ),
        ),
      );

      expect(find.byIcon(Icons.search), findsOneWidget);
    });

    testWidgets('should show filter button when enabled', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CustomSearchBar(
              showFilterButton: true,
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.tune), findsOneWidget);
    });

    testWidgets('should hide filter button when disabled', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CustomSearchBar(
              showFilterButton: false,
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.tune), findsNothing);
    });

    testWidgets('should call onChanged when text changes', (WidgetTester tester) async {
      String changedText = '';
      
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CustomSearchBar(
              onChanged: (text) {
                changedText = text;
              },
            ),
          ),
        ),
      );

      await tester.enterText(find.byType(TextField), 'pasta');
      expect(changedText, 'pasta');
    });

    testWidgets('should call onSubmitted when submitted', (WidgetTester tester) async {
      String submittedText = '';
      
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CustomSearchBar(
              onSubmitted: (text) {
                submittedText = text;
              },
            ),
          ),
        ),
      );

      await tester.enterText(find.byType(TextField), 'chicken');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      expect(submittedText, 'chicken');
    });

    testWidgets('should show clear button when text is entered', (WidgetTester tester) async {
      final controller = TextEditingController();
      
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CustomSearchBar(
              controller: controller,
            ),
          ),
        ),
      );

      // Initially no clear button
      expect(find.byIcon(Icons.clear), findsNothing);

      // Enter text
      await tester.enterText(find.byType(TextField), 'test');
      await tester.pump();

      // Clear button should appear
      expect(find.byIcon(Icons.clear), findsOneWidget);
    });

    testWidgets('should clear text when clear button is tapped', (WidgetTester tester) async {
      final controller = TextEditingController();
      bool clearCalled = false;
      
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CustomSearchBar(
              controller: controller,
              onClear: () {
                clearCalled = true;
              },
            ),
          ),
        ),
      );

      // Enter text
      await tester.enterText(find.byType(TextField), 'test');
      await tester.pump();

      // Tap clear button
      await tester.tap(find.byIcon(Icons.clear));
      await tester.pump();

      expect(clearCalled, true);
    });

    testWidgets('should show loading indicator when loading', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CustomSearchBar(
              isLoading: true,
            ),
          ),
        ),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('should call onFilterTap when filter button is tapped', (WidgetTester tester) async {
      bool filterTapped = false;
      
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CustomSearchBar(
              showFilterButton: true,
              onFilterTap: () {
                filterTapped = true;
              },
            ),
          ),
        ),
      );

      await tester.tap(find.byIcon(Icons.tune));
      expect(filterTapped, true);
    });

    testWidgets('should handle autofocus correctly', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CustomSearchBar(
              autofocus: true,
            ),
          ),
        ),
      );

      await tester.pump();
      
      // Check that the widget renders without errors
      expect(tester.takeException(), isNull);
    });
  });
}
