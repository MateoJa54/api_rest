import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodel/producto_viewmodel.dart';
import '../../domain/entities/product_entity.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    // Usamos watch para escuchar cambios en la lista
    final vm = context.watch<ProductoViewModel>();

    return Scaffold(
      appBar: AppBar(title: const Text("Productos CRUD")),
      
      // BOTÓN FLOTANTE: Para crear nuevos productos (Bonus)
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () => _mostrarModal(context, null), // null significa "Crear nuevo"
      ),

      body: vm.isLoading
          ? const Center(child: CircularProgressIndicator())
          : vm.productos.isEmpty
              ? const Center(child: Text("No hay productos"))
              : ListView.builder(
                  itemCount: vm.productos.length,
                  itemBuilder: (_, i) {
                    final p = vm.productos[i];
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      child: ListTile(
                        leading: CircleAvatar(child: Text(p.name[0].toUpperCase())), // Inicial del nombre
                        
                        title: Text(p.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                        
                        subtitle: Text("Precio: \$${p.price} | Stock: ${p.stock}\nCat: ${p.category}"),
                        isThreeLine: true,

                        // ACCIÓN 1: ELIMINAR (Bote de basura)
                        trailing: IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () {
                            // Confirmación antes de borrar (Buena práctica)
                            showDialog(
                              context: context,
                              builder: (ctx) => AlertDialog(
                                title: const Text("Eliminar"),
                                content: Text("¿Seguro que deseas borrar ${p.name}?"),
                                actions: [
                                  TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Cancelar")),
                                  TextButton(
                                    onPressed: () {
                                      // Llamamos al ViewModel para eliminar
                                      context.read<ProductoViewModel>().eliminarProductos(p.id);
                                      Navigator.pop(ctx);
                                    },
                                    child: const Text("Borrar", style: TextStyle(color: Colors.red)),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),

                        // ACCIÓN 2: EDITAR (Al tocar el elemento se abre el modal)
                        onTap: () => _mostrarModal(context, p), // Pasamos 'p' para editar
                      ),
                    );
                  },
                ),
    );
  }

  // Función auxiliar para mostrar el Modal de Formulario
  void _mostrarModal(BuildContext context, ProductEntity? producto) {
    showDialog(
      context: context,
      builder: (_) => ProductFormDialog(producto: producto),
    );
  }
}

// ---------------------------------------------------------
// WIDGET DEL FORMULARIO (MODAL)
// Lo ponemos aquí mismo para facilitar, pero idealmente iría en otro archivo.
// ---------------------------------------------------------
class ProductFormDialog extends StatefulWidget {
  final ProductEntity? producto; // Si es null, es CREAR. Si tiene datos, es EDITAR.

  const ProductFormDialog({super.key, this.producto});

  @override
  State<ProductFormDialog> createState() => _ProductFormDialogState();
}

class _ProductFormDialogState extends State<ProductFormDialog> {
  final _formKey = GlobalKey<FormState>();
  
  // Controladores para los campos de texto
  late TextEditingController _nameCtrl;
  late TextEditingController _priceCtrl;
  late TextEditingController _stockCtrl;
  late TextEditingController _catCtrl;

  @override
  void initState() {
    super.initState();
    // Pre-llenamos los datos si estamos editando
    _nameCtrl = TextEditingController(text: widget.producto?.name ?? '');
    _priceCtrl = TextEditingController(text: widget.producto?.price.toString() ?? '');
    _stockCtrl = TextEditingController(text: widget.producto?.stock.toString() ?? '');
    _catCtrl = TextEditingController(text: widget.producto?.category ?? '');
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _priceCtrl.dispose();
    _stockCtrl.dispose();
    _catCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.producto != null;

    return AlertDialog(
      title: Text(isEditing ? "Editar Producto" : "Nuevo Producto"),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nameCtrl,
                decoration: const InputDecoration(labelText: "Nombre"),
                validator: (v) => v!.isEmpty ? "Campo requerido" : null,
              ),
              TextFormField(
                controller: _priceCtrl,
                decoration: const InputDecoration(labelText: "Precio"),
                keyboardType: TextInputType.number,
                validator: (v) => v!.isEmpty ? "Campo requerido" : null,
              ),
              TextFormField(
                controller: _stockCtrl,
                decoration: const InputDecoration(labelText: "Stock"),
                keyboardType: TextInputType.number,
                validator: (v) => v!.isEmpty ? "Campo requerido" : null,
              ),
              TextFormField(
                controller: _catCtrl,
                decoration: const InputDecoration(labelText: "Categoría"),
                validator: (v) => v!.isEmpty ? "Campo requerido" : null,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text("Cancelar"),
        ),
        ElevatedButton(
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              _guardar();
            }
          },
          child: const Text("Guardar"),
        ),
      ],
    );
  }

  void _guardar() {
    // 1. Recoger datos del formulario
    final name = _nameCtrl.text;
    final price = double.tryParse(_priceCtrl.text) ?? 0.0;
    final stock = int.tryParse(_stockCtrl.text) ?? 0;
    final category = _catCtrl.text;

    // Obtener el ViewModel sin escuchar cambios (read)
    final vm = context.read<ProductoViewModel>();

    if (widget.producto != null) {
      // --- MODO EDITAR ---
      // Mantenemos el ID original
      final productoEditado = ProductEntity(
        id: widget.producto!.id, 
        name: name,
        price: price,
        stock: stock,
        category: category,
      );
      
      vm.editarProductos(widget.producto!.id, productoEditado);
    } else {
      // --- MODO CREAR ---
      // Generamos un ID temporal o dejamos que el backend lo asigne si envías string vacío
      final nuevoProducto = ProductEntity(
        id: DateTime.now().millisecondsSinceEpoch.toString(), // ID temporal
        name: name,
        price: price,
        stock: stock,
        category: category,
      );
      
      vm.agregarProductos(nuevoProducto);
    }

    // Cerrar el modal
    Navigator.pop(context);
  }
}