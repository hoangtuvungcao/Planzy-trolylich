import '../../domain/entities/category.dart';
import '../../domain/repositories/category_repository.dart';
import '../datasources/local_data_source.dart';

class CategoryRepositoryImpl implements CategoryRepository {
  final LocalDataSource localDataSource;

  CategoryRepositoryImpl(this.localDataSource);

  @override
  Future<int> addCategory(Category category) {
    return localDataSource.addCategory(category);
  }

  @override
  Future<List<Category>> getCategories(int semesterId) {
    return localDataSource.getCategories(semesterId);
  }

  @override
  Future<int> updateCategoryColor(int categoryId, String hexColor) {
    return localDataSource.updateCategoryColor(categoryId, hexColor);
  }
}
