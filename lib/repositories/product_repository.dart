import '../models/product.dart';
import '../database/database_helper.dart';

class ProductRepository {
  final DatabaseHelper databaseHelper;

  ProductRepository({required this.databaseHelper});

  Future<List<Product>> getProducts() async {
    return await databaseHelper.getAllProducts();
  }

  Future<Product?> getProductById(String id) async {
    return await databaseHelper.getProductById(id);
  }

  Future<void> updateProductStatus(
    String id, 
    ProductStatus status, 
    {String? occupiedBy, String? occupiedById}
  ) async {
    await databaseHelper.updateProductStatus(
      productId: id,
      status: status == ProductStatus.free ? 'free' : 'occupied',
      occupiedBy: status == ProductStatus.free ? null : occupiedBy,
      occupiedById: status == ProductStatus.free ? null : occupiedById,
      takenAt: status == ProductStatus.free ? null : DateTime.now(),
    );
  }

  Future<void> addProduct(Product product) async {
    await databaseHelper.insertProduct(product);
  }

  Future<void> logAction({
    required String productId,
    required String userId,
    required String userName,
    required String action,
  }) async {
    await databaseHelper.logAction(
      productId: productId,
      userId: userId,
      userName: userName,
      action: action,
    );
  }

  Future<List<Map<String, dynamic>>> getActionLog() async {
    return await databaseHelper.getActionLog();
  }
}