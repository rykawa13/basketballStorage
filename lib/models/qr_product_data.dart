import 'dart:convert';
import 'package:equatable/equatable.dart';
import 'product.dart'; 

class QRProductData extends Equatable {
  final String id;
  final String name;
  final String description;
  final String? occupiedBy;

  const QRProductData({
    required this.id,
    required this.name,
    required this.description,
    this.occupiedBy,
  });

  bool get isFree => occupiedBy == null;
  bool get isOccupied => occupiedBy != null;

  String toJsonString() {
    final Map<String, dynamic> data = {
      'id': id,
      'name': name,
      'description': description,
      'occupiedBy': occupiedBy,
    };
    return jsonEncode(data);
  }

  static QRProductData? fromJsonString(String jsonString) {
    try {
      final Map<String, dynamic> data = jsonDecode(jsonString);
      return QRProductData(
        id: data['id'] as String,
        name: data['name'] as String,
        description: data['description'] as String,
        occupiedBy: data['occupiedBy'] as String?,
      );
    } catch (e) {
      return null;
    }
  }

  static QRProductData fromMap(Map<String, dynamic> map) {
    return QRProductData(
      id: map['id'] as String,
      name: map['name'] as String,
      description: map['description'] as String,
      occupiedBy: map['occupiedBy'] as String?,
    );
  }

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'description': description,
    'occupiedBy': occupiedBy,
  };

  static QRProductData fromProduct(Product product) {
    return QRProductData(
      id: product.id,
      name: product.name,
      description: product.description,
      occupiedBy: product.occupiedBy,
    );
  }

  @override
  List<Object?> get props => [id, name, description, occupiedBy];
}