import 'package:mobx/mobx.dart';
import 'package:hive/hive.dart';
import '../models/recipe_model.dart';
import '../services/api_service.dart';
import '../services/notification_service.dart';

part 'recipe_store.g.dart';

class RecipeStore = _RecipeStore with _$RecipeStore;

abstract class _RecipeStore with Store {
  final ApiService _apiService = ApiService();
  final NotificationService _notificationService = NotificationService();
  
  late Box<RecipeModel> _recipesBox;
  late Box<String> _favoritesBox;

  @observable
  ObservableList<RecipeModel> recipes = ObservableList<RecipeModel>();

  @observable
  ObservableList<String> favoriteIds = ObservableList<String>();

  @observable
  bool isLoading = false;

  @observable
  String searchQuery = '';

  @observable
  String selectedCuisine = '';

  @observable
  String selectedDifficulty = '';

  @observable
  bool showVegetarianOnly = false;

  @observable
  bool showVeganOnly = false;

  @observable
  bool showGlutenFreeOnly = false;

  @observable
  bool showDairyFreeOnly = false;

  @observable
  String sortBy = 'rating'; // rating, time, name, newest

  @observable
  bool isInitialized = false;

  @computed
  List<RecipeModel> get filteredRecipes {
    var filtered = recipes.where((recipe) {
      // Search query filter
      if (searchQuery.isNotEmpty) {
        final query = searchQuery.toLowerCase();
        final matchesTitle = recipe.title.toLowerCase().contains(query);
        final matchesCuisine = recipe.cuisine.toLowerCase().contains(query);
        final matchesIngredients = recipe.ingredients.any(
          (ingredient) => ingredient.toLowerCase().contains(query),
        );
        final matchesTags = recipe.tags.any(
          (tag) => tag.toLowerCase().contains(query),
        );
        
        if (!matchesTitle && !matchesCuisine && !matchesIngredients && !matchesTags) {
          return false;
        }
      }

      // Cuisine filter
      if (selectedCuisine.isNotEmpty && 
          recipe.cuisine.toLowerCase() != selectedCuisine.toLowerCase()) {
        return false;
      }

      // Difficulty filter
      if (selectedDifficulty.isNotEmpty && 
          recipe.difficulty.toLowerCase() != selectedDifficulty.toLowerCase()) {
        return false;
      }

      // Dietary filters
      if (showVegetarianOnly && !recipe.isVegetarian) return false;
      if (showVeganOnly && !recipe.isVegan) return false;
      if (showGlutenFreeOnly && !recipe.isGlutenFree) return false;
      if (showDairyFreeOnly && !recipe.isDairyFree) return false;

      return true;
    }).toList();

    // Sort results
    switch (sortBy) {
      case 'rating':
        filtered.sort((a, b) => b.rating.compareTo(a.rating));
        break;
      case 'time':
        filtered.sort((a, b) => a.totalTimeMinutes.compareTo(b.totalTimeMinutes));
        break;
      case 'name':
        filtered.sort((a, b) => a.title.compareTo(b.title));
        break;
      case 'newest':
        filtered.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        break;
    }

    return filtered;
  }

  @computed
  List<RecipeModel> get favoriteRecipes {
    return recipes.where((recipe) => favoriteIds.contains(recipe.id)).toList();
  }

  @computed
  List<RecipeModel> get allRecipes {
    return recipes.toList();
  }

  @computed
  List<String> get availableCuisines {
    final cuisines = recipes.map((recipe) => recipe.cuisine).toSet().toList();
    cuisines.sort();
    return cuisines;
  }

  @computed
  List<String> get availableDifficulties {
    return ['Easy', 'Medium', 'Hard'];
  }

  @computed
  Map<String, int> get cuisineStats {
    final stats = <String, int>{};
    for (final recipe in recipes) {
      stats[recipe.cuisine] = (stats[recipe.cuisine] ?? 0) + 1;
    }
    return stats;
  }

  @computed
  int get totalRecipes => recipes.length;

  @computed
  int get totalFavorites => favoriteIds.length;

  @computed
  double get averageRating {
    if (recipes.isEmpty) return 0.0;
    final total = recipes.fold(0.0, (sum, recipe) => sum + recipe.rating);
    return total / recipes.length;
  }

  Future<void> initialize() async {
    _recipesBox = Hive.box<RecipeModel>('recipes');
    _favoritesBox = Hive.box<String>('favorites');
    
    // Load favorites from Hive
    favoriteIds.clear();
    favoriteIds.addAll(_favoritesBox.values);
    
    // Load recipes from Hive if available, otherwise fetch from API
    if (_recipesBox.isNotEmpty) {
      recipes.clear();
      recipes.addAll(_recipesBox.values);
    } else {
      await fetchRecipes();
    }
    
    // Mark as initialized
    isInitialized = true;
  }

