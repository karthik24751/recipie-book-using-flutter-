import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lottie/lottie.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../theme/app_theme.dart';
import '../services/notification_service.dart';
import '../services/tts_service.dart';

class StepByStepView extends StatefulWidget {
  final List<String> instructions;
  final String recipeName;
  final String? recipeId;
  final bool isCookingMode;
  final ValueChanged<bool>? onCookingModeChanged;

  const StepByStepView({
    super.key,
    required this.instructions,
    required this.recipeName,
    this.recipeId,
    this.isCookingMode = false,
    this.onCookingModeChanged,
  });

  @override
  State<StepByStepView> createState() => _StepByStepViewState();
}

class _StepByStepViewState extends State<StepByStepView>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late AnimationController _cookingModeController;
  late PageController _pageController;
  
  int _currentStep = 0;
  final List<bool> _completedSteps = [];
  bool _showTimer = false;
  int _timerSeconds = 0;
  String? _timerDescription;
  final TTSService _ttsService = TTSService();
  bool _voiceOverEnabled = true;
  bool _isCurrentStepSpeaking = false;

  @override
  void initState() {
    super.initState();
    
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    
    _cookingModeController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    
    _pageController = PageController();
    _completedSteps.addAll(List.filled(widget.instructions.length, false));
    
    _animationController.forward();
    _ttsService.initialize();
    
    if (widget.isCookingMode) {
      _cookingModeController.forward();
      _speakRecipeStart();
    }
  }

  @override
  void didUpdateWidget(StepByStepView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isCookingMode != oldWidget.isCookingMode) {
      if (widget.isCookingMode) {
        _cookingModeController.forward();
        _speakRecipeStart();
        // Speak the first step after a delay
        Future.delayed(const Duration(seconds: 3), () {
          _speakCurrentStep();
        });
      } else {
        _cookingModeController.reverse();
        _ttsService.stop();
      }
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    _cookingModeController.dispose();
    _pageController.dispose();
    _ttsService.stop();
    super.dispose();
  }

  void _speakRecipeStart() {
    if (_voiceOverEnabled) {
      _ttsService.speakRecipeTitle(widget.recipeName);
    }
  }

  void _speakCurrentStep() {
    if (_voiceOverEnabled && _currentStep < widget.instructions.length) {
      setState(() {
        _isCurrentStepSpeaking = true;
      });
      _ttsService.speakInstruction(
        widget.instructions[_currentStep], 
        _currentStep + 1
      );
      // Stop highlighting after estimated speech time
      Future.delayed(Duration(seconds: widget.instructions[_currentStep].length ~/ 10 + 3), () {
        if (mounted) {
          setState(() {
            _isCurrentStepSpeaking = false;
          });
        }
      });
    }
  }

  void _toggleVoiceOver() {
    setState(() {
      _voiceOverEnabled = !_voiceOverEnabled;
    });
    if (!_voiceOverEnabled) {
      _ttsService.stop();
    }
  }

  void _addToCookingHistory() {
    if (widget.recipeId != null) {
      try {
        final box = Hive.box('cooking_history');
        final history = List<Map<String, dynamic>>.from(
          box.get('history', defaultValue: <Map<String, dynamic>>[])
        );
        
        history.insert(0, {
          'recipeId': widget.recipeId!,
          'recipeName': widget.recipeName,
          'cookedAt': DateTime.now().toIso8601String(),
        });
        
        // Keep only last 50 entries
        if (history.length > 50) {
          history.removeRange(50, history.length);
        }
        
        box.put('history', history);
      } catch (e) {
        print('Error adding to cooking history: $e');
      }
    }
  }

  void _toggleCookingMode() {
    widget.onCookingModeChanged?.call(!widget.isCookingMode);
    HapticFeedback.mediumImpact();
  }

  void _toggleStep(int index) {
    setState(() {
      _completedSteps[index] = !_completedSteps[index];
    });
    
    HapticFeedback.lightImpact();
    
    if (_completedSteps[index] && index == widget.instructions.length - 1) {
      _addToCookingHistory();
      _showCompletionAnimation();
      NotificationService().showCookingCompleteNotification(widget.recipeName);
      if (_voiceOverEnabled) {
        _ttsService.speakCompletion(widget.recipeName);
      }
    }
  }

  void _showCompletionAnimation() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => _CompletionDialog(
        recipeName: widget.recipeName,
        onDismiss: () => Navigator.of(context).pop(),
      ),
    );
  }

  void _nextStep() {
    if (_currentStep < widget.instructions.length - 1) {
      setState(() {
        _currentStep++;
      });
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
      _speakCurrentStep();
    }
  }

  void _previousStep() {
    if (_currentStep > 0) {
      setState(() {
        _currentStep--;
      });
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _startTimer(int minutes, String description) {
    setState(() {
      _timerSeconds = minutes * 60;
      _timerDescription = description;
      _showTimer = true;
    });
    
    NotificationService().showCookingTimerNotification(
      widget.recipeName,
      description,
    );
  }

  IconData _getStepIcon(int index) {
    final instruction = widget.instructions[index].toLowerCase();
    
    if (instruction.contains('heat') || instruction.contains('preheat')) {
      return Icons.whatshot;
    } else if (instruction.contains('mix') || instruction.contains('stir')) {
      return Icons.blender;
    } else if (instruction.contains('chop') || instruction.contains('cut')) {
      return Icons.content_cut;
    } else if (instruction.contains('bake') || instruction.contains('cook')) {
      return Icons.local_fire_department;
    } else if (instruction.contains('add') || instruction.contains('pour')) {
      return Icons.add_circle;
    } else if (instruction.contains('season') || instruction.contains('salt')) {
      return Icons.grain;
    } else if (instruction.contains('serve') || instruction.contains('plate')) {
      return Icons.restaurant;
    } else {
      return Icons.radio_button_unchecked;
    }
  }

  Widget _buildNormalView() {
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
                  Icons.list_alt,
                  color: AppTheme.primaryColor,
                  size: 24,
                ),
                const SizedBox(width: 12),
                Text(
                  'Instructions',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                Flexible(
                  child: ElevatedButton.icon(
                    onPressed: _toggleCookingMode,
                    icon: const Icon(Icons.play_arrow, size: 18),
                    label: const Text(
                      'Start Cook',
                      style: TextStyle(fontSize: 14),
                    ),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: widget.instructions.length,
            separatorBuilder: (context, index) => const SizedBox(height: 16),
            itemBuilder: (context, index) {
              final instruction = widget.instructions[index];
              final isCompleted = _completedSteps[index];
              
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
                child: GestureDetector(
                  onTap: () => _toggleStep(index),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isCompleted
                          ? Colors.green.withOpacity(0.1)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(
                        color: isCompleted
                            ? Colors.green.withOpacity(0.3)
                            : Colors.grey.withOpacity(0.2),
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: isCompleted
                                ? Colors.green
                                : AppTheme.primaryColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: isCompleted
                                  ? Colors.green
                                  : AppTheme.primaryColor,
                              width: 2,
                            ),
                          ),
                          child: isCompleted
                              ? const Icon(
                                  Icons.check,
                                  color: Colors.white,
                                  size: 20,
                                )
                              : Icon(
                                  _getStepIcon(index),
                                  color: AppTheme.primaryColor,
                                  size: 20,
                                ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Step ${index + 1}',
                                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                  color: AppTheme.primaryColor,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 8),
                              AnimatedDefaultTextStyle(
                                duration: const Duration(milliseconds: 300),
                                style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                                  decoration: isCompleted
                                      ? TextDecoration.lineThrough
                                      : TextDecoration.none,
                                  color: isCompleted
                                      ? Colors.grey[600]
                                      : null,
                                  height: 1.5,
                                ),
                                child: Text(instruction),
                              ),
                            ],
                          ),
                        ),
                      ],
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
  }

  Widget _buildCookingModeView() {
    return Container(
      margin: const EdgeInsets.all(24),
      decoration: AppTheme.glassmorphismDecoration(context),
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppTheme.primaryColor.withOpacity(0.1),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(25),
                topRight: Radius.circular(25),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.restaurant_menu,
                  color: AppTheme.primaryColor,
                  size: 24,
                ),
                const SizedBox(width: 12),
                Text(
                  'Cooking Mode',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppTheme.primaryColor,
                  ),
                ),
                const Spacer(),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      onPressed: _toggleVoiceOver,
                      icon: Icon(_voiceOverEnabled ? Icons.volume_up : Icons.volume_off),
                      color: AppTheme.primaryColor,
                      tooltip: _voiceOverEnabled ? 'Disable Voice-Over' : 'Enable Voice-Over',
                    ),
                    IconButton(
                      onPressed: _speakCurrentStep,
                      icon: const Icon(Icons.play_arrow),
                      color: AppTheme.primaryColor,
                      tooltip: 'Repeat Current Step',
                    ),
                    IconButton(
                      onPressed: _toggleCookingMode,
                      icon: const Icon(Icons.close),
                      color: AppTheme.primaryColor,
                    ),
                  ],
                ),
              ],
            ),
          ),
          
          // Progress Indicator
          Container(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Step ${_currentStep + 1} of ${widget.instructions.length}',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      '${((_currentStep + 1) / widget.instructions.length * 100).round()}%',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppTheme.primaryColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                LinearProgressIndicator(
                  value: (_currentStep + 1) / widget.instructions.length,
                  backgroundColor: Colors.grey.withOpacity(0.3),
                  valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryColor),
                  minHeight: 6,
                ),
              ],
            ),
          ),
          
          // Step Content
          Expanded(
            child: PageView.builder(
              controller: _pageController,
              onPageChanged: (index) {
                setState(() {
                  _currentStep = index;
                });
              },
              itemCount: widget.instructions.length,
              itemBuilder: (context, index) {
                return Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          color: AppTheme.primaryColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(40),
                          border: Border.all(
                            color: AppTheme.primaryColor,
                            width: 3,
                          ),
                        ),
                        child: Icon(
                          _getStepIcon(index),
                          color: AppTheme.primaryColor,
                          size: 40,
                        ),
                      ),
                      const SizedBox(height: 24),
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: (_isCurrentStepSpeaking && index == _currentStep) 
                              ? Colors.blue.withOpacity(0.1)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(12),
                          border: (_isCurrentStepSpeaking && index == _currentStep)
                              ? Border.all(color: Colors.blue, width: 2)
                              : null,
                        ),
                        child: Text(
                          widget.instructions[index],
                          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            height: 1.6,
                            fontSize: 18,
                            color: (_isCurrentStepSpeaking && index == _currentStep)
                                ? Colors.blue
                                : null,
                            fontWeight: (_isCurrentStepSpeaking && index == _currentStep)
                                ? FontWeight.w600
                                : FontWeight.normal,
                            backgroundColor: (_isCurrentStepSpeaking && index == _currentStep)
                                ? Colors.blue.withOpacity(0.2)
                                : null,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                      const SizedBox(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          ElevatedButton.icon(
                            onPressed: () => _startTimer(5, 'Step ${index + 1}'),
                            icon: const Icon(Icons.timer, size: 20),
                            label: const Text('5 min'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.secondaryColor,
                            ),
                          ),
                          ElevatedButton.icon(
                            onPressed: () => _startTimer(10, 'Step ${index + 1}'),
                            icon: const Icon(Icons.timer, size: 20),
                            label: const Text('10 min'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.secondaryColor,
                            ),
                          ),
                          ElevatedButton.icon(
                            onPressed: () => _startTimer(15, 'Step ${index + 1}'),
                            icon: const Icon(Icons.timer, size: 20),
                            label: const Text('15 min'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.secondaryColor,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          
          // Navigation Controls
          Container(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _currentStep > 0 ? _previousStep : null,
                    icon: const Icon(Icons.arrow_back),
                    label: const Text('Previous'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.grey[600],
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                ElevatedButton(
                  onPressed: () => _toggleStep(_currentStep),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _completedSteps[_currentStep] 
                        ? Colors.green 
                        : AppTheme.primaryColor,
                    shape: const CircleBorder(),
                    padding: const EdgeInsets.all(16),
                  ),
                  child: Icon(
                    _completedSteps[_currentStep] 
                        ? Icons.check 
                        : Icons.done,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _currentStep < widget.instructions.length - 1 
                        ? _nextStep 
                        : null,
                    icon: const Icon(Icons.arrow_forward),
                    label: const Text('Next'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _cookingModeController,
      builder: (context, child) {
        return widget.isCookingMode 
            ? _buildCookingModeView()
            : _buildNormalView();
      },
    );
  }
}

class _CompletionDialog extends StatefulWidget {
  final String recipeName;
  final VoidCallback onDismiss;

  const _CompletionDialog({
    required this.recipeName,
    required this.onDismiss,
  });

  @override
  State<_CompletionDialog> createState() => _CompletionDialogState();
}

class _CompletionDialogState extends State<_CompletionDialog>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );
    _controller.forward();
    
    Future.delayed(const Duration(milliseconds: 3000), () {
      if (mounted) {
        widget.onDismiss();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.all(32),
        decoration: AppTheme.glassmorphismDecoration(context),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 120,
              height: 120,
              child: Lottie.asset(
                'assets/animations/cooking_complete.json',
                controller: _controller,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.green,
                    ),
                    child: const Icon(
                      Icons.check,
                      color: Colors.white,
                      size: 60,
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Congratulations! 🎉',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: Colors.green,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Your ${widget.recipeName} is ready to serve!',
              style: Theme.of(context).textTheme.bodyLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: widget.onDismiss,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
              ),
              child: const Text('Enjoy your meal!'),
            ),
          ],
        ),
      ),
    );
  }
}
