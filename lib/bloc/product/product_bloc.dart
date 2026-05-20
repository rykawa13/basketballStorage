import 'package:flutter_bloc/flutter_bloc.dart';
import 'product_event.dart';
import 'product_state.dart';
import '../../repositories/product_repository.dart';
import '../../models/product.dart';  // Добавлен импорт для ProductStatus

class ProductBloc extends Bloc<ProductEvent, ProductState> {
  final ProductRepository productRepository;

  ProductBloc({required this.productRepository}) : super(ProductInitial()) {
    on<LoadProductsEvent>(_onLoadProducts);
    on<UpdateProductStatusEvent>(_onUpdateProductStatus);
    on<AddProductEvent>(_onAddProduct);
  }

  Future<void> _onLoadProducts(
    LoadProductsEvent event,
    Emitter<ProductState> emit,
  ) async {
    emit(ProductLoading());
    try {
      final products = await productRepository.getProducts();
      emit(ProductLoaded(products));
    } catch (e) {
      emit(ProductError('Ошибка загрузки товаров: $e'));
    }
  }

  Future<void> _onUpdateProductStatus(
    UpdateProductStatusEvent event,
    Emitter<ProductState> emit,
  ) async {
    try {
      await productRepository.updateProductStatus(
        event.productId,
        event.status,
        occupiedBy: event.occupiedBy,
        occupiedById: event.occupiedById,
      );

      // Логируем действие
      await productRepository.logAction(
        productId: event.productId,
        userId: event.occupiedById ?? 'system',
        userName: event.occupiedBy ?? 'Система',
        action: event.status == ProductStatus.free ? 'return' : 'take',
      );

      final products = await productRepository.getProducts();
      emit(ProductLoaded(products));
    } catch (e) {
      emit(ProductError('Ошибка обновления статуса: $e'));
    }
  }

  Future<void> _onAddProduct(
    AddProductEvent event,
    Emitter<ProductState> emit,
  ) async {
    try {
      await productRepository.addProduct(event.product);
      final products = await productRepository.getProducts();
      emit(ProductLoaded(products));
    } catch (e) {
      emit(ProductError('Ошибка добавления товара: $e'));
    }
  }
}