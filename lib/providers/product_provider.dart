import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:uuid/uuid.dart';
import 'dart:io';
import '../models/product_model.dart';

class ProductProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final Uuid _uuid = const Uuid();

  List<ProductModel> _products = [];
  List<ProductModel> _sellerProducts = [];
  bool _isLoading = false;
  String _searchQuery = '';

  List<ProductModel> get products => _searchQuery.isEmpty 
      ? _products 
      : _products.where((product) => 
          product.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          product.description.toLowerCase().contains(_searchQuery.toLowerCase())
        ).toList();
  
  List<ProductModel> get sellerProducts => _sellerProducts;
  bool get isLoading => _isLoading;
  String get searchQuery => _searchQuery;

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  Future<void> loadProducts() async {
    try {
      _isLoading = true;
      notifyListeners();

      final snapshot = await _firestore
          .collection('products')
          .where('isActive', isEqualTo: true)
          .orderBy('createdAt', descending: true)
          .get();

      _products = snapshot.docs
          .map((doc) => ProductModel.fromMap(doc.data()))
          .toList();
    } catch (e) {
      print('Error loading products: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadSellerProducts(String sellerId) async {
    try {
      _isLoading = true;
      notifyListeners();

      final snapshot = await _firestore
          .collection('products')
          .where('sellerId', isEqualTo: sellerId)
          .orderBy('createdAt', descending: true)
          .get();

      _sellerProducts = snapshot.docs
          .map((doc) => ProductModel.fromMap(doc.data()))
          .toList();
    } catch (e) {
      print('Error loading seller products: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<String?> uploadProductImage(File imageFile) async {
    try {
      final fileName = '${_uuid.v4()}.jpg';
      final ref = _storage.ref().child('products').child(fileName);
      
      await ref.putFile(imageFile);
      return await ref.getDownloadURL();
    } catch (e) {
      print('Error uploading image: $e');
      return null;
    }
  }

  Future<bool> addProduct({
    required String sellerId,
    required String name,
    required String description,
    required double price,
    required int quantity,
    required File imageFile,
    String category = 'flowers',
  }) async {
    try {
      _isLoading = true;
      notifyListeners();

      // Upload image
      final imageUrl = await uploadProductImage(imageFile);
      if (imageUrl == null) return false;

      // Create product
      final productId = _uuid.v4();
      final product = ProductModel(
        id: productId,
        sellerId: sellerId,
        name: name,
        description: description,
        price: price,
        quantity: quantity,
        imageUrl: imageUrl,
        category: category,
        createdAt: DateTime.now(),
      );

      await _firestore.collection('products').doc(productId).set(product.toMap());
      
      // Add to local list if it's the current seller
      _sellerProducts.insert(0, product);
      _products.insert(0, product);
      
      return true;
    } catch (e) {
      print('Error adding product: $e');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updateProduct({
    required String productId,
    String? name,
    String? description,
    double? price,
    int? quantity,
    File? imageFile,
    String? category,
    bool? isActive,
  }) async {
    try {
      _isLoading = true;
      notifyListeners();

      final productIndex = _products.indexWhere((p) => p.id == productId);
      if (productIndex == -1) return false;

      final currentProduct = _products[productIndex];
      String? imageUrl = currentProduct.imageUrl;

      // Upload new image if provided
      if (imageFile != null) {
        imageUrl = await uploadProductImage(imageFile);
        if (imageUrl == null) return false;
      }

      final updatedProduct = currentProduct.copyWith(
        name: name ?? currentProduct.name,
        description: description ?? currentProduct.description,
        price: price ?? currentProduct.price,
        quantity: quantity ?? currentProduct.quantity,
        imageUrl: imageUrl,
        category: category ?? currentProduct.category,
        isActive: isActive ?? currentProduct.isActive,
      );

      await _firestore.collection('products').doc(productId).update(updatedProduct.toMap());
      
      // Update local lists
      _products[productIndex] = updatedProduct;
      final sellerIndex = _sellerProducts.indexWhere((p) => p.id == productId);
      if (sellerIndex != -1) {
        _sellerProducts[sellerIndex] = updatedProduct;
      }
      
      return true;
    } catch (e) {
      print('Error updating product: $e');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> deleteProduct(String productId) async {
    try {
      _isLoading = true;
      notifyListeners();

      await _firestore.collection('products').doc(productId).update({
        'isActive': false,
      });
      
      // Remove from local lists
      _products.removeWhere((p) => p.id == productId);
      _sellerProducts.removeWhere((p) => p.id == productId);
      
      return true;
    } catch (e) {
      print('Error deleting product: $e');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  ProductModel? getProductById(String productId) {
    try {
      return _products.firstWhere((product) => product.id == productId);
    } catch (e) {
      return null;
    }
  }

  List<ProductModel> getProductsByCategory(String category) {
    return _products.where((product) => product.category == category).toList();
  }

  List<ProductModel> getProductsByPriceRange(double minPrice, double maxPrice) {
    return _products.where((product) => 
        product.price >= minPrice && product.price <= maxPrice).toList();
  }
}