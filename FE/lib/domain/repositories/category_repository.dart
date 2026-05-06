import '../entities/category.dart';

abstract class CategoryRepository {
  Future<List<Category>> getCategories(int semesterId);
  Future<int> addCategory(Category category);
  Future<int> updateCategoryColor(int categoryId, String hexColor);
}
