//consumir la API REST para obtener productos
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'base_datasources.dart';
import '../models/product_model.dart';

class ProductoApiDatasource implements BaseDatasources {
  final String baseUrl= "http://172.20.10.14:3000/api/productos";

  @override
  Future<List<ProductModel>> fetchProductos() async {
    final url = Uri.parse(baseUrl);
    final response = await http.get(url);

    if(response.statusCode != 200) {

      throw Exception('Failed to load products');
    }

    final List data = json.decode(response.body);
    return data.map((json) => ProductModel.fromJson(json)).toList();
  }

  @override
  Future<ProductModel> createProductos(Map<String, dynamic> data) async {
    final resp= await http.post(
      Uri.parse(baseUrl),
      headers: {"Contexto0-type": "application/json"},
      body: json.encode(data),
    );
    if(resp.statusCode != 201){
      throw Exception("Error al obtener productos");

    }
    return ProductModel.fromJson(json.decode(resp.body));
  }            

  @override
  Future<ProductModel> updateProductos(String id, Map<String, dynamic> data) async {
    final resp= await http.put(
      Uri.parse("$baseUrl/$id"),
      headers: {"Contexto0-type": "application/json"},
      body: json.encode(data),
    );
    if(resp.statusCode != 201){
      throw Exception("Error al obtener productos");

    }
    return ProductModel.fromJson(json.decode(resp.body));
  }

  @override
  Future<bool> deleteProductos(String id) async{
     final resp= await http.delete(
      Uri.parse("$baseUrl/$id"),
    );
    return resp.statusCode == 200;
  }
}