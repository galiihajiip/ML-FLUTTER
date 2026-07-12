# Presentation Layer

This package contains all UI-related code.

## Controllers
- FoodRecognizerController — Top-level app state (model loading)
- PredictionPageController — Per-prediction recipe + nutrition loading

## Pages
- HomePage — Image picker + analysis trigger
- LiveCameraPage — Real-time camera feed with live detection
- PredictionPage — Detailed results with nutrition and recipe

## Widgets
- AsyncStateView — Generic loading/error/empty state widget
- ImageSourceSheet — Bottom sheet for choosing image source
- NutritionSection — Macronutrient display card
- PredictionSummaryCard — Top prediction label and confidence chip
- RecipeSection — Meal ingredients and cooking instructions
