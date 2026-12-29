import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class BikeColorOption {
  final String name;
  final Color color;

  /// When true, renders the bike's original studio finish without tinting.
  final bool isOriginal;

  /// Optional opacity (0..1) for the paint finish tint overlay.
  final double tintStrength;

  const BikeColorOption({
    required this.name,
    required this.color,
    this.isOriginal = false,
    this.tintStrength = 0.55,
  });
}

class BikeModel {
  final String id;
  final String name;
  final String subtitle;
  final int price;
  final double rating;
  final String imageAsset;
  final String engine;
  final String weight;
  final String maxSpeed;
  final bool isPopular;
  final bool isNewModel;
  final List<BikeColorOption> colorOptions;

  const BikeModel({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.price,
    required this.rating,
    required this.imageAsset,
    required this.engine,
    required this.weight,
    required this.maxSpeed,
    this.isPopular = false,
    this.isNewModel = false,
    required this.colorOptions,
  });

  String get formattedPrice {
    final str = price.toString();
    final buffer = StringBuffer('\$');
    for (int i = 0; i < str.length; i++) {
      if (i > 0 && (str.length - i) % 3 == 0) {
        buffer.write(',');
      }
      buffer.write(str[i]);
    }
    return buffer.toString();
  }

  String get msrpLabel => 'MSRP $formattedPrice';
}

const List<BikeColorOption> defaultColorOptions = [
  BikeColorOption(
    name: 'Midnight Navy',
    color: AppColors.swatchNavy,
    tintStrength: 0.62,
  ),
  BikeColorOption(
    name: 'Original Finish',
    color: AppColors.swatchBlack,
    isOriginal: true,
  ),
  BikeColorOption(
    name: 'Metallic Grey',
    color: AppColors.swatchGrey,
    tintStrength: 0.58,
  ),
  BikeColorOption(
    name: 'Copper Bronze',
    color: AppColors.swatchBronze,
    tintStrength: 0.62,
  ),
];

const List<BikeModel> mockBikes = [
  BikeModel(
    id: 'ninja-500-krt',
    name: 'Ninja 500 KRT Edition',
    subtitle: 'Being the first is the main goal of the new',
    price: 5499,
    rating: 4.8,
    imageAsset: 'assets/images/bike_ninja_green.png',
    engine: '451 cc',
    weight: '172 kg',
    maxSpeed: '118 mph',
    isPopular: true,
    colorOptions: defaultColorOptions,
  ),
  BikeModel(
    id: 'ninja-500-se-40th',
    name: 'Ninja 500 SE ABS',
    subtitle: 'Being the first is the main goal of the new',
    price: 5499,
    rating: 4.7,
    imageAsset: 'assets/images/bike_ninja_blue_green.png',
    engine: '495 cc',
    weight: '210 kg',
    maxSpeed: '143 mph',
    isPopular: true,
    colorOptions: defaultColorOptions,
  ),
  BikeModel(
    id: 'ninja-500-black',
    name: 'Ninja 500',
    subtitle: 'Being the first is the main goal of the new',
    price: 5299,
    rating: 4.6,
    imageAsset: 'assets/images/bike_ninja_black.png',
    engine: '451 cc',
    weight: '171 kg',
    maxSpeed: '117 mph',
    isNewModel: true,
    colorOptions: defaultColorOptions,
  ),
  BikeModel(
    id: 'ninja-500-se-abs-red',
    name: 'Ninja 500 SE ABS',
    subtitle: 'Being the first is the main goal of the new',
    price: 6399,
    rating: 4.9,
    imageAsset: 'assets/images/bike_ninja_red.png',
    engine: '495 cc',
    weight: '210 kg',
    maxSpeed: '143 mph',
    isNewModel: true,
    colorOptions: defaultColorOptions,
  ),
];

/// Featured hero superbike shown on Onboarding and in the full catalog.
const BikeModel featuredHeroBike = BikeModel(
  id: 'ninja-500-se-abs-hero',
  name: 'Ninja H2 SE ABS',
  subtitle: 'Being the first is the main goal of the new',
  price: 6399,
  rating: 4.6,
  imageAsset: 'assets/images/bike_h2_silver.png',
  engine: '495 cc',
  weight: '210 kg',
  maxSpeed: '143 mph',
  isPopular: true,
  isNewModel: true,
  colorOptions: defaultColorOptions,
);

/// Full showroom catalog displayed in the "See all" screen.
const List<BikeModel> allCatalogBikes = [
  ...mockBikes,
  featuredHeroBike,
];
