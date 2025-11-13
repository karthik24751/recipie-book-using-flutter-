import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class CuisineTag extends StatelessWidget {
  final String cuisine;
  final double? fontSize;
  final EdgeInsets? padding;
  final Color? backgroundColor;
  final Color? textColor;
  final VoidCallback? onTap;
  final bool isSelected;

  const CuisineTag({
    super.key,
    required this.cuisine,
    this.fontSize,
    this.padding,
    this.backgroundColor,
    this.textColor,
    this.onTap,
    this.isSelected = false,
  });

  @override
  Widget build(BuildContext context) {
    final cuisineColors = _getCuisineColors(cuisine);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: padding ?? const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          gradient: isSelected
              ? LinearGradient(
                  colors: [AppTheme.primaryColor, AppTheme.secondaryColor],
                )
              : LinearGradient(
                  colors: [
                    cuisineColors.withOpacity(isDark ? 0.3 : 0.1),
                    cuisineColors.withOpacity(isDark ? 0.2 : 0.05),
                  ],
                ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected 
                ? Colors.transparent 
                : cuisineColors.withOpacity(0.3),
            width: 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppTheme.primaryColor.withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              _getCuisineIcon(cuisine),
              size: (fontSize ?? 12) + 2,
              color: isSelected 
                  ? Colors.white 
                  : (textColor ?? cuisineColors),
            ),
            const SizedBox(width: 4),
            Text(
              cuisine,
              style: TextStyle(
                fontSize: fontSize ?? 12,
                fontWeight: FontWeight.w600,
                color: isSelected 
                    ? Colors.white 
                    : (textColor ?? cuisineColors),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getCuisineColors(String cuisine) {
    switch (cuisine.toLowerCase()) {
      case 'italian':
        return const Color(0xFF228B22); // Forest Green
      case 'mexican':
        return const Color(0xFFFF6B35); // Orange Red
      case 'chinese':
      case 'asian':
        return const Color(0xFFDC143C); // Crimson
      case 'indian':
        return const Color(0xFFFF8C00); // Dark Orange
      case 'japanese':
        return const Color(0xFF8B0000); // Dark Red
      case 'thai':
        return const Color(0xFF32CD32); // Lime Green
      case 'french':
        return const Color(0xFF4169E1); // Royal Blue
      case 'mediterranean':
        return const Color(0xFF20B2AA); // Light Sea Green
      case 'american':
        return const Color(0xFFB22222); // Fire Brick
      case 'korean':
        return const Color(0xFFFF1493); // Deep Pink
      case 'greek':
        return const Color(0xFF0080FF); // Azure
      case 'spanish':
        return const Color(0xFFFF4500); // Orange Red
      default:
        return AppTheme.primaryColor;
    }
  }

  IconData _getCuisineIcon(String cuisine) {
    switch (cuisine.toLowerCase()) {
      case 'italian':
        return Icons.local_pizza;
      case 'mexican':
        return Icons.lunch_dining;
      case 'chinese':
      case 'asian':
        return Icons.ramen_dining;
      case 'indian':
        return Icons.restaurant;
      case 'japanese':
        return Icons.set_meal;
      case 'thai':
        return Icons.rice_bowl;
      case 'french':
        return Icons.bakery_dining;
      case 'mediterranean':
        return Icons.emoji_food_beverage;
      case 'american':
        return Icons.fastfood;
      case 'korean':
        return Icons.soup_kitchen;
      case 'greek':
        return Icons.restaurant;
      case 'spanish':
        return Icons.tapas;
      default:
        return Icons.restaurant_menu;
    }
  }
}

class CuisineTagList extends StatelessWidget {
  final List<String> cuisines;
  final String? selectedCuisine;
  final ValueChanged<String>? onCuisineSelected;
  final ScrollPhysics? physics;
  final double spacing;

  const CuisineTagList({
    super.key,
    required this.cuisines,
    this.selectedCuisine,
    this.onCuisineSelected,
    this.physics,
    this.spacing = 8,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: physics ?? const BouncingScrollPhysics(),
        itemCount: cuisines.length,
        separatorBuilder: (context, index) => SizedBox(width: spacing),
        itemBuilder: (context, index) {
          final cuisine = cuisines[index];
          final isSelected = selectedCuisine == cuisine;
          
          return CuisineTag(
            cuisine: cuisine,
            isSelected: isSelected,
            onTap: () => onCuisineSelected?.call(cuisine),
          );
        },
      ),
    );
  }
}

class AnimatedCuisineTag extends StatefulWidget {
  final String cuisine;
  final bool isSelected;
  final VoidCallback? onTap;
  final Duration animationDuration;

  const AnimatedCuisineTag({
    super.key,
    required this.cuisine,
    this.isSelected = false,
    this.onTap,
    this.animationDuration = const Duration(milliseconds: 300),
  });

  @override
  State<AnimatedCuisineTag> createState() => _AnimatedCuisineTagState();
}

class _AnimatedCuisineTagState extends State<AnimatedCuisineTag>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _colorAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: widget.animationDuration,
      vsync: this,
    );

    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 1.1,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));

    _colorAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));

    if (widget.isSelected) {
      _animationController.forward();
    }
  }

  @override
  void didUpdateWidget(AnimatedCuisineTag oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isSelected != oldWidget.isSelected) {
      if (widget.isSelected) {
        _animationController.forward();
      } else {
        _animationController.reverse();
      }
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: CuisineTag(
            cuisine: widget.cuisine,
            isSelected: widget.isSelected,
            onTap: widget.onTap,
          ),
        );
      },
    );
  }
}
