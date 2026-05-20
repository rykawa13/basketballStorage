import 'package:flutter/material.dart';

enum ProductStatus { free, occupied }

class Product {
  final String id;
  final String name;
  final String description;
  final String imageUrl;
  final ProductStatus status;
  final String? occupiedBy;
  final String? occupiedById;
  final DateTime? takenAt;

  const Product({
    required this.id,
    required this.name,
    required this.description,
    required this.imageUrl,
    required this.status,
    this.occupiedBy,
    this.occupiedById,
    this.takenAt,
  });

  bool get isFree => status == ProductStatus.free;
  bool get isOccupied => status == ProductStatus.occupied;

  String get statusText => isFree ? 'Свободен' : 'Занят';
  
  Color get statusColor => isFree ? const Color(0xFF4CAF50) : const Color(0xFFF44336);

  String? get takenAtFormatted {
    if (takenAt == null) return null;
    return '${takenAt!.day.toString().padLeft(2, '0')}.${takenAt!.month.toString().padLeft(2, '0')}.${takenAt!.year} '
           '${takenAt!.hour.toString().padLeft(2, '0')}:${takenAt!.minute.toString().padLeft(2, '0')}';
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'imageUrl': imageUrl,
      'status': status.toString().split('.').last,
      'occupiedBy': occupiedBy,
      'occupiedById': occupiedById,
      'takenAt': takenAt?.toIso8601String(),
    };
  }

  factory Product.fromMap(Map<String, dynamic> map) {
    return Product(
      id: map['id'].toString(),
      name: map['name'],
      description: map['description'] ?? '',
      imageUrl: map['imageUrl'] ?? '',
      status: map['status'] == 'occupied' 
        ? ProductStatus.occupied 
        : ProductStatus.free,
      occupiedBy: map['occupiedBy'],
      occupiedById: map['occupiedById'],
      takenAt: map['takenAt'] != null ? DateTime.parse(map['takenAt']) : null,
    );
  }

  Product copyWith({
    String? id,
    String? name,
    String? description,
    String? imageUrl,
    ProductStatus? status,
    String? occupiedBy,
    String? occupiedById,
    DateTime? takenAt,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      imageUrl: imageUrl ?? this.imageUrl,
      status: status ?? this.status,
      occupiedBy: occupiedBy ?? this.occupiedBy,
      occupiedById: occupiedById ?? this.occupiedById,
      takenAt: takenAt ?? this.takenAt,
    );
  }
}