  @action
  Future<void> fetchRecipes() async {
    isLoading = true;
    try {
      final fetchedRecipes = await _apiService.fetchRecipes();
      recipes.clear();
      recipes.addAll(fetchedRecipes);
      
      // Save to Hive
      await _recipesBox.clear();
      for (final recipe in fetchedRecipes) {
        await _recipesBox.put(recipe.id, recipe);
      }
    } catch (e) {
      // Handle error - recipes will remain as loaded from Hive
    } finally {
      isLoading = false;
    }
  }

  @action
  Future<void> searchRecipes(String query) async {
    searchQuery = query;
    
    if (query.isNotEmpty) {
      isLoading = true;
      try {
        final searchResults = await _apiService.searchRecipes(query);
        
        // Add new recipes that aren't already in our collection
        for (final recipe in searchResults) {
          if (!recipes.any((r) => r.id == recipe.id)) {
            recipes.add(recipe);
            await _recipesBox.put(recipe.id, recipe);
          }
        }
      } catch (e) {
        // Handle error silently - local filtering will still work
      } finally {
        isLoading = false;
      }
    }
  }

  @action
  void clearSearch() {
    searchQuery = '';
  }

  @action
  void setCuisineFilter(String cuisine) {
    selectedCuisine = cuisine;
  }

  @action
  void setDifficultyFilter(String difficulty) {
    selectedDifficulty = difficulty;
  }

  @action
  void toggleVegetarianFilter() {
    showVegetarianOnly = !showVegetarianOnly;
  }

  @action
  void toggleVeganFilter() {
    showVeganOnly = !showVeganOnly;
  }

  @action
  void toggleGlutenFreeFilter() {
    showGlutenFreeOnly = !showGlutenFreeOnly;
  }

  @action
  void toggleDairyFreeFilter() {
    showDairyFreeOnly = !showDairyFreeOnly;
  }

  @action
  void setSortBy(String sortOption) {
    sortBy = sortOption;
  }

  @action
  void clearAllFilters() {
    searchQuery = '';
    selectedCuisine = '';
    selectedDifficulty = '';
    showVegetarianOnly = false;
    showVeganOnly = false;
    showGlutenFreeOnly = false;
    showDairyFreeOnly = false;
  }

  @action
  Future<void> toggleFavorite(String recipeId) async {
    final recipe = recipes.firstWhere((r) => r.id == recipeId);
    
    if (favoriteIds.contains(recipeId)) {
      favoriteIds.remove(recipeId);
      await _favoritesBox.delete(recipeId);
    } else {
      favoriteIds.add(recipeId);
      await _favoritesBox.put(recipeId, recipeId);
      
      // Show notification
      await _notificationService.showRecipeFavoriteNotification(recipe.title);
    }
  }

  @action
  bool isFavorite(String recipeId) {
    return favoriteIds.contains(recipeId);
  }

  @action
  RecipeModel? getRecipeById(String id) {
    try {
      return recipes.firstWhere((recipe) => recipe.id == id);
    } catch (e) {
      return null;
    }
  }

  @action
  List<RecipeModel> getRecipesByIds(List<String> ids) {
    return recipes.where((recipe) => ids.contains(recipe.id)).toList();
  }

  @action
  List<RecipeModel> getSimilarRecipes(RecipeModel recipe, {int limit = 5}) {
    return recipes
        .where((r) => 
            r.id != recipe.id && 
            (r.cuisine == recipe.cuisine || 
             r.tags.any((tag) => recipe.tags.contains(tag))))
        .take(limit)
        .toList();
  }

  @action
  List<RecipeModel> getRecommendedRecipes({int limit = 10}) {
    // Get highly rated recipes that user hasn't favorited
    return recipes
        .where((recipe) => 
            recipe.rating >= 4.0 && 
            !favoriteIds.contains(recipe.id))
        .toList()
      ..sort((a, b) => b.rating.compareTo(a.rating))
      ..take(limit);
  }

  @action
  List<RecipeModel> getQuickRecipes({int maxMinutes = 30}) {
    return recipes
        .where((recipe) => recipe.totalTimeMinutes <= maxMinutes)
        .toList()
      ..sort((a, b) => a.totalTimeMinutes.compareTo(b.totalTimeMinutes));
  }

  @action
  List<RecipeModel> getHealthyRecipes() {
    return recipes
        .where((recipe) => 
            recipe.isVegetarian || 
            recipe.isVegan || 
            recipe.isGlutenFree ||
            (recipe.nutrition?.calories ?? 1000) < 400)
        .toList();
  }

  @action
  Future<void> refreshRecipes() async {
    await fetchRecipes();
  }

  // Reaction to automatically show cooking reminders
  late ReactionDisposer _cookingReminderDisposer;

  void setupReactions() {
    _cookingReminderDisposer = reaction(
      (_) => favoriteIds.length,
      (int favoriteCount) {
        if (favoriteCount > 0 && favoriteCount % 5 == 0) {
          _notificationService.showCookingReminderNotification();
        }
      },
    );
  }

  void dispose() {
    _cookingReminderDisposer();
  }
}
