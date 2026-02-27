import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/product_model.dart';

class StoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ADMIN: Add a new product to the store
  Future<void> addProduct(ProductModel product) async {
    try {
      await _db.collection('products').doc(product.id).set(product.toMap());
    } catch (e) {
      rethrow;
    }
  }

  // CUSTOMER: View all available products
  Stream<List<ProductModel>> getProducts() {
    return _db
        .collection('products')
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ProductModel.fromMap(doc.data(), doc.id))
            .toList());
  }

  // ADMIN: Update existing product details (e.g., stock or price)
  Future<void> updateProduct(String productId, Map<String, dynamic> data) async {
    await _db.collection('products').doc(productId).update(data);
  }

  // ADMIN: Remove a product from the store
  Future<void> deleteProduct(String productId) async {
    await _db.collection('products').doc(productId).delete();
  }
}
