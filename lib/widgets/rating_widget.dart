import 'package:flutter/material.dart';

class RatingWidget extends StatelessWidget {
  final double rating;
  final int reviewCount;
  final double size;
  final Color? activeColor;
  final Color? inactiveColor;
  final bool showReviewCount;
  final MainAxisSize mainAxisSize;

  const RatingWidget({
    super.key,
    required this.rating,
    required this.reviewCount,
    this.size = 16,
    this.activeColor,
    this.inactiveColor,
    this.showReviewCount = true,
    this.mainAxisSize = MainAxisSize.min,
  });

  @override
  Widget build(BuildContext context) {
    final activeStarColor = activeColor ?? Colors.amber;
    final inactiveStarColor = inactiveColor ?? Colors.grey[300]!;
    
    return Row(
      mainAxisSize: mainAxisSize,
      children: [
        // Star Rating
        Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(5, (index) {
            final starValue = index + 1;
            
            if (rating >= starValue) {
              // Full star
              return Icon(
                Icons.star,
                size: size,
                color: activeStarColor,
              );
            } else if (rating >= starValue - 0.5) {
              // Half star
              return Stack(
                children: [
                  Icon(
                    Icons.star,
                    size: size,
                    color: inactiveStarColor,
                  ),
                  ClipRect(
                    clipper: _HalfStarClipper(),
                    child: Icon(
                      Icons.star,
                      size: size,
                      color: activeStarColor,
                    ),
                  ),
                ],
              );
            } else {
              // Empty star
              return Icon(
                Icons.star_border,
                size: size,
                color: inactiveStarColor,
              );
            }
          }),
        ),
        
        if (showReviewCount) ...[
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              '${rating.toStringAsFixed(1)} (${_formatReviewCount(reviewCount)})',
              style: TextStyle(
                fontSize: size * 0.7,
                color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
            overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ],
    );
  }

  String _formatReviewCount(int count) {
    if (count < 1000) {
      return count.toString();
    } else if (count < 1000000) {
      return '${(count / 1000).toStringAsFixed(1)}k';
    } else {
      return '${(count / 1000000).toStringAsFixed(1)}m';
    }
  }
}

class _HalfStarClipper extends CustomClipper<Rect> {
  @override
  Rect getClip(Size size) {
    return Rect.fromLTWH(0, 0, size.width / 2, size.height);
  }

  @override
  bool shouldReclip(CustomClipper<Rect> oldClipper) => false;
}

class InteractiveRatingWidget extends StatefulWidget {
  final double initialRating;
  final ValueChanged<double>? onRatingChanged;
  final double size;
  final Color? activeColor;
  final Color? inactiveColor;
  final bool allowHalfRating;

  const InteractiveRatingWidget({
    super.key,
    this.initialRating = 0,
    this.onRatingChanged,
    this.size = 24,
    this.activeColor,
    this.inactiveColor,
    this.allowHalfRating = true,
  });

  @override
  State<InteractiveRatingWidget> createState() => _InteractiveRatingWidgetState();
}

class _InteractiveRatingWidgetState extends State<InteractiveRatingWidget> {
  late double _currentRating;

  @override
  void initState() {
    super.initState();
    _currentRating = widget.initialRating;
  }

  void _updateRating(double rating) {
    setState(() {
      _currentRating = rating;
    });
    widget.onRatingChanged?.call(rating);
  }

  @override
  Widget build(BuildContext context) {
    final activeStarColor = widget.activeColor ?? Colors.amber;
    final inactiveStarColor = widget.inactiveColor ?? Colors.grey[300]!;
    
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (index) {
        final starValue = index + 1;
        
        return GestureDetector(
          onTap: () {
            if (widget.allowHalfRating) {
              // Toggle between full, half, and empty
              if (_currentRating == starValue) {
                _updateRating(starValue - 0.5);
              } else if (_currentRating == starValue - 0.5) {
                _updateRating(0);
              } else {
                _updateRating(starValue.toDouble());
              }
            } else {
              _updateRating(starValue.toDouble());
            }
          },
          child: Container(
            padding: const EdgeInsets.all(4),
            child: _buildStar(starValue, activeStarColor, inactiveStarColor),
          ),
        );
      }),
    );
  }

  Widget _buildStar(int starValue, Color activeColor, Color inactiveColor) {
    if (_currentRating >= starValue) {
      // Full star
      return Icon(
        Icons.star,
        size: widget.size,
        color: activeColor,
      );
    } else if (_currentRating >= starValue - 0.5) {
      // Half star
      return Stack(
        children: [
          Icon(
            Icons.star,
            size: widget.size,
            color: inactiveColor,
          ),
          ClipRect(
            clipper: _HalfStarClipper(),
            child: Icon(
              Icons.star,
              size: widget.size,
              color: activeColor,
            ),
          ),
        ],
      );
    } else {
      // Empty star
      return Icon(
        Icons.star_border,
        size: widget.size,
        color: inactiveColor,
      );
    }
  }
}

class AnimatedRatingWidget extends StatefulWidget {
  final double rating;
  final int reviewCount;
  final double size;
  final Color? activeColor;
  final Color? inactiveColor;
  final Duration animationDuration;

  const AnimatedRatingWidget({
    super.key,
    required this.rating,
    required this.reviewCount,
    this.size = 16,
    this.activeColor,
    this.inactiveColor,
    this.animationDuration = const Duration(milliseconds: 1000),
  });

  @override
  State<AnimatedRatingWidget> createState() => _AnimatedRatingWidgetState();
}

class _AnimatedRatingWidgetState extends State<AnimatedRatingWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _ratingAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: widget.animationDuration,
      vsync: this,
    );

    _ratingAnimation = Tween<double>(
      begin: 0,
      end: widget.rating,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOutCubic,
    ));

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ratingAnimation,
      builder: (context, child) {
        return RatingWidget(
          rating: _ratingAnimation.value,
          reviewCount: widget.reviewCount,
          size: widget.size,
          activeColor: widget.activeColor,
          inactiveColor: widget.inactiveColor,
        );
      },
    );
  }
}
