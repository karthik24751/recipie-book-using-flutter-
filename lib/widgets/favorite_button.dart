import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import '../stores/recipe_store.dart';
import '../theme/app_theme.dart';

class FavoriteButton extends StatefulWidget {
  final String recipeId;
  final RecipeStore recipeStore;
  final double size;
  final Color? activeColor;
  final Color? inactiveColor;

  const FavoriteButton({
    super.key,
    required this.recipeId,
    required this.recipeStore,
    this.size = 24,
    this.activeColor,
    this.inactiveColor,
  });

  @override
  State<FavoriteButton> createState() => _FavoriteButtonState();
}

class _FavoriteButtonState extends State<FavoriteButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _rotationAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 1.3,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.elasticOut,
    ));

    _rotationAnimation = Tween<double>(
      begin: 0.0,
      end: 0.1,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _toggleFavorite() async {
    HapticFeedback.lightImpact();
    
    final wasFavorite = widget.recipeStore.isFavorite(widget.recipeId);
    
    // Start animation
    _animationController.forward().then((_) {
      _animationController.reverse();
    });

    // Toggle favorite status
    await widget.recipeStore.toggleFavorite(widget.recipeId);

    // Show confetti effect for adding to favorites
    if (!wasFavorite && widget.recipeStore.isFavorite(widget.recipeId)) {
      _showConfettiEffect();
    }
  }

  void _showConfettiEffect() {
    // Create a simple confetti effect using overlay
    final overlay = Overlay.of(context);
    late OverlayEntry overlayEntry;

    overlayEntry = OverlayEntry(
      builder: (context) => _ConfettiEffect(
        onComplete: () {
          overlayEntry.remove();
        },
      ),
    );

    overlay.insert(overlayEntry);
  }

  @override
  Widget build(BuildContext context) {
    return Observer(
      builder: (_) {
        final isFavorite = widget.recipeStore.isFavorite(widget.recipeId);
        
        return AnimatedBuilder(
          animation: _animationController,
          builder: (context, child) {
            return Transform.scale(
              scale: _scaleAnimation.value,
              child: Transform.rotate(
                angle: _rotationAnimation.value,
                child: GestureDetector(
                  onTap: _toggleFavorite,
                  child: Container(
                    width: widget.size + 16,
                    height: widget.size + 16,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withOpacity(0.9),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Icon(
                      isFavorite ? Icons.favorite : Icons.favorite_border,
                      size: widget.size,
                      color: isFavorite 
                          ? (widget.activeColor ?? Colors.red)
                          : (widget.inactiveColor ?? Colors.grey[600]),
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _ConfettiEffect extends StatefulWidget {
  final VoidCallback onComplete;

  const _ConfettiEffect({required this.onComplete});

  @override
  State<_ConfettiEffect> createState() => _ConfettiEffectState();
}

class _ConfettiEffectState extends State<_ConfettiEffect>
    with TickerProviderStateMixin {
  late AnimationController _controller;
  late List<_ConfettiParticle> _particles;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    _particles = List.generate(20, (index) => _ConfettiParticle());
    
    _controller.forward().then((_) {
      widget.onComplete();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Stack(
          children: _particles.map((particle) {
            final progress = _controller.value;
            final x = particle.startX + (particle.velocityX * progress * 200);
            final y = particle.startY + (particle.velocityY * progress * 200) + 
                     (0.5 * 500 * progress * progress); // Gravity effect
            
            return Positioned(
              left: x,
              top: y,
              child: Opacity(
                opacity: (1 - progress).clamp(0.0, 1.0),
                child: Transform.rotate(
                  angle: progress * particle.rotation,
                  child: Container(
                    width: particle.size,
                    height: particle.size,
                    decoration: BoxDecoration(
                      color: particle.color,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }
}

class _ConfettiParticle {
  final double startX;
  final double startY;
  final double velocityX;
  final double velocityY;
  final double size;
  final Color color;
  final double rotation;

  _ConfettiParticle()
      : startX = 200 + (50 - 100 * (0.5 - (DateTime.now().millisecond % 100) / 100)),
        startY = 400 + (50 - 100 * (0.5 - (DateTime.now().microsecond % 100) / 100)),
        velocityX = -2 + 4 * (DateTime.now().millisecond % 100) / 100,
        velocityY = -3 - 2 * (DateTime.now().microsecond % 100) / 100,
        size = 4 + 6 * (DateTime.now().millisecond % 100) / 100,
        color = [
          Colors.red,
          Colors.pink,
          Colors.orange,
          Colors.yellow,
          AppTheme.primaryColor,
          AppTheme.secondaryColor,
        ][(DateTime.now().millisecond % 6)],
        rotation = 2 * 3.14159 * (DateTime.now().microsecond % 100) / 100;
}
