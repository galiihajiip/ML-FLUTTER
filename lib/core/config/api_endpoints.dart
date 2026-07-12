class ApiEndpoints {
  ApiEndpoints._();

  static const String mealDbBase = 'https://www.themealdb.com/api/json/v1/1';

  static Uri mealDbSearch(String query) => Uri.parse(
    '$mealDbBase/search.php',
  ).replace(queryParameters: {'s': query});

  static Uri mealDbLookup(String id) =>
      Uri.parse('$mealDbBase/lookup.php').replace(queryParameters: {'i': id});
}
