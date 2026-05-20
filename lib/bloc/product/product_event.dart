import 'package:equatable/equatable.dart';
import '../../models/product.dart';

abstract class ProductEvent extends Equatable {
  const ProductEvent();
  
  @override
  List<Object?> get props => [];
}

class LoadProductsEvent extends ProductEvent {
  const LoadProductsEvent();
}

class UpdateProductStatusEvent extends ProductEvent {
  final String productId;
  final ProductStatus status;
  final String? occupiedBy;
  final String? occupiedById;
  
  const UpdateProductStatusEvent({
    required this.productId,
    required this.status,
    this.occupiedBy,
    this.occupiedById,
  });
  
  @override
  List<Object?> get props => [productId, status, occupiedBy, occupiedById];
}

class AddProductEvent extends ProductEvent {
  final Product product;
  
  const AddProductEvent(this.product);
  
  @override
  List<Object?> get props => [product];
}