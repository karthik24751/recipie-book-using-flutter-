import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import '../stores/recipe_store.dart';
import '../theme/app_theme.dart';
import '../widgets/recipe_card.dart';
import '../widgets/search_bar.dart';
import '../widgets/cuisine_tag.dart';
import 'recipe_detail_screen.dart';
import 'filter_screen.dart';

class SearchScreen extends StatefulWidget {
  final RecipeStore recipeStore;
  final String? initialQuery;
  final String? selectedCuisine;
  final bool showFilters;

  const SearchScreen({
    super.key,
    required this.recipeStore,
    this.initialQuery,
    this.selectedCuisine,
    this.showFilters = false,
  });

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen>
    with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late AnimationController _slideController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  
  bool _showSuggestions = false;
  List<String> _searchHistory = [];
  String _selectedSortOption = 'rating';

  @override
  void initState() {
    super.initState();
    
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeInOut,
    ));

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: Curves.easeOutCubic,
    ));

    _initializeSearch();
    _startAnimations();
  }

  void _initializeSearch() {
    if (widget.initialQuery != null) {
      _searchController.text = widget.initialQuery!;
      widget.recipeStore.searchRecipes(widget.initialQuery!);
    }
    
    if (widget.selectedCuisine != null) {
      widget.recipeStore.setCuisineFilter(widget.selectedCuisine!);
    }
    
    if (widget.showFilters) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _showFilterBottomSheet();
      });
    }
  }

  void _startAnimations() async {
    await Future.delayed(const Duration(milliseconds: 300));
    _fadeController.forward();
    _slideController.forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _slideController.dispose();
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    widget.recipeStore.searchRecipes(query);
    if (query.isNotEmpty && !_searchHistory.contains(query)) {
      setState(() {
        _searchHistory.insert(0, query);
        if (_searchHistory.length > 10) {
          _searchHistory.removeLast();
        }
      });
    }
  }

  void _onSearchSubmitted(String query) {
    _onSearchChanged(query);
    FocusScope.of(context).unfocus();
  }

  void _clearSearch() {
    _searchController.clear();
    widget.recipeStore.clearSearch();
  }

  void _showFilterBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => FilterScreen(recipeStore: widget.recipeStore),
    );
  }

  void _onRecipeTap(String recipeId) {
    final recipe = widget.recipeStore.getRecipeById(recipeId);
    if (recipe != null) {
      Navigator.of(context).push(
        PageRouteBuilder(
          pageBuilder: (context, animation, secondaryAnimation) =>
              RecipeDetailScreen(
                recipe: recipe,
                recipeStore: widget.recipeStore,
              ),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(1.0, 0.0),
                end: Offset.zero,
              ).animate(animation),
              child: child,
            );
          },
        ),
      );
    }
  }

  Widget _buildSearchHeader() {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back_ios),
                  onPressed: () => Navigator.of(context).pop(),
                ),
                Expanded(
                  child: Text(
                    'Search Recipes',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppTheme.primaryColor,
                    ),
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 16),
            
            CustomSearchBar(
              controller: _searchController,
              hintText: 'Search recipes, ingredients, cuisine...',
              onChanged: _onSearchChanged,
              onSubmitted: _onSearchSubmitted,
              onClear: _clearSearch,
              onFilterTap: _showFilterBottomSheet,
              autofocus: widget.initialQuery == null,
              isLoading: widget.recipeStore.isLoading,
              suggestions: _searchHistory,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActiveFilters() {
    return Observer(
      builder: (_) {
        final hasFilters = widget.recipeStore.selectedCuisine.isNotEmpty ||
            widget.recipeStore.selectedDifficulty.isNotEmpty ||
            widget.recipeStore.showVegetarianOnly ||
            widget.recipeStore.showVeganOnly ||
            widget.recipeStore.showGlutenFreeOnly ||
            widget.recipeStore.showDairyFreeOnly;
        
        if (!hasFilters) return const SizedBox.shrink();
        
        return SlideTransition(
          position: _slideAnimation,
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'Active Filters',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Spacer(),
                    TextButton(
                      onPressed: () {
                        widget.recipeStore.clearAllFilters();
                      },
                      child: const Text('Clear All'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    if (widget.recipeStore.selectedCuisine.isNotEmpty)
                      _buildFilterChip(
                        widget.recipeStore.selectedCuisine,
                        () => widget.recipeStore.setCuisineFilter(''),
                      ),
                    if (widget.recipeStore.selectedDifficulty.isNotEmpty)
                      _buildFilterChip(
                        widget.recipeStore.selectedDifficulty,
                        () => widget.recipeStore.setDifficultyFilter(''),
                      ),
                    if (widget.recipeStore.showVegetarianOnly)
                      _buildFilterChip(
                        'Vegetarian',
                        () => widget.recipeStore.toggleVegetarianFilter(),
                      ),
                    if (widget.recipeStore.showVeganOnly)
                      _buildFilterChip(
                        'Vegan',
                        () => widget.recipeStore.toggleVeganFilter(),
                      ),
                    if (widget.recipeStore.showGlutenFreeOnly)
                      _buildFilterChip(
                        'Gluten-Free',
                        () => widget.recipeStore.toggleGlutenFreeFilter(),
                      ),
                    if (widget.recipeStore.showDairyFreeOnly)
                      _buildFilterChip(
                        'Dairy-Free',
                        () => widget.recipeStore.toggleDairyFreeFilter(),
                      ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildFilterChip(String label, VoidCallback onRemove) {
    return Chip(
      label: Text(label),
      deleteIcon: const Icon(Icons.close, size: 18),
      onDeleted: onRemove,
      backgroundColor: AppTheme.primaryColor.withOpacity(0.1),
      deleteIconColor: AppTheme.primaryColor,
      labelStyle: TextStyle(
        color: AppTheme.primaryColor,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  Widget _buildSortOptions() {
    return Observer(
      builder: (_) => SlideTransition(
        position: _slideAnimation,
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 24),
          child: Row(
            children: [
              Text(
                'Sort by:',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildSortChip('Rating', 'rating'),
                      _buildSortChip('Time', 'time'),
                      _buildSortChip('Name', 'name'),
                      _buildSortChip('Newest', 'newest'),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSortChip(String label, String value) {
    final isSelected = widget.recipeStore.sortBy == value;
    
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (_) => widget.recipeStore.setSortBy(value),
        backgroundColor: Colors.transparent,
        selectedColor: AppTheme.primaryColor.withOpacity(0.2),
        checkmarkColor: AppTheme.primaryColor,
        labelStyle: TextStyle(
          color: isSelected ? AppTheme.primaryColor : null,
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
        ),
      ),
    );
  }

  Widget _buildSearchResults() {
    return Observer(
      builder: (_) {
        final filteredRecipes = widget.recipeStore.filteredRecipes;
        
        if (widget.recipeStore.isLoading) {
          return const SliverToBoxAdapter(
            child: Center(
              child: Padding(
                padding: EdgeInsets.all(40),
                child: CircularProgressIndicator(),
              ),
            ),
          );
        }
        
        if (filteredRecipes.isEmpty) {
          return SliverToBoxAdapter(
            child: SlideTransition(
              position: _slideAnimation,
              child: Container(
                padding: const EdgeInsets.all(40),
                child: Column(
                  children: [
                    Icon(
                      Icons.search_off,
                      size: 80,
                      color: Colors.grey[400],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'No recipes found',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: Colors.grey[600],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Try adjusting your search or filters',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.grey[500],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }
        
        return SliverToBoxAdapter(
          child: SlideTransition(
            position: _slideAnimation,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Text(
                    '${filteredRecipes.length} recipe${filteredRecipes.length == 1 ? '' : 's'} found',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: Colors.grey[600],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.75,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                  ),
                  itemCount: filteredRecipes.length,
                  itemBuilder: (context, index) {
                    final recipe = filteredRecipes[index];
                    return RecipeCard(
                      recipe: recipe,
                      recipeStore: widget.recipeStore,
                      onTap: () => _onRecipeTap(recipe.id),
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildQuickSearchSuggestions() {
    final suggestions = [
      'Pasta', 'Chicken', 'Vegetarian', 'Quick meals',
      'Desserts', 'Healthy', 'Italian', 'Mexican'
    ];
    
    return SlideTransition(
      position: _slideAnimation,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Quick Search',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: suggestions.map((suggestion) {
                return GestureDetector(
                  onTap: () {
                    _searchController.text = suggestion;
                    _onSearchSubmitted(suggestion);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.secondaryColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: AppTheme.secondaryColor.withOpacity(0.3),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.search,
                          size: 16,
                          color: AppTheme.secondaryColor,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          suggestion,
                          style: TextStyle(
                            color: AppTheme.secondaryColor,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Scaffold(
      body: Container(
        decoration: isDark 
            ? AppTheme.darkGradientBackground 
            : AppTheme.gradientBackground,
        child: SafeArea(
          child: CustomScrollView(
            controller: _scrollController,
            slivers: [
              SliverToBoxAdapter(child: _buildSearchHeader()),
              const SliverToBoxAdapter(child: SizedBox(height: 16)),
              SliverToBoxAdapter(child: _buildActiveFilters()),
              const SliverToBoxAdapter(child: SizedBox(height: 16)),
              SliverToBoxAdapter(child: _buildSortOptions()),
              const SliverToBoxAdapter(child: SizedBox(height: 24)),
              Observer(
                builder: (_) {
                  if (widget.recipeStore.searchQuery.isEmpty && 
                      widget.recipeStore.filteredRecipes.isEmpty) {
                    return SliverToBoxAdapter(child: _buildQuickSearchSuggestions());
                  }
                  return _buildSearchResults();
                },
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 100)),
            ],
          ),
        ),
      ),
    );
  }
}
