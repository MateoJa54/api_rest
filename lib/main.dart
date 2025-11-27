import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// Capa de Presentación
import 'src/presentation/viewmodel/producto_viewmodel.dart';
import 'src/presentation/routes/app_route.dart';

// Capa de Dominio (Use Cases)
import 'src/domain/usecases/get_productos_usecase.dart';
import 'src/domain/usecases/create_producto_usecase.dart';
import 'src/domain/usecases/update_producto_usecase.dart';
import 'src/domain/usecases/delete_producto_usecase.dart';

// Capa de Datos
import 'src/data/repositories/producto_repository.dart';
import 'src/data/datasources/producto_api_datasource.dart';

void main() {
  // 1. Instanciar Datos
  final dataSource = ProductoApiDatasource();
  final repo = ProductoRepository(dataSource);

  // 2. Instanciar Casos de Uso (Conectarlos al repo)
  final getUC = GetProductosUsecase(repo);
  final createUC = CreateProductoUsecase(repo);
  final updateUC = UpdateProductoUsecase(repo);
  final deleteUC = DeleteProductoUsecase(repo);

  // 3. Correr App inyectando todo
  runApp(MyApp(
    getUC: getUC,
    createUC: createUC,
    updateUC: updateUC,
    deleteUC: deleteUC,
  ));
}

class MyApp extends StatelessWidget {
  final GetProductosUsecase getUC;
  final CreateProductoUsecase createUC;
  final UpdateProductoUsecase updateUC;
  final DeleteProductoUsecase deleteUC;

  const MyApp({
    super.key,
    required this.getUC,
    required this.createUC,
    required this.updateUC,
    required this.deleteUC,
  });

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => ProductoViewModel(
            getUseCase: getUC,
            createUseCase: createUC,
            updateUseCase: updateUC,
            deleteUseCase: deleteUC,
          )..cargarProductos(), // Carga inicial
        ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: "Consumo API Flutter",
        routes: AppRoutes.routes,
      ),
    );
  }
}