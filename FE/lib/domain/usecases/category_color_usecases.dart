import '../repositories/category_repository.dart';

class UpdateCategoryColorUsecase {
  final CategoryRepository repository;

  UpdateCategoryColorUsecase(this.repository);

  Future<void> call(int categoryId, String hexColor) async {
    // Validate hex color
    if (!_isValidHexColor(hexColor)) {
      throw ArgumentError('Invalid hex color format');
    }

    await repository.updateCategoryColor(categoryId, hexColor);
  }

  bool _isValidHexColor(String hex) {
    final regExp = RegExp(r'^#?[0-9A-Fa-f]{6}$');
    return regExp.hasMatch(hex);
  }
}

class GetCategoryColorUsecase {
  final CategoryRepository repository;

  GetCategoryColorUsecase(this.repository);

  Future<String> call(int categoryId) async {
    final categories = await repository.getCategories(
      0,
    ); // semesterId not needed here
    final category = categories.firstWhere(
      (c) => c.id == categoryId,
      orElse: () => throw Exception('Category not found'),
    );
    return category.color;
  }
}
