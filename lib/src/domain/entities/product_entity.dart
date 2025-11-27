class ProductEntity {
  final String id; //se envia como texto
  final String name;
  final double price;
  final int stock;
  final String category;

ProductEntity({
  required this.id,
  required this.name,
  required this.price,
  required this.stock,  
  required this.category,
});

  @override
  String toString() {
    return 'ProductEntity(id: $id, price: $price, stock: $stock, category: $category)';
  }
}