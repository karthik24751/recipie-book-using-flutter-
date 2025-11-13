// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recipe_store.dart';

// **************************************************************************
// StoreGenerator
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, unnecessary_brace_in_string_interps, unnecessary_lambdas, prefer_expression_function_bodies, lines_longer_than_80_chars, avoid_as, avoid_annotating_with_dynamic, no_leading_underscores_for_local_identifiers

mixin _$RecipeStore on _RecipeStore, Store {
  Computed<List<RecipeModel>>? _$filteredRecipesComputed;

  @override
  List<RecipeModel> get filteredRecipes => (_$filteredRecipesComputed ??=
          Computed<List<RecipeModel>>(() => super.filteredRecipes,
              name: '_RecipeStore.filteredRecipes'))
      .value;
  Computed<List<RecipeModel>>? _$favoriteRecipesComputed;

  @override
  List<RecipeModel> get favoriteRecipes => (_$favoriteRecipesComputed ??=
          Computed<List<RecipeModel>>(() => super.favoriteRecipes,
              name: '_RecipeStore.favoriteRecipes'))
      .value;
  Computed<List<RecipeModel>>? _$allRecipesComputed;

  @override
  List<RecipeModel> get allRecipes => (_$allRecipesComputed ??=
          Computed<List<RecipeModel>>(() => super.allRecipes,
              name: '_RecipeStore.allRecipes'))
      .value;
  Computed<List<String>>? _$availableCuisinesComputed;

  @override
  List<String> get availableCuisines => (_$availableCuisinesComputed ??=
          Computed<List<String>>(() => super.availableCuisines,
              name: '_RecipeStore.availableCuisines'))
      .value;
  Computed<List<String>>? _$availableDifficultiesComputed;

  @override
  List<String> get availableDifficulties => (_$availableDifficultiesComputed ??=
          Computed<List<String>>(() => super.availableDifficulties,
              name: '_RecipeStore.availableDifficulties'))
      .value;
  Computed<Map<String, int>>? _$cuisineStatsComputed;

  @override
  Map<String, int> get cuisineStats => (_$cuisineStatsComputed ??=
          Computed<Map<String, int>>(() => super.cuisineStats,
              name: '_RecipeStore.cuisineStats'))
      .value;
  Computed<int>? _$totalRecipesComputed;

  @override
  int get totalRecipes =>
      (_$totalRecipesComputed ??= Computed<int>(() => super.totalRecipes,
              name: '_RecipeStore.totalRecipes'))
          .value;
  Computed<int>? _$totalFavoritesComputed;

  @override
  int get totalFavorites =>
      (_$totalFavoritesComputed ??= Computed<int>(() => super.totalFavorites,
              name: '_RecipeStore.totalFavorites'))
          .value;
  Computed<double>? _$averageRatingComputed;

  @override
  double get averageRating =>
      (_$averageRatingComputed ??= Computed<double>(() => super.averageRating,
              name: '_RecipeStore.averageRating'))
          .value;

  late final _$recipesAtom =
      Atom(name: '_RecipeStore.recipes', context: context);

  @override
  ObservableList<RecipeModel> get recipes {
    _$recipesAtom.reportRead();
    return super.recipes;
  }

  @override
  set recipes(ObservableList<RecipeModel> value) {
    _$recipesAtom.reportWrite(value, super.recipes, () {
      super.recipes = value;
    });
  }

  late final _$favoriteIdsAtom =
      Atom(name: '_RecipeStore.favoriteIds', context: context);

  @override
  ObservableList<String> get favoriteIds {
    _$favoriteIdsAtom.reportRead();
    return super.favoriteIds;
  }

  @override
  set favoriteIds(ObservableList<String> value) {
    _$favoriteIdsAtom.reportWrite(value, super.favoriteIds, () {
      super.favoriteIds = value;
    });
  }

  late final _$isLoadingAtom =
      Atom(name: '_RecipeStore.isLoading', context: context);

  @override
  bool get isLoading {
    _$isLoadingAtom.reportRead();
    return super.isLoading;
  }

  @override
  set isLoading(bool value) {
    _$isLoadingAtom.reportWrite(value, super.isLoading, () {
      super.isLoading = value;
    });
  }

  late final _$searchQueryAtom =
      Atom(name: '_RecipeStore.searchQuery', context: context);

  @override
  String get searchQuery {
    _$searchQueryAtom.reportRead();
    return super.searchQuery;
  }

  @override
  set searchQuery(String value) {
    _$searchQueryAtom.reportWrite(value, super.searchQuery, () {
      super.searchQuery = value;
    });
  }

  late final _$selectedCuisineAtom =
      Atom(name: '_RecipeStore.selectedCuisine', context: context);

  @override
  String get selectedCuisine {
    _$selectedCuisineAtom.reportRead();
    return super.selectedCuisine;
  }

  @override
  set selectedCuisine(String value) {
    _$selectedCuisineAtom.reportWrite(value, super.selectedCuisine, () {
      super.selectedCuisine = value;
    });
  }

  late final _$selectedDifficultyAtom =
      Atom(name: '_RecipeStore.selectedDifficulty', context: context);

  @override
  String get selectedDifficulty {
    _$selectedDifficultyAtom.reportRead();
    return super.selectedDifficulty;
  }

  @override
  set selectedDifficulty(String value) {
    _$selectedDifficultyAtom.reportWrite(value, super.selectedDifficulty, () {
      super.selectedDifficulty = value;
    });
  }

  late final _$showVegetarianOnlyAtom =
      Atom(name: '_RecipeStore.showVegetarianOnly', context: context);

  @override
  bool get showVegetarianOnly {
    _$showVegetarianOnlyAtom.reportRead();
    return super.showVegetarianOnly;
  }

  @override
  set showVegetarianOnly(bool value) {
    _$showVegetarianOnlyAtom.reportWrite(value, super.showVegetarianOnly, () {
      super.showVegetarianOnly = value;
    });
  }

  late final _$showVeganOnlyAtom =
      Atom(name: '_RecipeStore.showVeganOnly', context: context);

  @override
  bool get showVeganOnly {
    _$showVeganOnlyAtom.reportRead();
    return super.showVeganOnly;
  }

  @override
  set showVeganOnly(bool value) {
    _$showVeganOnlyAtom.reportWrite(value, super.showVeganOnly, () {
      super.showVeganOnly = value;
    });
  }

  late final _$showGlutenFreeOnlyAtom =
      Atom(name: '_RecipeStore.showGlutenFreeOnly', context: context);

  @override
  bool get showGlutenFreeOnly {
    _$showGlutenFreeOnlyAtom.reportRead();
    return super.showGlutenFreeOnly;
  }

  @override
  set showGlutenFreeOnly(bool value) {
    _$showGlutenFreeOnlyAtom.reportWrite(value, super.showGlutenFreeOnly, () {
      super.showGlutenFreeOnly = value;
    });
  }

  late final _$showDairyFreeOnlyAtom =
      Atom(name: '_RecipeStore.showDairyFreeOnly', context: context);

  @override
  bool get showDairyFreeOnly {
    _$showDairyFreeOnlyAtom.reportRead();
    return super.showDairyFreeOnly;
  }

  @override
  set showDairyFreeOnly(bool value) {
    _$showDairyFreeOnlyAtom.reportWrite(value, super.showDairyFreeOnly, () {
      super.showDairyFreeOnly = value;
    });
  }

  late final _$sortByAtom = Atom(name: '_RecipeStore.sortBy', context: context);

  @override
  String get sortBy {
    _$sortByAtom.reportRead();
    return super.sortBy;
  }

  @override
  set sortBy(String value) {
    _$sortByAtom.reportWrite(value, super.sortBy, () {
      super.sortBy = value;
    });
  }

  late final _$isInitializedAtom =
      Atom(name: '_RecipeStore.isInitialized', context: context);

  @override
  bool get isInitialized {
    _$isInitializedAtom.reportRead();
    return super.isInitialized;
  }

  @override
  set isInitialized(bool value) {
    _$isInitializedAtom.reportWrite(value, super.isInitialized, () {
      super.isInitialized = value;
    });
  }

  late final _$fetchRecipesAsyncAction =
      AsyncAction('_RecipeStore.fetchRecipes', context: context);

  @override
  Future<void> fetchRecipes() {
    return _$fetchRecipesAsyncAction.run(() => super.fetchRecipes());
  }

  late final _$searchRecipesAsyncAction =
      AsyncAction('_RecipeStore.searchRecipes', context: context);

  @override
  Future<void> searchRecipes(String query) {
    return _$searchRecipesAsyncAction.run(() => super.searchRecipes(query));
  }

  late final _$toggleFavoriteAsyncAction =
      AsyncAction('_RecipeStore.toggleFavorite', context: context);

  @override
  Future<void> toggleFavorite(String recipeId) {
    return _$toggleFavoriteAsyncAction
        .run(() => super.toggleFavorite(recipeId));
  }

  late final _$refreshRecipesAsyncAction =
      AsyncAction('_RecipeStore.refreshRecipes', context: context);

  @override
  Future<void> refreshRecipes() {
    return _$refreshRecipesAsyncAction.run(() => super.refreshRecipes());
  }

  late final _$_RecipeStoreActionController =
      ActionController(name: '_RecipeStore', context: context);

  @override
  void clearSearch() {
    final _$actionInfo = _$_RecipeStoreActionController.startAction(
        name: '_RecipeStore.clearSearch');
    try {
      return super.clearSearch();
    } finally {
      _$_RecipeStoreActionController.endAction(_$actionInfo);
    }
  }

  @override
  void setCuisineFilter(String cuisine) {
    final _$actionInfo = _$_RecipeStoreActionController.startAction(
        name: '_RecipeStore.setCuisineFilter');
    try {
      return super.setCuisineFilter(cuisine);
    } finally {
      _$_RecipeStoreActionController.endAction(_$actionInfo);
    }
  }

  @override
  void setDifficultyFilter(String difficulty) {
    final _$actionInfo = _$_RecipeStoreActionController.startAction(
        name: '_RecipeStore.setDifficultyFilter');
    try {
      return super.setDifficultyFilter(difficulty);
    } finally {
      _$_RecipeStoreActionController.endAction(_$actionInfo);
    }
  }

  @override
  void toggleVegetarianFilter() {
    final _$actionInfo = _$_RecipeStoreActionController.startAction(
        name: '_RecipeStore.toggleVegetarianFilter');
    try {
      return super.toggleVegetarianFilter();
    } finally {
      _$_RecipeStoreActionController.endAction(_$actionInfo);
    }
  }

  @override
  void toggleVeganFilter() {
    final _$actionInfo = _$_RecipeStoreActionController.startAction(
        name: '_RecipeStore.toggleVeganFilter');
    try {
      return super.toggleVeganFilter();
    } finally {
      _$_RecipeStoreActionController.endAction(_$actionInfo);
    }
  }

  @override
  void toggleGlutenFreeFilter() {
    final _$actionInfo = _$_RecipeStoreActionController.startAction(
        name: '_RecipeStore.toggleGlutenFreeFilter');
    try {
      return super.toggleGlutenFreeFilter();
    } finally {
      _$_RecipeStoreActionController.endAction(_$actionInfo);
    }
  }

  @override
  void toggleDairyFreeFilter() {
    final _$actionInfo = _$_RecipeStoreActionController.startAction(
        name: '_RecipeStore.toggleDairyFreeFilter');
    try {
      return super.toggleDairyFreeFilter();
    } finally {
      _$_RecipeStoreActionController.endAction(_$actionInfo);
    }
  }

  @override
  void setSortBy(String sortOption) {
    final _$actionInfo = _$_RecipeStoreActionController.startAction(
        name: '_RecipeStore.setSortBy');
    try {
      return super.setSortBy(sortOption);
    } finally {
      _$_RecipeStoreActionController.endAction(_$actionInfo);
    }
  }

  @override
  void clearAllFilters() {
    final _$actionInfo = _$_RecipeStoreActionController.startAction(
        name: '_RecipeStore.clearAllFilters');
    try {
      return super.clearAllFilters();
    } finally {
      _$_RecipeStoreActionController.endAction(_$actionInfo);
    }
  }

  @override
  bool isFavorite(String recipeId) {
    final _$actionInfo = _$_RecipeStoreActionController.startAction(
        name: '_RecipeStore.isFavorite');
    try {
      return super.isFavorite(recipeId);
    } finally {
      _$_RecipeStoreActionController.endAction(_$actionInfo);
    }
  }

  @override
  RecipeModel? getRecipeById(String id) {
    final _$actionInfo = _$_RecipeStoreActionController.startAction(
        name: '_RecipeStore.getRecipeById');
    try {
      return super.getRecipeById(id);
    } finally {
      _$_RecipeStoreActionController.endAction(_$actionInfo);
    }
  }

  @override
  List<RecipeModel> getRecipesByIds(List<String> ids) {
    final _$actionInfo = _$_RecipeStoreActionController.startAction(
        name: '_RecipeStore.getRecipesByIds');
    try {
      return super.getRecipesByIds(ids);
    } finally {
      _$_RecipeStoreActionController.endAction(_$actionInfo);
    }
  }

  @override
  List<RecipeModel> getSimilarRecipes(RecipeModel recipe, {int limit = 5}) {
    final _$actionInfo = _$_RecipeStoreActionController.startAction(
        name: '_RecipeStore.getSimilarRecipes');
    try {
      return super.getSimilarRecipes(recipe, limit: limit);
    } finally {
      _$_RecipeStoreActionController.endAction(_$actionInfo);
    }
  }

  @override
  List<RecipeModel> getRecommendedRecipes({int limit = 10}) {
    final _$actionInfo = _$_RecipeStoreActionController.startAction(
        name: '_RecipeStore.getRecommendedRecipes');
    try {
      return super.getRecommendedRecipes(limit: limit);
    } finally {
      _$_RecipeStoreActionController.endAction(_$actionInfo);
    }
  }

  @override
  List<RecipeModel> getQuickRecipes({int maxMinutes = 30}) {
    final _$actionInfo = _$_RecipeStoreActionController.startAction(
        name: '_RecipeStore.getQuickRecipes');
    try {
      return super.getQuickRecipes(maxMinutes: maxMinutes);
    } finally {
      _$_RecipeStoreActionController.endAction(_$actionInfo);
    }
  }

  @override
  List<RecipeModel> getHealthyRecipes() {
    final _$actionInfo = _$_RecipeStoreActionController.startAction(
        name: '_RecipeStore.getHealthyRecipes');
    try {
      return super.getHealthyRecipes();
    } finally {
      _$_RecipeStoreActionController.endAction(_$actionInfo);
    }
  }

  @override
  String toString() {
    return '''
recipes: ${recipes},
favoriteIds: ${favoriteIds},
isLoading: ${isLoading},
searchQuery: ${searchQuery},
selectedCuisine: ${selectedCuisine},
selectedDifficulty: ${selectedDifficulty},
showVegetarianOnly: ${showVegetarianOnly},
showVeganOnly: ${showVeganOnly},
showGlutenFreeOnly: ${showGlutenFreeOnly},
showDairyFreeOnly: ${showDairyFreeOnly},
sortBy: ${sortBy},
isInitialized: ${isInitialized},
filteredRecipes: ${filteredRecipes},
favoriteRecipes: ${favoriteRecipes},
allRecipes: ${allRecipes},
availableCuisines: ${availableCuisines},
availableDifficulties: ${availableDifficulties},
cuisineStats: ${cuisineStats},
totalRecipes: ${totalRecipes},
totalFavorites: ${totalFavorites},
averageRating: ${averageRating}
    ''';
  }
}
