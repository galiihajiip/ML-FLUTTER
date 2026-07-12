import 'dart:convert';

import 'package:google_generative_ai/google_generative_ai.dart';

import '../../core/config/app_config.dart';
import '../../core/error/app_exception.dart';
import '../models/nutrition_info.dart';

/// Requests an estimated-nutrition structured response from Gemini for a
/// given food name. The API key is never hardcoded; it is provided at
/// build/run time via --dart-define=GEMINI_API_KEY=... and read through
/// [AppConfig.geminiApiKey].
class GeminiNutritionService {
  static const _systemInstruction =
      'Anda memberikan estimasi kandungan nutrisi untuk satu porsi umum '
      'makanan. Kembalikan data terstruktur saja sesuai schema yang '
      'diberikan. Jangan memberi teks bebas di luar schema.';

  static final _schema = Schema.object(
    properties: {
      'calories': Schema.number(),
      'carbohydratesGrams': Schema.number(),
      'fatGrams': Schema.number(),
      'fiberGrams': Schema.number(),
      'proteinGrams': Schema.number(),
    },
    requiredProperties: [
      'calories',
      'carbohydratesGrams',
      'fatGrams',
      'fiberGrams',
      'proteinGrams',
    ],
  );

  bool get isConfigured => AppConfig.geminiApiKey.isNotEmpty;

  Future<NutritionInfo> getNutrition(String foodName) async {
    if (!isConfigured) {
      throw const GeminiException(
        'Gemini API key is not configured. Run with '
        '--dart-define=GEMINI_API_KEY=<key> to enable nutrition estimates.',
      );
    }

    final model = GenerativeModel(
      model: 'gemini-2.0-flash',
      apiKey: AppConfig.geminiApiKey,
      systemInstruction: Content.system(_systemInstruction),
      generationConfig: GenerationConfig(
        responseMimeType: 'application/json',
        responseSchema: _schema,
      ),
    );

    final first = await _attempt(model, 'Nama makanan: $foodName');
    if (first.info != null) return first.info!;

    final retry = await _attempt(
      model,
      'Nama makanan: $foodName\n\n'
      'Respons sebelumnya tidak valid. Kembalikan hanya JSON sesuai schema '
      'dengan lima angka non-negatif: calories, carbohydratesGrams, '
      'fatGrams, fiberGrams, proteinGrams.',
    );
    if (retry.info != null) return retry.info!;

    // Surface the most specific failure we saw, so callers/UI can show a
    // real cause (auth error, network error, empty response, bad JSON)
    // instead of a generic "malformed" message that hides the reason.
    throw GeminiException(
      retry.error ?? first.error ?? 'Gemini returned no usable response.',
    );
  }

  Future<({NutritionInfo? info, String? error})> _attempt(
    GenerativeModel model,
    String prompt,
  ) async {
    try {
      final response = await model
          .generateContent([Content.text(prompt)])
          .timeout(const Duration(seconds: 20));
      final text = response.text;
      if (text == null || text.isEmpty) {
        return (info: null, error: 'Gemini returned an empty response.');
      }
      Map<String, dynamic> decoded;
      try {
        decoded = jsonDecode(_stripFences(text)) as Map<String, dynamic>;
      } catch (e) {
        return (info: null, error: 'Gemini response was not valid JSON: $text');
      }
      final parsed = NutritionInfo.tryParse(decoded);
      if (parsed == null) {
        return (
          info: null,
          error: 'Gemini JSON did not match the expected schema: $decoded',
        );
      }
      return (info: parsed, error: null);
    } catch (e) {
      return (info: null, error: 'Gemini request failed: $e');
    }
  }

  String _stripFences(String text) {
    var t = text.trim();
    if (t.startsWith('```')) {
      t = t.replaceFirst(RegExp(r'^```[a-zA-Z]*\n?'), '');
      t = t.replaceFirst(RegExp(r'```$'), '');
    }
    return t.trim();
  }
}
