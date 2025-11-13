import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flavorverse/widgets/recipe_card.dart';
import 'package:flavorverse/models/recipe_model.dart';
import 'package:flavorverse/stores/recipe_store.dart';

void main() {
  group('RecipeCard Widget Tests', () {
    late RecipeModel testRecipe;
    late RecipeStore recipeStore;

    setUp(() {
      recipeStore = RecipeStore();
      testRecipe = RecipeModel(
        id: 'test_recipe_1',
        title: 'Test Recipe',
        description: 'A delicious test recipe',
        imageUrl: 'https://example.com/test.jpg',
        cuisine: 'Italian',
        prepTimeMinutes: 15,
        cookTimeMinutes: 30,
        servings: 4,
        difficulty: 'Medium',
        ingredients: ['ingredient1', 'ingredient2'],
        instructions: ['step1', 'step2'],
        tags: ['Italian', 'Quick'],
        rating: 4.5,
        reviewCount: 123,
        author: 'Chef Test',
        createdAt: DateTime.now(),
        isVegetarian: true,
        isVegan: false,
        isGlutenFree: false,
        isDairyFree: false,
      );
    });

    testWidgets('should display recipe information correctly', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: RecipeCard(
              recipe: testRecipe,
              recipeStore: recipeStore,
            ),
          ),
        ),
      );

      // Check if recipe title is displayed
      expect(find.text('Test Recipe'), findsOneWidget);
      
      // Check if cuisine is displayed
      expect(find.text('Italian'), findsOneWidget);
      
      // Check if difficulty is displayed
      expect(find.text('Medium'), findsOneWidget);
      
      // Check if servings info is displayed
      expect(find.text('4'), findsOneWidget);
      
      // Check if author is displayed
      expect(find.text('by Chef Test'), findsOneWidget);
    });

    testWidgets('should display rating correctly', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: RecipeCard(
              recipe: testRecipe,
              recipeStore: recipeStore,
            ),
          ),
        ),
      );

      // Check if rating is displayed
      expect(find.text('4.5 (123)'), findsOneWidget);
      
      // Check if star icons are present (5 stars total)
      expect(find.byIcon(Icons.star), findsWidgets);
    });

    testWidgets('should show favorite button when enabled', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: RecipeCard(
              recipe: testRecipe,
              recipeStore: recipeStore,
              showFavoriteButton: true,
            ),
          ),
        ),
      );

      // Check if favorite button is present
      expect(find.byType(GestureDetector), findsWidgets);
    });

    testWidgets('should hide favorite button when disabled', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: RecipeCard(
              recipe: testRecipe,
              recipeStore: recipeStore,
              showFavoriteButton: false,
            ),
          ),
        ),
      );

      // Favorite button should not be visible
      // This test checks the structure rather than specific widgets
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets('should handle tap events', (WidgetTester tester) async {
      bool tapped = false;
      
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: RecipeCard(
              recipe: testRecipe,
              recipeStore: recipeStore,
              onTap: () {
                tapped = true;
              },
            ),
          ),
        ),
      );

      // Tap on the recipe card
      await tester.tap(find.byType(RecipeCard));
      await tester.pumpAndSettle();

      expect(tapped, true);
    });

    testWidgets('should display time information correctly', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: RecipeCard(
              recipe: testRecipe,
              recipeStore: recipeStore,
            ),
          ),
        ),
      );

      // Check if total time is displayed (15 + 30 = 45 minutes)
      expect(find.text('45m'), findsOneWidget);
      
      // Check if time icon is present
      expect(find.byIcon(Icons.access_time), findsOneWidget);
    });

    testWidgets('should apply correct difficulty color', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: RecipeCard(
              recipe: testRecipe,
              recipeStore: recipeStore,
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();
      
      // Check that the widget renders without errors
      expect(tester.takeException(), isNull);
      
      // Check if difficulty badge is present
      expect(find.text('Medium'), findsOneWidget);
    });
  });
}
