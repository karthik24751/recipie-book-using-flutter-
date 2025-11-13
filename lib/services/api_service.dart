import 'dart:convert';
import 'dart:math';
import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import '../models/recipe_model.dart';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  final Dio _dio = Dio();
  static const String _baseUrl = 'https://www.themealdb.com/api/json/v1/1';

  Future<List<RecipeModel>> fetchRecipes() async {
    try {
      final response = await _dio.get('$_baseUrl/search.php?s=');
      
      if (response.statusCode == 200 && response.data['meals'] != null) {
        final meals = response.data['meals'] as List;
        return meals.map((meal) => _convertMealToRecipe(meal)).toList();
      }
      
      return await _loadLocalRecipes();
    } catch (e) {
      return await _loadLocalRecipes();
    }
  }

  Future<List<RecipeModel>> searchRecipes(String query) async {
    try {
      final response = await _dio.get('$_baseUrl/search.php?s=$query');
      
      if (response.statusCode == 200 && response.data['meals'] != null) {
        final meals = response.data['meals'] as List;
        return meals.map((meal) => _convertMealToRecipe(meal)).toList();
      }
      
      return [];
    } catch (e) {
      final allRecipes = await _loadLocalRecipes();
      return allRecipes.where((recipe) => 
        recipe.title.toLowerCase().contains(query.toLowerCase()) ||
        recipe.cuisine.toLowerCase().contains(query.toLowerCase()) ||
        recipe.tags.any((tag) => tag.toLowerCase().contains(query.toLowerCase()))
      ).toList();
    }
  }

  Future<List<RecipeModel>> getRecipesByCategory(String category) async {
    try {
      final response = await _dio.get('$_baseUrl/filter.php?c=$category');
      
      if (response.statusCode == 200 && response.data['meals'] != null) {
        final meals = response.data['meals'] as List;
        return meals.map((meal) => _convertMealToRecipe(meal)).toList();
      }
      
      return [];
    } catch (e) {
      final allRecipes = await _loadLocalRecipes();
      return allRecipes.where((recipe) => 
        recipe.cuisine.toLowerCase() == category.toLowerCase()
      ).toList();
    }
  }

  Future<List<RecipeModel>> _loadLocalRecipes() async {
    try {
      final String jsonString = await rootBundle.loadString('assets/data/recipes.json');
      final List<dynamic> jsonData = json.decode(jsonString);
      return jsonData.map((json) => RecipeModel.fromJson(json)).toList();
    } catch (e) {
      return _generateSampleRecipes();
    }
  }

  RecipeModel _convertMealToRecipe(Map<String, dynamic> meal) {
    final ingredients = <String>[];
    final instructions = <String>[];
    
    for (int i = 1; i <= 20; i++) {
      final ingredient = meal['strIngredient$i'];
      final measure = meal['strMeasure$i'];
      
      if (ingredient != null && ingredient.toString().trim().isNotEmpty) {
        final fullIngredient = measure != null && measure.toString().trim().isNotEmpty
            ? '${measure.toString().trim()} ${ingredient.toString().trim()}'
            : ingredient.toString().trim();
        ingredients.add(fullIngredient);
      }
    }
    
    if (meal['strInstructions'] != null) {
      final instructionText = meal['strInstructions'].toString();
      instructions.addAll(
        instructionText.split('\r\n')
            .where((step) => step.trim().isNotEmpty)
            .map((step) => step.trim())
            .toList()
      );
    }

    final random = Random();
    final cuisines = ['Italian', 'Mexican', 'Asian', 'American', 'Mediterranean', 'Indian'];
    final difficulties = ['Easy', 'Medium', 'Hard'];
    
    return RecipeModel(
      id: meal['idMeal'] ?? DateTime.now().millisecondsSinceEpoch.toString(),
      title: meal['strMeal'] ?? 'Unknown Recipe',
      description: 'Delicious ${meal['strMeal'] ?? 'recipe'} with authentic flavors and easy-to-follow instructions.',
      imageUrl: meal['strMealThumb'] ?? 'https://via.placeholder.com/300',
      cuisine: meal['strArea'] ?? cuisines[random.nextInt(cuisines.length)],
      prepTimeMinutes: 15 + random.nextInt(30),
      cookTimeMinutes: 20 + random.nextInt(60),
      servings: 2 + random.nextInt(6),
      difficulty: difficulties[random.nextInt(difficulties.length)],
      ingredients: ingredients,
      instructions: instructions,
      tags: [
        meal['strCategory'] ?? 'Main Course',
        meal['strArea'] ?? 'International',
        if (random.nextBool()) 'Popular',
        if (random.nextBool()) 'Quick',
      ],
      nutrition: NutritionInfo(
        calories: 200 + random.nextInt(600),
        protein: 10.0 + random.nextDouble() * 40,
        carbs: 20.0 + random.nextDouble() * 60,
        fat: 5.0 + random.nextDouble() * 25,
        fiber: 2.0 + random.nextDouble() * 10,
        sugar: 5.0 + random.nextDouble() * 20,
        sodium: 300.0 + random.nextDouble() * 1000,
      ),
      rating: 3.5 + random.nextDouble() * 1.5,
      reviewCount: random.nextInt(1000) + 10,
      author: 'Chef ${['Marco', 'Sofia', 'Ahmed', 'Priya', 'Jean'][random.nextInt(5)]}',
      createdAt: DateTime.now().subtract(Duration(days: random.nextInt(365))),
      isVegetarian: random.nextBool(),
      isVegan: random.nextBool(),
      isGlutenFree: random.nextBool(),
      isDairyFree: random.nextBool(),
    );
  }

  List<RecipeModel> _generateSampleRecipes() {
    final random = Random();
    final sampleRecipes = <RecipeModel>[];

    final recipeData = [
      {
        'title': 'Spaghetti Carbonara',
        'cuisine': 'Italian',
        'image': 'https://images.unsplash.com/photo-1621996346565-e3dbc353d2e5?w=400',
        'ingredients': ['400g Spaghetti', '200g Pancetta', '4 Eggs', '100g Parmesan', 'Black Pepper', 'Salt'],
        'instructions': ['Boil pasta in salted water', 'Cook pancetta until crispy', 'Whisk eggs with cheese', 'Combine hot pasta with egg mixture', 'Add pancetta and serve'],
      },
      {
        'title': 'Chicken Tikka Masala',
        'cuisine': 'Indian',
        'image': 'https://images.unsplash.com/photo-1565557623262-b51c2513a641?w=400',
        'ingredients': ['500g Chicken', '200ml Coconut Milk', '400g Tomatoes', '2 Onions', 'Garam Masala', 'Ginger', 'Garlic'],
        'instructions': ['Marinate chicken in spices', 'Grill chicken pieces', 'Make tomato-based sauce', 'Add coconut milk', 'Simmer with chicken'],
      },
      {
        'title': 'Beef Tacos',
        'cuisine': 'Mexican',
        'image': 'https://images.unsplash.com/photo-1565299624946-b28f40a0ca4b?w=400',
        'ingredients': ['500g Ground Beef', '8 Taco Shells', '200g Cheese', '2 Tomatoes', '1 Lettuce', 'Sour Cream', 'Salsa'],
        'instructions': ['Brown the ground beef', 'Season with taco spices', 'Warm taco shells', 'Fill with beef and toppings', 'Serve immediately'],
      },
      {
        'title': 'Caesar Salad',
        'cuisine': 'American',
        'image': 'https://images.unsplash.com/photo-1546793665-c74683f339c1?w=400',
        'ingredients': ['2 Romaine Hearts', '100g Parmesan', '2 Eggs', '4 Anchovies', 'Croutons', 'Lemon', 'Olive Oil'],
        'instructions': ['Make Caesar dressing', 'Wash and chop romaine', 'Toss with dressing', 'Add croutons and cheese', 'Serve fresh'],
      },
      {
        'title': 'Pad Thai',
        'cuisine': 'Thai',
        'image': 'https://images.unsplash.com/photo-1559314809-0f31657def5e?w=400',
        'ingredients': ['200g Rice Noodles', '200g Shrimp', '2 Eggs', 'Bean Sprouts', 'Peanuts', 'Lime', 'Fish Sauce'],
        'instructions': ['Soak rice noodles', 'Stir-fry shrimp and eggs', 'Add noodles and sauce', 'Toss with vegetables', 'Garnish with peanuts and lime'],
      },
    ];

    for (int i = 0; i < recipeData.length; i++) {
      final recipe = recipeData[i];
      final difficulties = ['Easy', 'Medium', 'Hard'];
      
      sampleRecipes.add(RecipeModel(
        id: 'sample_$i',
        title: recipe['title'] as String,
        description: 'Delicious ${recipe['title']} with authentic flavors and easy-to-follow instructions.',
        imageUrl: recipe['image'] as String,
        cuisine: recipe['cuisine'] as String,
        prepTimeMinutes: 15 + random.nextInt(30),
        cookTimeMinutes: 20 + random.nextInt(60),
        servings: 2 + random.nextInt(6),
        difficulty: difficulties[random.nextInt(difficulties.length)],
        ingredients: recipe['ingredients'] as List<String>,
        instructions: recipe['instructions'] as List<String>,
        tags: [
          recipe['cuisine'] as String,
          'Popular',
          if (random.nextBool()) 'Quick',
          if (random.nextBool()) 'Healthy',
        ],
        nutrition: NutritionInfo(
          calories: 200 + random.nextInt(600),
          protein: 10.0 + random.nextDouble() * 40,
          carbs: 20.0 + random.nextDouble() * 60,
          fat: 5.0 + random.nextDouble() * 25,
          fiber: 2.0 + random.nextDouble() * 10,
          sugar: 5.0 + random.nextDouble() * 20,
          sodium: 300.0 + random.nextDouble() * 1000,
        ),
        rating: 3.5 + random.nextDouble() * 1.5,
        reviewCount: random.nextInt(1000) + 10,
        author: 'Chef ${['Marco', 'Sofia', 'Ahmed', 'Priya', 'Jean'][random.nextInt(5)]}',
        createdAt: DateTime.now().subtract(Duration(days: random.nextInt(365))),
        isVegetarian: i == 3, // Caesar Salad
        isVegan: false,
        isGlutenFree: i == 3, // Caesar Salad (can be made GF)
        isDairyFree: i == 4, // Pad Thai
      ));
    }

    return sampleRecipes;
  }

  Future<List<String>> getCategories() async {
    try {
      final response = await _dio.get('$_baseUrl/categories.php');
      
      if (response.statusCode == 200 && response.data['categories'] != null) {
        final categories = response.data['categories'] as List;
        return categories.map((cat) => cat['strCategory'] as String).toList();
      }
      
      return ['Italian', 'Mexican', 'Asian', 'American', 'Mediterranean', 'Indian', 'Thai', 'French'];
    } catch (e) {
      return ['Italian', 'Mexican', 'Asian', 'American', 'Mediterranean', 'Indian', 'Thai', 'French'];
    }
  }

  Future<List<String>> getCuisines() async {
    return ['Italian', 'Mexican', 'Asian', 'American', 'Mediterranean', 'Indian', 'Thai', 'French', 'Chinese', 'Japanese'];
  }
}
