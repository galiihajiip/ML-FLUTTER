import 'package:flutter/material.dart';

import 'presentation/controllers/food_recognizer_controller.dart';
import 'presentation/pages/home_page.dart';

class FoodRecognizerApp extends StatefulWidget {
  const FoodRecognizerApp({super.key});

  @override
  State<FoodRecognizerApp> createState() => _FoodRecognizerAppState();
}

class _FoodRecognizerAppState extends State<FoodRecognizerApp> {
  late final FoodRecognizerController _controller;

  @override
  void initState() {
    super.initState();
    _controller = FoodRecognizerController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Food Recognizer',
      theme: ThemeData(colorSchemeSeed: Colors.deepOrange, useMaterial3: true),
      home: HomePage(controller: _controller),
    );
  }
}
