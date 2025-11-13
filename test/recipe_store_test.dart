import 'package:flutter_test/flutter_test.dart';
import 'package:flavorverse/stores/recipe_store.dart';
import 'package:flavorverse/models/recipe_model.dart';

void main() {
  group('RecipeStore Tests', () {
    late RecipeStore recipeStore;

    setUp(() {
      recipeStore = RecipeStore();
    });

    test('should initialize with empty recipes', () {
      expect(recipeStore.recipes.isEmpty, true);
      expect(recipeStore.favoriteIds.isEmpty, true);
      expect(recipeStore.isLoading, false);
    });

    test('should filter recipes by search query', () {
      // Add test recipes
      final testRecipes = [
        RecipeModel(
          id: '1',
          title: 'Spaghetti Carbonara',
          description: 'Italian pasta dish',
          imageUrl: 'test.jpg',
          cuisine: 'Italian',
          prepTimeMinutes: 15,
          cookTimeMinutes: 20,
          servings: 4,
          difficulty: 'Medium',
          ingredients: ['pasta', 'eggs', 'cheese'],
          instructions: ['Cook pasta', 'Mix ingredients'],
          tags: ['Italian', 'Pasta'],
          rating: 4.5,
          reviewCount: 100,
          author: 'Chef Test',
          createdAt: DateTime.now(),
          isVegetarian: false,
          isVegan: false,
          isGlutenFree: false,
          isDairyFree: false,
        ),
        RecipeModel(
          id: '2',
          title: 'Chicken Curry',
          description: 'Spicy Indian curry',
          imageUrl: 'test2.jpg',
          cuisine: 'Indian',
          prepTimeMinutes: 30,
          cookTimeMinutes: 45,
          servings: 6,
          difficulty: 'Hard',
          ingredients: ['chicken', 'spices', 'coconut milk'],
          instructions: ['Marinate chicken', 'Cook curry'],
          tags: ['Indian', 'Spicy'],
          rating: 4.7,
          reviewCount: 200,
          author: 'Chef Test',
          createdAt: DateTime.now(),
          isVegetarian: false,
          isVegan: false,
          isGlutenFree: true,
          isDairyFree: false,
        ),
      ];

      recipeStore.recipes.addAll(testRecipes);
      
      // Test search functionality
      recipeStore.searchQuery = 'pasta';
      final filteredRecipes = recipeStore.filteredRecipes;
      
      expect(filteredRecipes.length, 1);
      expect(filteredRecipes.first.title, 'Spaghetti Carbonara');
    });

    test('should filter recipes by cuisine', () {
      // Add test recipes
      final testRecipes = [
        RecipeModel(
          id: '1',
          title: 'Spaghetti Carbonara',
          description: 'Italian pasta dish',
          imageUrl: 'test.jpg',
          cuisine: 'Italian',
          prepTimeMinutes: 15,
          cookTimeMinutes: 20,
          servings: 4,
          difficulty: 'Medium',
          ingredients: ['pasta', 'eggs', 'cheese'],
          instructions: ['Cook pasta', 'Mix ingredients'],
          tags: ['Italian', 'Pasta'],
          rating: 4.5,
          reviewCount: 100,
          author: 'Chef Test',
          createdAt: DateTime.now(),
          isVegetarian: false,
          isVegan: false,
          isGlutenFree: false,
          isDairyFree: false,
        ),
        RecipeModel(
          id: '2',
          title: 'Chicken Curry',
          description: 'Spicy Indian curry',
          imageUrl: 'test2.jpg',
          cuisine: 'Indian',
          prepTimeMinutes: 30,
          cookTimeMinutes: 45,
          servings: 6,
          difficulty: 'Hard',
          ingredients: ['chicken', 'spices', 'coconut milk'],
          instructions: ['Marinate chicken', 'Cook curry'],
          tags: ['Indian', 'Spicy'],
          rating: 4.7,
          reviewCount: 200,
          author: 'Chef Test',
          createdAt: DateTime.now(),
          isVegetarian: false,
          isVegan: false,
          isGlutenFree: true,
          isDairyFree: false,
        ),
      ];

      recipeStore.recipes.addAll(testRecipes);
      
      // Test cuisine filter
      recipeStore.setCuisineFilter('Italian');
      final filteredRecipes = recipeStore.filteredRecipes;
      
      expect(filteredRecipes.length, 1);
      expect(filteredRecipes.first.cuisine, 'Italian');
    });

    test('should filter recipes by dietary preferences', () {
      // Add test recipes
      final testRecipes = [
        RecipeModel(
          id: '1',
          title: 'Vegetable Salad',
          description: 'Fresh vegetable salad',
          imageUrl: 'test.jpg',
          cuisine: 'Mediterranean',
          prepTimeMinutes: 10,
          cookTimeMinutes: 0,
          servings: 2,
          difficulty: 'Easy',
          ingredients: ['lettuce', 'tomatoes', 'cucumber'],
          instructions: ['Chop vegetables', 'Mix together'],
          tags: ['Healthy', 'Vegetarian'],
          rating: 4.2,
          reviewCount: 50,
          author: 'Chef Test',
          createdAt: DateTime.now(),
          isVegetarian: true,
          isVegan: true,
          isGlutenFree: true,
          isDairyFree: true,
        ),
        RecipeModel(
          id: '2',
          title: 'Beef Steak',
          description: 'Grilled beef steak',
          imageUrl: 'test2.jpg',
          cuisine: 'American',
          prepTimeMinutes: 5,
          cookTimeMinutes: 15,
          servings: 2,
          difficulty: 'Medium',
          ingredients: ['beef steak', 'salt', 'pepper'],
          instructions: ['Season steak', 'Grill steak'],
          tags: ['Meat', 'Grilled'],
          rating: 4.8,
          reviewCount: 300,
          author: 'Chef Test',
          createdAt: DateTime.now(),
          isVegetarian: false,
          isVegan: false,
          isGlutenFree: true,
          isDairyFree: true,
        ),
      ];

      recipeStore.recipes.addAll(testRecipes);
      
      // Test vegetarian filter
      recipeStore.toggleVegetarianFilter();
      final filteredRecipes = recipeStore.filteredRecipes;
      
      expect(filteredRecipes.length, 1);
      expect(filteredRecipes.first.isVegetarian, true);
    });

    test('should sort recipes correctly', () {
      // Add test recipes with different ratings
      final testRecipes = [
        RecipeModel(
          id: '1',
          title: 'Recipe A',
          description: 'Test recipe A',
          imageUrl: 'test.jpg',
          cuisine: 'Italian',
          prepTimeMinutes: 30,
          cookTimeMinutes: 20,
          servings: 4,
          difficulty: 'Medium',
          ingredients: ['ingredient1'],
          instructions: ['step1'],
          tags: ['tag1'],
          rating: 4.2,
          reviewCount: 100,
          author: 'Chef Test',
          createdAt: DateTime.now(),
          isVegetarian: false,
          isVegan: false,
          isGlutenFree: false,
          isDairyFree: false,
        ),
        RecipeModel(
          id: '2',
          title: 'Recipe B',
          description: 'Test recipe B',
          imageUrl: 'test2.jpg',
          cuisine: 'Indian',
          prepTimeMinutes: 15,
          cookTimeMinutes: 45,
          servings: 6,
          difficulty: 'Hard',
          ingredients: ['ingredient2'],
          instructions: ['step2'],
          tags: ['tag2'],
          rating: 4.8,
          reviewCount: 200,
          author: 'Chef Test',
          createdAt: DateTime.now(),
          isVegetarian: false,
          isVegan: false,
          isGlutenFree: true,
          isDairyFree: false,
        ),
      ];

      recipeStore.recipes.addAll(testRecipes);
      
      // Test rating sort (default)
      recipeStore.setSortBy('rating');
      final sortedByRating = recipeStore.filteredRecipes;
      expect(sortedByRating.first.rating, 4.8);
      
      // Test time sort
      recipeStore.setSortBy('time');
      final sortedByTime = recipeStore.filteredRecipes;
      expect(sortedByTime.first.totalTimeMinutes, 50); // 30 + 20
    });

    test('should manage favorites correctly', () {
      expect(recipeStore.isFavorite('test_id'), false);
      
      // Add to favorites
      recipeStore.favoriteIds.add('test_id');
      expect(recipeStore.isFavorite('test_id'), true);
      expect(recipeStore.totalFavorites, 1);
      
      // Remove from favorites
      recipeStore.favoriteIds.remove('test_id');
      expect(recipeStore.isFavorite('test_id'), false);
      expect(recipeStore.totalFavorites, 0);
    });

    test('should calculate statistics correctly', () {
      final testRecipes = [
        RecipeModel(
          id: '1',
          title: 'Recipe 1',
          description: 'Test recipe 1',
          imageUrl: 'test.jpg',
          cuisine: 'Italian',
          prepTimeMinutes: 15,
          cookTimeMinutes: 20,
          servings: 4,
          difficulty: 'Medium',
          ingredients: ['ingredient1'],
          instructions: ['step1'],
          tags: ['tag1'],
          rating: 4.0,
          reviewCount: 100,
          author: 'Chef Test',
          createdAt: DateTime.now(),
          isVegetarian: false,
          isVegan: false,
          isGlutenFree: false,
          isDairyFree: false,
        ),
        RecipeModel(
          id: '2',
          title: 'Recipe 2',
          description: 'Test recipe 2',
          imageUrl: 'test2.jpg',
          cuisine: 'Italian',
          prepTimeMinutes: 30,
          cookTimeMinutes: 45,
          servings: 6,
          difficulty: 'Hard',
          ingredients: ['ingredient2'],
          instructions: ['step2'],
          tags: ['tag2'],
          rating: 5.0,
          reviewCount: 200,
          author: 'Chef Test',
          createdAt: DateTime.now(),
          isVegetarian: false,
          isVegan: false,
          isGlutenFree: true,
          isDairyFree: false,
        ),
      ];

      recipeStore.recipes.addAll(testRecipes);
      
      expect(recipeStore.totalRecipes, 2);
      expect(recipeStore.averageRating, 4.5);
      
      final cuisineStats = recipeStore.cuisineStats;
      expect(cuisineStats['Italian'], 2);
    });
  });
}
