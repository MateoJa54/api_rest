import '../models/product_model.dart';
abstract class BaseDatasources { // clase abstracta para las fuentes de datos
  Future<List<ProductModel>> fetchProductos();//método para obtener la lista de productos
  Future<ProductModel> createProductos(Map<String, dynamic> data);
  Future<ProductModel> updateProductos(String id, Map<String, dynamic> data);
  Future<bool> deleteProductos(String id);
}