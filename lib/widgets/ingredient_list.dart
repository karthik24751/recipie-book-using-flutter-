import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_theme.dart';

class IngredientList extends StatefulWidget {
  final List<String> ingredients;
  final int originalServings;
  final int currentServings;
  final ValueChanged<int>? onServingsChanged;
  final bool showServingAdjuster;

  const IngredientList({
    super.key,
    required this.ingredients,
    required this.originalServings,
    required this.currentServings,
    this.onServingsChanged,
    this.showServingAdjuster = true,
  });

  @override
  State<IngredientList> createState() => _IngredientListState();
}

class _IngredientListState extends State<IngredientList>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  final List<bool> _checkedItems = [];

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    
    _checkedItems.addAll(List.filled(widget.ingredients.length, false));
    _animationController.forward();
  }

  @override
  void dispose() {
    try {
      _animationController.dispose();
    } catch (e) {
      print('Error disposing animation controller: $e');
    }
    super.dispose();
  }

  void _toggleIngredient(int index) {
    setState(() {
      _checkedItems[index] = !_checkedItems[index];
    });
    HapticFeedback.lightImpact();
  }

  String _adjustIngredientQuantity(String ingredient) {
    if (widget.currentServings == widget.originalServings) {
      return ingredient;
    }

    final ratio = widget.currentServings / widget.originalServings;
    
    // Try to find and adjust numbers in the ingredient string
    final RegExp numberPattern = RegExp(r'(\d+(?:\.\d+)?(?:/\d+)?)');
    
    return ingredient.replaceAllMapped(numberPattern, (match) {
      final numberStr = match.group(1)!;
      
      try {
        double number;
        
        // Handle fractions
        if (numberStr.contains('/')) {
          final parts = numberStr.split('/');
          number = double.parse(parts[0]) / double.parse(parts[1]);
        } else {
          number = double.parse(numberStr);
        }
        
        final adjustedNumber = number * ratio;
        
        // Format the result nicely
        if (adjustedNumber == adjustedNumber.roundToDouble()) {
          return adjustedNumber.round().toString();
        } else if (adjustedNumber < 1) {
          // Convert to fraction if less than 1
          return _decimalToFraction(adjustedNumber);
        } else {
          return adjustedNumber.toStringAsFixed(1);
        }
      } catch (e) {
        return numberStr; // Return original if parsing fails
      }
    });
  }

  String _decimalToFraction(double decimal) {
    if (decimal >= 0.9 && decimal <= 1.1) return '1';
    if (decimal >= 0.4 && decimal <= 0.6) return '1/2';
    if (decimal >= 0.24 && decimal <= 0.35) return '1/3';
    if (decimal >= 0.65 && decimal <= 0.75) return '2/3';
    if (decimal >= 0.2 && decimal <= 0.3) return '1/4';
    if (decimal >= 0.7 && decimal <= 0.8) return '3/4';
    
    return decimal.toStringAsFixed(1);
  }

  Widget _buildServingAdjuster() {
    if (!widget.showServingAdjuster) return const SizedBox.shrink();
    
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.primaryColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: AppTheme.primaryColor.withOpacity(0.3),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(
                Icons.people,
                color: AppTheme.primaryColor,
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Servings:',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppTheme.primaryColor,
                    fontSize: 16,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildServingButton(
                Icons.remove,
                () {
                  if (widget.currentServings > 1) {
                    widget.onServingsChanged?.call(widget.currentServings - 1);
                  }
                },
                widget.currentServings <= 1,
              ),
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 20),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${widget.currentServings}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 18,
                  ),
                ),
              ),
              _buildServingButton(
                Icons.add,
                () {
                  if (widget.currentServings < 20) {
                    widget.onServingsChanged?.call(widget.currentServings + 1);
                  }
                },
                widget.currentServings >= 20,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildServingButton(IconData icon, VoidCallback onPressed, bool disabled) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: disabled 
            ? Colors.grey.withOpacity(0.3)
            : AppTheme.primaryColor.withOpacity(0.2),
        borderRadius: BorderRadius.circular(8),
      ),
      child: IconButton(
        icon: Icon(icon),
        onPressed: disabled ? null : onPressed,
        color: disabled ? Colors.grey : AppTheme.primaryColor,
        iconSize: 18,
        padding: EdgeInsets.zero,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    try {
      return Container(
        margin: const EdgeInsets.all(24),
        decoration: AppTheme.glassmorphismDecoration(context),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Icon(
                  Icons.shopping_cart,
                  color: AppTheme.primaryColor,
                  size: 24,
                ),
                const SizedBox(width: 12),
                Text(
                  'Ingredients',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                Text(
                  '${widget.ingredients.length} items',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
          
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: _buildServingAdjuster(),
          ),
          
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: widget.ingredients.length,
            separatorBuilder: (context, index) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final ingredient = _adjustIngredientQuantity(widget.ingredients[index]);
              final isChecked = _checkedItems[index];
              
              return SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(1, 0),
                  end: Offset.zero,
                ).animate(CurvedAnimation(
                  parent: _animationController,
                  curve: Interval(
                    index * 0.1,
                    (index * 0.1) + 0.3,
                    curve: Curves.easeOutCubic,
                  ),
                )),
                child: FadeTransition(
                  opacity: Tween<double>(
                    begin: 0,
                    end: 1,
                  ).animate(CurvedAnimation(
                    parent: _animationController,
                    curve: Interval(
                      index * 0.1,
                      (index * 0.1) + 0.3,
                      curve: Curves.easeInOut,
                    ),
                  )),
                  child: GestureDetector(
                    onTap: () => _toggleIngredient(index),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: isChecked
                            ? Colors.green.withOpacity(0.1)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isChecked
                              ? Colors.green.withOpacity(0.3)
                              : Colors.grey.withOpacity(0.2),
                        ),
                      ),
                      child: Row(
                        children: [
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            width: 24,
                            height: 24,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isChecked
                                  ? Colors.green
                                  : Colors.transparent,
                              border: Border.all(
                                color: isChecked
                                    ? Colors.green
                                    : Colors.grey,
                                width: 2,
                              ),
                            ),
                            child: isChecked
                                ? const Icon(
                                    Icons.check,
                                    color: Colors.white,
                                    size: 16,
                                  )
                                : null,
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: AnimatedDefaultTextStyle(
                              duration: const Duration(milliseconds: 300),
                              style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                                decoration: isChecked
                                    ? TextDecoration.lineThrough
                                    : TextDecoration.none,
                                color: isChecked
                                    ? Colors.grey[600]
                                    : null,
                              ),
                              child: Text(ingredient),
                            ),
                          ),
                          if (widget.currentServings != widget.originalServings)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: AppTheme.secondaryColor.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                'Adjusted',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  color: AppTheme.secondaryColor,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
          
            const SizedBox(height: 20),
          ],
        ),
      );
    } catch (e) {
      // Return error-safe fallback UI
      return Container(
        margin: const EdgeInsets.all(24),
        padding: const EdgeInsets.all(20),
        decoration: AppTheme.glassmorphismDecoration(context),
        child: Column(
          children: [
            Icon(
              Icons.error_outline,
              size: 48,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              'Error loading ingredients',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Please try refreshing',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.grey[500],
              ),
            ),
          ],
        ),
      );
    }
  }
}

class CompactIngredientList extends StatelessWidget {
  final List<String> ingredients;
  final int maxItems;

  const CompactIngredientList({
    super.key,
    required this.ingredients,
    this.maxItems = 5,
  });

  @override
  Widget build(BuildContext context) {
    final displayIngredients = ingredients.take(maxItems).toList();
    final hasMore = ingredients.length > maxItems;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ...displayIngredients.map((ingredient) => Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(
            children: [
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  ingredient,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
            ],
          ),
        )),
        if (hasMore)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              '+ ${ingredients.length - maxItems} more ingredients',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppTheme.primaryColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
      ],
    );
  }
}
