import 'package:flutter_test/flutter_test.dart';
import 'package:consumo_api_rest/main.dart';

// Importamos tus entidades y usecases
import 'package:consumo_api_rest/src/domain/entities/product_entity.dart';
import 'package:consumo_api_rest/src/domain/usecases/get_productos_usecase.dart';

void main() {
  testWidgets('La app carga y muestra el título Productos', (WidgetTester tester) async {
    // 1. Preparamos el UseCase falso (Mock)
    final mockUseCase = MockGetProductosUsecase();

    // 2. Construimos la app inyectando el Mock

    // 3. Esperamos a que la UI termine de renderizar (por el FutureBuilder/Provider)
    await tester.pump();

    // 4. Verificamos que aparezca el título de tu AppBar
    expect(find.text('Productos'), findsOneWidget);
    
    // Verificamos que NO exista el contador antiguo
    expect(find.text('0'), findsNothing);
  });
}

// --- CLASE MOCK (SIMULADA) PARA EL TEST ---
// Esto engaña a la app para que crea que es el UseCase real, 
// pero devuelve datos de prueba inmediatamente sin internet.

class MockGetProductosUsecase implements GetProductosUsecase {
  @override
  // No necesitamos el repositorio real para el test
  get repository => throw UnimplementedError();

  @override
  Future<List<ProductEntity>> call() async {
    // Devolvemos una lista falsa de prueba
    return [
      ProductEntity(
        id: "1", 
        name: "Producto Test", 
        price: 100.0, 
        stock: 10, 
        category: "Test"
      )
    ];
  }
}