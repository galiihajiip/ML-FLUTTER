class Ingredient {
  const Ingredient({required this.name, required this.measure});

  final String name;
  final String measure;

  @override
  String toString() => measure.isEmpty ? name : '$name — $measure';
}
