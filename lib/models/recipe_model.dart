import 'package:hive/hive.dart';
import 'package:json_annotation/json_annotation.dart';

part 'recipe_model.g.dart';

@HiveType(typeId: 0)
@JsonSerializable()
class RecipeModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final String description;

  @HiveField(3)
  final String imageUrl;

  @HiveField(4)
  final String cuisine;

  @HiveField(5)
  final int prepTimeMinutes;

  @HiveField(6)
  final int cookTimeMinutes;

  @HiveField(7)
  final int servings;

  @HiveField(8)
  final String difficulty;

  @HiveField(9)
  final List<String> ingredients;

  @HiveField(10)
  final List<String> instructions;

  @HiveField(11)
  final List<String> tags;

  @HiveField(12)
  final NutritionInfo? nutrition;

  @HiveField(13)
  final double rating;

  @HiveField(14)
  final int reviewCount;

  @HiveField(15)
  final String author;

  @HiveField(16)
  final DateTime createdAt;

  @HiveField(17)
  final bool isVegetarian;

  @HiveField(18)
  final bool isVegan;

  @HiveField(19)
  final bool isGlutenFree;

  @HiveField(20)
  final bool isDairyFree;

  RecipeModel({
    required this.id,
    required this.title,
    required this.description,
    required this.imageUrl,
    required this.cuisine,
    required this.prepTimeMinutes,
    required this.cookTimeMinutes,
    required this.servings,
    required this.difficulty,
    required this.ingredients,
    required this.instructions,
    required this.tags,
    this.nutrition,
    required this.rating,
    required this.reviewCount,
    required this.author,
    required this.createdAt,
    required this.isVegetarian,
    required this.isVegan,
    required this.isGlutenFree,
    required this.isDairyFree,
  });

  factory RecipeModel.fromJson(Map<String, dynamic> json) =>
      _$RecipeModelFromJson(json);

  Map<String, dynamic> toJson() => _$RecipeModelToJson(this);

  int get totalTimeMinutes => prepTimeMinutes + cookTimeMinutes;

  String get formattedPrepTime {
    if (prepTimeMinutes < 60) {
      return '${prepTimeMinutes}m';
    } else {
      final hours = prepTimeMinutes ~/ 60;
      final minutes = prepTimeMinutes % 60;
      return minutes > 0 ? '${hours}h ${minutes}m' : '${hours}h';
    }
  }

  String get formattedCookTime {
    if (cookTimeMinutes < 60) {
      return '${cookTimeMinutes}m';
    } else {
      final hours = cookTimeMinutes ~/ 60;
      final minutes = cookTimeMinutes % 60;
      return minutes > 0 ? '${hours}h ${minutes}m' : '${hours}h';
    }
  }

  String get formattedTotalTime {
    if (totalTimeMinutes < 60) {
      return '${totalTimeMinutes}m';
    } else {
      final hours = totalTimeMinutes ~/ 60;
      final minutes = totalTimeMinutes % 60;
      return minutes > 0 ? '${hours}h ${minutes}m' : '${hours}h';
    }
  }

  List<String> get dietaryTags {
    List<String> dietary = [];
    if (isVegetarian) dietary.add('Vegetarian');
    if (isVegan) dietary.add('Vegan');
    if (isGlutenFree) dietary.add('Gluten-Free');
    if (isDairyFree) dietary.add('Dairy-Free');
    return dietary;
  }

  RecipeModel copyWith({
    String? id,
    String? title,
    String? description,
    String? imageUrl,
    String? cuisine,
    int? prepTimeMinutes,
    int? cookTimeMinutes,
    int? servings,
    String? difficulty,
    List<String>? ingredients,
    List<String>? instructions,
    List<String>? tags,
    NutritionInfo? nutrition,
    double? rating,
    int? reviewCount,
    String? author,
    DateTime? createdAt,
    bool? isVegetarian,
    bool? isVegan,
    bool? isGlutenFree,
    bool? isDairyFree,
  }) {
    return RecipeModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      imageUrl: imageUrl ?? this.imageUrl,
      cuisine: cuisine ?? this.cuisine,
      prepTimeMinutes: prepTimeMinutes ?? this.prepTimeMinutes,
      cookTimeMinutes: cookTimeMinutes ?? this.cookTimeMinutes,
      servings: servings ?? this.servings,
      difficulty: difficulty ?? this.difficulty,
      ingredients: ingredients ?? this.ingredients,
      instructions: instructions ?? this.instructions,
      tags: tags ?? this.tags,
      nutrition: nutrition ?? this.nutrition,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      author: author ?? this.author,
      createdAt: createdAt ?? this.createdAt,
      isVegetarian: isVegetarian ?? this.isVegetarian,
      isVegan: isVegan ?? this.isVegan,
      isGlutenFree: isGlutenFree ?? this.isGlutenFree,
      isDairyFree: isDairyFree ?? this.isDairyFree,
    );
  }
}

@HiveType(typeId: 1)
@JsonSerializable()
class NutritionInfo extends HiveObject {
  @HiveField(0)
  final int calories;

  @HiveField(1)
  final double protein;

  @HiveField(2)
  final double carbs;

  @HiveField(3)
  final double fat;

  @HiveField(4)
  final double fiber;

  @HiveField(5)
  final double sugar;

  @HiveField(6)
  final double sodium;

  NutritionInfo({
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
    required this.fiber,
    required this.sugar,
    required this.sodium,
  });

  factory NutritionInfo.fromJson(Map<String, dynamic> json) =>
      _$NutritionInfoFromJson(json);

  Map<String, dynamic> toJson() => _$NutritionInfoToJson(this);
}
