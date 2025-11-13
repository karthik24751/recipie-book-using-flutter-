import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:share_plus/share_plus.dart';
import 'package:lottie/lottie.dart';
import '../models/recipe_model.dart';
import '../stores/recipe_store.dart';
import '../theme/app_theme.dart';
import '../widgets/favorite_button.dart';
import '../widgets/rating_widget.dart';
import '../widgets/cuisine_tag.dart';
import '../widgets/ingredient_list.dart';
import '../widgets/step_by_step_view.dart';

class RecipeDetailScreen extends StatefulWidget {
  final RecipeModel recipe;
  final RecipeStore recipeStore;

  const RecipeDetailScreen({
    super.key,
    required this.recipe,
    required this.recipeStore,
  });

  @override
  State<RecipeDetailScreen> createState() => _RecipeDetailScreenState();
}

class _RecipeDetailScreenState extends State<RecipeDetailScreen>
    with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late AnimationController _slideController;
  late AnimationController _heroController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _heroAnimation;
  
  final ScrollController _scrollController = ScrollController();
  bool _showAppBarTitle = false;
  int _currentServings = 0;
  bool _showNutrition = false;
  bool _isCookingMode = false;

  @override
  void initState() {
    super.initState();
    _currentServings = widget.recipe.servings;
    
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    
    _heroController = AnimationController(
      duration: const Duration(milliseconds: 1000),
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

    _heroAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _heroController,
      curve: Curves.elasticOut,
    ));

    _scrollController.addListener(_onScroll);
    _startAnimations();
  }

  void _startAnimations() async {
    await Future.delayed(const Duration(milliseconds: 300));
    _fadeController.forward();
    _slideController.forward();
    _heroController.forward();
  }

  void _onScroll() {
    final showTitle = _scrollController.offset > 200;
    if (showTitle != _showAppBarTitle) {
      setState(() {
        _showAppBarTitle = showTitle;
      });
    }
  }

  @override
  void dispose() {
    try {
      _fadeController.dispose();
      _slideController.dispose();
      _heroController.dispose();
      _scrollController.dispose();
    } catch (e) {
      // Handle disposal errors gracefully
      print('Error disposing controllers: $e');
    }
    super.dispose();
  }

  void _shareRecipe() {
    final text = '''
🍽️ ${widget.recipe.title}

📝 Description:
${widget.recipe.description}

⏱️ Prep Time: ${widget.recipe.formattedPrepTime}
👨‍🍳 Cook Time: ${widget.recipe.formattedCookTime}
🍽️ Servings: ${widget.recipe.servings}
⭐ Rating: ${widget.recipe.rating}/5

📋 Ingredients:
${widget.recipe.ingredients.map((ingredient) => '• $ingredient').join('\n')}

👩‍🍳 Instructions:
${widget.recipe.instructions.asMap().entries.map((entry) => '${entry.key + 1}. ${entry.value}').join('\n')}

Shared from FlavorVerse 🌟
''';

    Share.share(text, subject: 'Check out this recipe: ${widget.recipe.title}');
  }

  Widget _buildHeroImage() {
    return SliverAppBar(
      expandedHeight: 300,
      pinned: true,
      backgroundColor: Colors.transparent,
      elevation: 0,
      leading: Container(
        margin: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.black.withOpacity(0.3),
        ),
        child: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      actions: [
        Container(
          margin: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.black.withOpacity(0.3),
          ),
          child: IconButton(
            icon: const Icon(Icons.share, color: Colors.white),
            onPressed: _shareRecipe,
          ),
        ),
        Container(
          margin: const EdgeInsets.all(8),
          child: Observer(
            builder: (_) => FavoriteButton(
              recipeId: widget.recipe.id,
              recipeStore: widget.recipeStore,
              size: 24,
            ),
          ),
        ),
      ],
      title: AnimatedOpacity(
        opacity: _showAppBarTitle ? 1.0 : 0.0,
        duration: const Duration(milliseconds: 300),
        child: Text(
          widget.recipe.title,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          fit: StackFit.expand,
          children: [
            Hero(
              tag: 'recipe_image_${widget.recipe.id}',
              child: CachedNetworkImage(
                imageUrl: widget.recipe.imageUrl,
                fit: BoxFit.cover,
                placeholder: (context, url) => Container(
                  color: Colors.grey[300],
                  child: const Center(child: CircularProgressIndicator()),
                ),
                errorWidget: (context, url, error) => Container(
                  color: Colors.grey[300],
                  child: const Icon(Icons.restaurant, size: 50),
                ),
              ),
            ),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.black.withOpacity(0.7),
                  ],
                ),
              ),
            ),
            Positioned(
              bottom: 20,
              left: 20,
              right: 20,
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CuisineTag(
                          cuisine: widget.recipe.cuisine,
                          backgroundColor: Colors.white.withOpacity(0.2),
                          textColor: Colors.white,
                        ),
                        const SizedBox(width: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: _getDifficultyColor(widget.recipe.difficulty),
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: Text(
                            widget.recipe.difficulty,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      widget.recipe.title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    RatingWidget(
                      rating: widget.recipe.rating,
                      reviewCount: widget.recipe.reviewCount,
                      activeColor: Colors.amber,
                      inactiveColor: Colors.white.withOpacity(0.5),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickInfo() {
    return SlideTransition(
      position: _slideAnimation,
      child: Container(
        margin: const EdgeInsets.all(24),
        padding: const EdgeInsets.all(20),
        decoration: AppTheme.glassmorphismDecoration(context),
        child: Row(
          children: [
            Expanded(
              child: _buildInfoItem(
                Icons.access_time,
                'Prep Time',
                widget.recipe.formattedPrepTime,
                AppTheme.primaryColor,
              ),
            ),
            Container(width: 1, height: 40, color: Colors.grey.withOpacity(0.3)),
            Expanded(
              child: _buildInfoItem(
                Icons.timer,
                'Cook Time',
                widget.recipe.formattedCookTime,
                AppTheme.secondaryColor,
              ),
            ),
            Container(width: 1, height: 40, color: Colors.grey.withOpacity(0.3)),
            Expanded(
              child: _buildInfoItem(
                Icons.people,
                'Servings',
                '${widget.recipe.servings}',
                Colors.green,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoItem(IconData icon, String label, String value, Color color) {
    return Column(
      children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(height: 8),
        Text(
          value,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Colors.grey[600],
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildDescription() {
    return SlideTransition(
      position: _slideAnimation,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 24),
        padding: const EdgeInsets.all(20),
        decoration: AppTheme.glassmorphismDecoration(context),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.description,
                  color: AppTheme.primaryColor,
                  size: 24,
                ),
                const SizedBox(width: 12),
                Text(
                  'About this recipe',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              widget.recipe.description,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                height: 1.6,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Icon(
                  Icons.person,
                  color: Colors.grey[600],
                  size: 16,
                ),
                const SizedBox(width: 8),
                Text(
                  'Recipe by ${widget.recipe.author}',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontStyle: FontStyle.italic,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNutritionInfo() {
    if (widget.recipe.nutrition == null) return const SizedBox.shrink();
    
    final nutrition = widget.recipe.nutrition!;
    
    return SlideTransition(
      position: _slideAnimation,
      child: Container(
        margin: const EdgeInsets.all(24),
        decoration: AppTheme.glassmorphismDecoration(context),
        child: ExpansionTile(
          leading: Icon(
            Icons.local_dining,
            color: AppTheme.primaryColor,
          ),
          title: Text(
            'Nutrition Information',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          subtitle: Text(
            '${nutrition.calories} calories per serving',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Colors.grey[600],
            ),
          ),
          children: [
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  _buildNutritionRow('Calories', '${nutrition.calories}', 'kcal'),
                  _buildNutritionRow('Protein', '${nutrition.protein.toStringAsFixed(1)}', 'g'),
                  _buildNutritionRow('Carbs', '${nutrition.carbs.toStringAsFixed(1)}', 'g'),
                  _buildNutritionRow('Fat', '${nutrition.fat.toStringAsFixed(1)}', 'g'),
                  _buildNutritionRow('Fiber', '${nutrition.fiber.toStringAsFixed(1)}', 'g'),
                  _buildNutritionRow('Sugar', '${nutrition.sugar.toStringAsFixed(1)}', 'g'),
                  _buildNutritionRow('Sodium', '${nutrition.sodium.toStringAsFixed(0)}', 'mg'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNutritionRow(String label, String value, String unit) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          Text(
            '$value $unit',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIngredients() {
    return SlideTransition(
      position: _slideAnimation,
      child: IngredientList(
        ingredients: widget.recipe.ingredients,
        originalServings: widget.recipe.servings,
        currentServings: _currentServings,
        onServingsChanged: (servings) {
          setState(() {
            _currentServings = servings;
          });
        },
      ),
    );
  }

  Widget _buildInstructions() {
    return SlideTransition(
      position: _slideAnimation,
      child: StepByStepView(
        instructions: widget.recipe.instructions,
        recipeName: widget.recipe.title,
        recipeId: widget.recipe.id,
        isCookingMode: _isCookingMode,
        onCookingModeChanged: (isActive) {
          setState(() {
            _isCookingMode = isActive;
          });
        },
      ),
    );
  }

  Widget _buildDietaryTags() {
    final dietaryTags = widget.recipe.dietaryTags;
    if (dietaryTags.isEmpty) return const SizedBox.shrink();
    
    return SlideTransition(
      position: _slideAnimation,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Dietary Information',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: dietaryTags.map((tag) {
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(
                      color: Colors.green.withOpacity(0.3),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.check_circle,
                        size: 16,
                        color: Colors.green,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        tag,
                        style: const TextStyle(
                          color: Colors.green,
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Color _getDifficultyColor(String difficulty) {
    switch (difficulty.toLowerCase()) {
      case 'easy':
        return Colors.green;
      case 'medium':
        return Colors.orange;
      case 'hard':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    try {
      final isDark = Theme.of(context).brightness == Brightness.dark;
      
      return Scaffold(
        body: Container(
          decoration: isDark 
              ? AppTheme.darkGradientBackground 
              : AppTheme.gradientBackground,
          child: CustomScrollView(
            controller: _scrollController,
            slivers: [
              _buildHeroImage(),
              SliverToBoxAdapter(child: _buildQuickInfo()),
              SliverToBoxAdapter(child: _buildDescription()),
              const SliverToBoxAdapter(child: SizedBox(height: 24)),
              SliverToBoxAdapter(child: _buildDietaryTags()),
              const SliverToBoxAdapter(child: SizedBox(height: 24)),
              SliverToBoxAdapter(child: _buildNutritionInfo()),
              SliverToBoxAdapter(child: _buildIngredients()),
              const SliverToBoxAdapter(child: SizedBox(height: 24)),
              SliverToBoxAdapter(child: _buildInstructions()),
              const SliverToBoxAdapter(child: SizedBox(height: 100)),
            ],
          ),
        ),
      );
    } catch (e) {
      // Return error-safe fallback UI
      return Scaffold(
        appBar: AppBar(
          title: Text(widget.recipe.title),
          backgroundColor: AppTheme.primaryColor,
          foregroundColor: Colors.white,
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.error_outline,
                size: 64,
                color: Colors.grey[400],
              ),
              const SizedBox(height: 16),
              Text(
                'Something went wrong',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: Colors.grey[600],
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Please try refreshing the page',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.grey[500],
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pop();
                },
                child: const Text('Go Back'),
              ),
            ],
          ),
        ),
      );
    }
  }
}
