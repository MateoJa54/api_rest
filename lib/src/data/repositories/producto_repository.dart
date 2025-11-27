import '../../domain/entities/product_entity.dart';
import '../datasources/base_datasources.dart';
import 'base_repository.dart';

class ProductoRepository implements BaseRepository {
  final BaseDatasources ds;
  ProductoRepository(this.ds);

  @override
  Future<List<ProductEntity>> getProductos()  {
    return ds.fetchProductos();// llama al datasource para obtener los productos, get, api, json a objeto
  }
  @override
  Future<ProductEntity> createProductos(ProductEntity p)  {
    return ds.createProductos({
      'name': p.name,
      'price': p.price,
      'stock': p.stock,
      'category': p.category,
    });
  }

  @override
  Future<ProductEntity> updateProductos(String id, ProductEntity p) {
    return ds.updateProductos(id, {
      'name': p.name,
      'price': p.price,
      'stock': p.stock,             
      'category': p.category,
    });

  }
    //detele producto
  @override
  Future<bool> deleteProductos(String id){
    return ds.deleteProductos(id);
  }
}