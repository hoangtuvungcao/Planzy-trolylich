import '../entities/category.dart';
import '../repositories/category_repository.dart';

class GetCategories {
  final CategoryRepository repository;

  GetCategories(this.repository);

  Future<List<Category>> call(int semesterId) async {
    return repository.getCategories(semesterId);
  }
}

class AddCategory {
  final CategoryRepository repository;

  AddCategory(this.repository);

  Future<int> call(Category category) async {
    return repository.addCategory(category);
  }
}
