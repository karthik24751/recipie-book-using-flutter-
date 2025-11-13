import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_theme.dart';

class CustomSearchBar extends StatefulWidget {
  final String? hintText;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onClear;
  final VoidCallback? onFilterTap;
  final TextEditingController? controller;
  final bool showFilterButton;
  final bool isLoading;
  final List<String>? suggestions;
  final bool autofocus;

  const CustomSearchBar({
    super.key,
    this.hintText,
    this.onChanged,
    this.onSubmitted,
    this.onClear,
    this.onFilterTap,
    this.controller,
    this.showFilterButton = true,
    this.isLoading = false,
    this.suggestions,
    this.autofocus = false,
  });

  @override
  State<CustomSearchBar> createState() => _CustomSearchBarState();
}

class _CustomSearchBarState extends State<CustomSearchBar>
    with SingleTickerProviderStateMixin {
  late TextEditingController _controller;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;
  
  bool _showSuggestions = false;
  OverlayEntry? _overlayEntry;
  final LayerLink _layerLink = LayerLink();
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _controller = widget.controller ?? TextEditingController();
    
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));

    _scaleAnimation = Tween<double>(
      begin: 0.95,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOutCubic,
    ));

    _focusNode.addListener(_onFocusChange);
    _controller.addListener(_onTextChange);
    
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _focusNode.dispose();
    if (widget.controller == null) {
      _controller.dispose();
    }
    _removeOverlay();
    super.dispose();
  }

  void _onFocusChange() {
    if (_focusNode.hasFocus && widget.suggestions != null) {
      _showSuggestionsOverlay();
    } else {
      _hideSuggestionsOverlay();
    }
  }

  void _onTextChange() {
    widget.onChanged?.call(_controller.text);
    if (widget.suggestions != null) {
      if (_controller.text.isNotEmpty && _focusNode.hasFocus) {
        _showSuggestionsOverlay();
      } else {
        _hideSuggestionsOverlay();
      }
    }
  }

  void _showSuggestionsOverlay() {
    if (_overlayEntry != null || widget.suggestions == null) return;
    
    _overlayEntry = OverlayEntry(
      builder: (context) => _SuggestionsOverlay(
        layerLink: _layerLink,
        suggestions: _getFilteredSuggestions(),
        onSuggestionTap: _onSuggestionTap,
        animation: _fadeAnimation,
      ),
    );
    
    Overlay.of(context).insert(_overlayEntry!);
    setState(() {
      _showSuggestions = true;
    });
  }

  void _hideSuggestionsOverlay() {
    _removeOverlay();
    setState(() {
      _showSuggestions = false;
    });
  }

  void _removeOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  List<String> _getFilteredSuggestions() {
    if (widget.suggestions == null || _controller.text.isEmpty) {
      return widget.suggestions ?? [];
    }
    
    return widget.suggestions!
        .where((suggestion) =>
            suggestion.toLowerCase().contains(_controller.text.toLowerCase()))
        .take(5)
        .toList();
  }

  void _onSuggestionTap(String suggestion) {
    _controller.text = suggestion;
    _focusNode.unfocus();
    widget.onSubmitted?.call(suggestion);
    _hideSuggestionsOverlay();
  }

  void _onClear() {
    _controller.clear();
    widget.onClear?.call();
    HapticFeedback.lightImpact();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        return FadeTransition(
          opacity: _fadeAnimation,
          child: ScaleTransition(
            scale: _scaleAnimation,
            child: CompositedTransformTarget(
              link: _layerLink,
              child: Container(
                decoration: AppTheme.glassmorphismDecoration(context),
                child: Row(
                  children: [
                    // Search Icon
                    Padding(
                      padding: const EdgeInsets.only(left: 16, right: 8),
                      child: Icon(
                        Icons.search,
                        color: AppTheme.primaryColor,
                        size: 24,
                      ),
                    ),
                    
                    // Search Input
                    Expanded(
                      child: TextField(
                        controller: _controller,
                        focusNode: _focusNode,
                        autofocus: widget.autofocus,
                        decoration: InputDecoration(
                          hintText: widget.hintText ?? 'Search recipes...',
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 16,
                            horizontal: 8,
                          ),
                          hintStyle: TextStyle(
                            color: isDark ? Colors.white60 : Colors.black54,
                          ),
                        ),
                        style: TextStyle(
                          color: isDark ? Colors.white : Colors.black87,
                          fontSize: 16,
                        ),
                        onSubmitted: widget.onSubmitted,
                      ),
                    ),
                    
                    // Loading Indicator
                    if (widget.isLoading)
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 8),
                        child: SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              AppTheme.primaryColor,
                            ),
                          ),
                        ),
                      ),
                    
                    // Clear Button
                    if (_controller.text.isNotEmpty && !widget.isLoading)
                      IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: _onClear,
                        color: Colors.grey[600],
                        iconSize: 20,
                      ),
                    
                    // Filter Button
                    if (widget.showFilterButton)
                      Container(
                        margin: const EdgeInsets.only(right: 8),
                        child: IconButton(
                          icon: Icon(
                            Icons.tune,
                            color: AppTheme.secondaryColor,
                          ),
                          onPressed: widget.onFilterTap,
                          tooltip: 'Filters',
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _SuggestionsOverlay extends StatelessWidget {
  final LayerLink layerLink;
  final List<String> suggestions;
  final ValueChanged<String> onSuggestionTap;
  final Animation<double> animation;

  const _SuggestionsOverlay({
    required this.layerLink,
    required this.suggestions,
    required this.onSuggestionTap,
    required this.animation,
  });

  @override
  Widget build(BuildContext context) {
    if (suggestions.isEmpty) return const SizedBox.shrink();
    
    return CompositedTransformFollower(
      link: layerLink,
      showWhenUnlinked: false,
      offset: const Offset(0, 60),
      child: FadeTransition(
        opacity: animation,
        child: Material(
          elevation: 8,
          borderRadius: BorderRadius.circular(12),
          color: Theme.of(context).cardColor,
          child: Container(
            constraints: const BoxConstraints(maxHeight: 200),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: Colors.grey.withOpacity(0.2),
              ),
            ),
            child: ListView.separated(
              padding: const EdgeInsets.all(8),
              shrinkWrap: true,
              itemCount: suggestions.length,
              separatorBuilder: (context, index) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final suggestion = suggestions[index];
                return ListTile(
                  dense: true,
                  leading: const Icon(
                    Icons.search,
                    size: 20,
                    color: Colors.grey,
                  ),
                  title: Text(
                    suggestion,
                    style: const TextStyle(fontSize: 14),
                  ),
                  onTap: () => onSuggestionTap(suggestion),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class SearchBarWithVoice extends StatefulWidget {
  final String? hintText;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onClear;
  final VoidCallback? onFilterTap;
  final VoidCallback? onVoiceSearch;
  final TextEditingController? controller;
  final bool showFilterButton;
  final bool showVoiceButton;
  final bool isLoading;
  final bool isListening;

  const SearchBarWithVoice({
    super.key,
    this.hintText,
    this.onChanged,
    this.onSubmitted,
    this.onClear,
    this.onFilterTap,
    this.onVoiceSearch,
    this.controller,
    this.showFilterButton = true,
    this.showVoiceButton = true,
    this.isLoading = false,
    this.isListening = false,
  });

  @override
  State<SearchBarWithVoice> createState() => _SearchBarWithVoiceState();
}

class _SearchBarWithVoiceState extends State<SearchBarWithVoice>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );

    _pulseAnimation = Tween<double>(
      begin: 1.0,
      end: 1.2,
    ).animate(CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOut,
    ));

    if (widget.isListening) {
      _pulseController.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(SearchBarWithVoice oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isListening != oldWidget.isListening) {
      if (widget.isListening) {
        _pulseController.repeat(reverse: true);
      } else {
        _pulseController.stop();
        _pulseController.reset();
      }
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CustomSearchBar(
      hintText: widget.hintText,
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
      onClear: widget.onClear,
      controller: widget.controller,
      showFilterButton: false,
      isLoading: widget.isLoading,
      onFilterTap: () {
        // Custom row with voice and filter buttons
      },
    );
  }
}
