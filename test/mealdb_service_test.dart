import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:food_recognizer_app/core/error/app_exception.dart';
import 'package:food_recognizer_app/data/services/mealdb_service.dart';

class _MockClient extends http.BaseClient {
  _MockClient(this.handler);
  final Future<http.Response> Function(http.BaseRequest request) handler;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final response = await handler(request);
    return http.StreamedResponse(
      Stream.value(utf8.encode(response.body)),
      response.statusCode,
    );
  }
}

void main() {
  test('returns Meal on successful search', () async {
    final client = _MockClient(
      (request) async => http.Response(
        jsonEncode({
          'meals': [
            {
              'idMeal': '1',
              'strMeal': 'Sushi Roll',
              'strMealThumb': 'https://example.com/x.jpg',
              'strInstructions': 'Roll it.',
            },
          ],
        }),
        200,
      ),
    );

    final service = MealDbService(client: client);
    final meal = await service.findMealForLabel('Sushi');
    expect(meal, isNotNull);
    expect(meal!.name, 'Sushi Roll');
  });

  test('returns null when meals is null', () async {
    final client = _MockClient(
      (request) async => http.Response(jsonEncode({'meals': null}), 200),
    );
    final service = MealDbService(client: client);
    final meal = await service.findMealForLabel('Nonexistent Food');
    expect(meal, isNull);
  });

  test('throws MealDbException on non-200', () async {
    final client = _MockClient((request) async => http.Response('error', 500));
    final service = MealDbService(client: client);
    expect(
      () => service.findMealForLabel('Sushi'),
      throwsA(isA<MealDbException>()),
    );
  });
}
