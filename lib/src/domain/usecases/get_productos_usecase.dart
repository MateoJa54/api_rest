import '../entities/product_entity.dart';
import '../../data/repositories/base_repository.dart';

/// Use case para obtener la lista de productos
class GetProductosUsecase {
  
    final BaseRepository repository;

    GetProductosUsecase(this.repository);

    Future<List<ProductEntity>> call() async {//llama al repositorio para obtener los productos
        return await repository.getProductos();
    }
}
