import 'package:consumo_api_rest/src/domain/usecases/create_producto_usecase.dart';
import 'package:consumo_api_rest/src/domain/usecases/update_producto_usecase.dart';
import 'package:consumo_api_rest/src/domain/usecases/delete_producto_usecase.dart';

import '../../domain/entities/product_entity.dart';
import '../../domain/usecases/get_productos_usecase.dart';
import 'base_viewmodel.dart';

class ProductoViewModel extends BaseViewModel {
  // CORRECCIÓN 1: Le cambié el nombre a 'getUseCase' para que coincida con tu main.dart
  // y sea consistente con create, update y delete.
  final GetProductosUsecase getUseCase; 
  final CreateProductoUsecase createUseCase;
  final UpdateProductoUsecase updateUseCase;
  final DeleteProductoUsecase deleteUseCase;

  List<ProductEntity> productos = []; 

  ProductoViewModel({
    required this.getUseCase, // Antes se llamaba useCase
    required this.createUseCase, 
    required this.updateUseCase, 
    required this.deleteUseCase
  });

  Future<void> cargarProductos() async {
    setLoading(true);
    try {
      // Usamos .call() explícitamente por claridad
      productos = await getUseCase.call();
      
      // CORRECCIÓN 2: ¡CRUCIAL! Avisar a la UI que pinte la lista
      notifyListeners(); 
    } catch (e) {
      // Aquí podrías guardar un mensaje de error para mostrarlo en la UI
      print("Error cargando productos: $e");
    } finally {
      // Esto asegura que el circulito de carga desaparezca aunque falle la API
      setLoading(false);
    }
  } 

  Future<void> agregarProductos(ProductEntity p) async {
    setLoading(true); // Opcional: mostrar carga mientras agrega
    try {
      await createUseCase.call(p);
      await cargarProductos(); // Recarga la lista actualizada
    } catch (e) {
      print("Error agregando: $e");
      setLoading(false); // Apagamos carga si hubo error manual
    }
  } 

  Future<void> editarProductos(String id, ProductEntity p) async {
    setLoading(true);
    try {
      await updateUseCase.call(id, p);
      await cargarProductos(); 
    } catch (e) {
       print("Error editando: $e");
       setLoading(false);
    }
  }

  Future<void> eliminarProductos(String id) async {
    setLoading(true);
    try {
      await deleteUseCase.call(id);
      await cargarProductos();
    } catch (e) {
       print("Error eliminando: $e");
       setLoading(false);
    }
  }
}