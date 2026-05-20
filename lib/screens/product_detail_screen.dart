import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/product.dart';
import '../bloc/auth/auth_bloc.dart';
import '../bloc/auth/auth_state.dart';
import '../bloc/product/product_bloc.dart';
import '../bloc/product/product_event.dart';
import '../widgets/qr_code_widget.dart';
import '../utils/qr_utils.dart';

class ProductDetailScreen extends StatefulWidget {
  final Product product;
  
  const ProductDetailScreen({super.key, required this.product});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  bool _showQRCode = false;

  void _updateStatus(
    ProductStatus status, {
    String? occupiedBy,
    String? occupiedById,
  }) {
    final authState = context.read<AuthBloc>().state;
    final user = authState is AuthAuthenticated ? authState.user : null;
    
    context.read<ProductBloc>().add(
      UpdateProductStatusEvent(
        productId: widget.product.id,
        status: status,
        occupiedBy: occupiedBy ?? user?.name,
        occupiedById: occupiedById ?? user?.id,
      ),
    );
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          status == ProductStatus.free 
              ? 'Товар освобожден' 
              : 'Товар занят',
        ),
        backgroundColor: status == ProductStatus.free ? Colors.green : const Color(0xFFF9A825),
      ),
    );
    
    Navigator.pop(context);
  } 

  void _showOccupancyDialog() {
    final controller = TextEditingController();
    
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Занять товар'),
          content: TextField(
            controller: controller,
            decoration: const InputDecoration(
              hintText: 'Имя сотрудника',
              border: OutlineInputBorder(),
            ),
            autofocus: true,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Отмена'),
            ),
            ElevatedButton(
              onPressed: () {
                if (controller.text.trim().isNotEmpty) {
                  final authState = context.read<AuthBloc>().state;
                  final user = authState is AuthAuthenticated ? authState.user : null;
                  
                  Navigator.of(context).pop();
                  _updateStatus(
                    ProductStatus.occupied,
                    occupiedBy: controller.text.trim(),
                    occupiedById: user?.id,
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Введите имя сотрудника'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              },
              child: const Text('Занять'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildProductImage() {
    // Если путь к изображению пустой
    if (widget.product.imageUrl.isEmpty) {
      return Container(
        height: 250,
        color: Colors.grey.shade200,
        child: Center(
          child: Icon(
            Icons.image_not_supported,
            size: 80,
            color: Colors.grey.shade400,
          ),
        ),
      );
    }
    
    // Проверяем, существует ли локальный файл
    final file = File(widget.product.imageUrl);
    if (file.existsSync()) {
      return Container(
        height: 250,
        color: Colors.grey.shade200,
        child: Image.file(
          file,
          fit: BoxFit.cover,
          width: double.infinity,
          errorBuilder: (context, error, stackTrace) {
            return Center(
              child: Icon(
                Icons.broken_image,
                size: 80,
                color: Colors.grey.shade400,
              ),
            );
          },
        ),
      );
    }
    
    // Если это URL (начинается с http или https)
    if (widget.product.imageUrl.startsWith('http://') || 
        widget.product.imageUrl.startsWith('https://')) {
      return Container(
        height: 250,
        color: Colors.grey.shade200,
        child: Image.network(
          widget.product.imageUrl,
          fit: BoxFit.cover,
          width: double.infinity,
          errorBuilder: (context, error, stackTrace) {
            return Center(
              child: Icon(
                Icons.broken_image,
                size: 80,
                color: Colors.grey.shade400,
              ),
            );
          },
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return Center(
              child: CircularProgressIndicator(
                value: loadingProgress.expectedTotalBytes != null
                    ? loadingProgress.cumulativeBytesLoaded / 
                      loadingProgress.expectedTotalBytes!
                    : null,
                color: const Color(0xFFF9A825),
              ),
            );
          },
        ),
      );
    }
    
    // Если ничего не подошло - показываем заглушку
    return Container(
      height: 250,
      color: Colors.grey.shade200,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.image_not_supported,
              size: 60,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 8),
            Text(
              'Изображение недоступно',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.product.name),
        actions: [
          IconButton(
            icon: Icon(_showQRCode ? Icons.qr_code : Icons.qr_code_outlined),
            onPressed: () {
              setState(() {
                _showQRCode = !_showQRCode;
              });
            },
            tooltip: 'QR-код',
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Изображение товара
            _buildProductImage(),
            
            // Информация о товаре
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Название
                  Text(
                    widget.product.name,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  
                  // Статус
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: widget.product.statusColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: widget.product.statusColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          widget.product.statusText,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: widget.product.statusColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  // Дата взятия
                  if (widget.product.takenAt != null) ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(
                          Icons.access_time,
                          size: 16,
                          color: Colors.grey.shade600,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Взято: ${widget.product.takenAtFormatted}',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ],
                  
                  const SizedBox(height: 20),
                  const Divider(),
                  const SizedBox(height: 16),
                  
                  // Описание
                  const Text(
                    'Описание',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    widget.product.description,
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey.shade700,
                      height: 1.5,
                    ),
                  ),
                  
                  // Информация о занятости
                  if (widget.product.isOccupied) ...[
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.orange.shade50,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: Colors.orange.shade200,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.person,
                            color: Colors.orange.shade700,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Занято',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  widget.product.occupiedBy ?? 'Неизвестно',
                                  style: const TextStyle(
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  
                  const SizedBox(height: 32),
                  
                  // Кнопки действий
                  if (widget.product.isFree)
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _showOccupancyDialog,
                        icon: const Icon(Icons.download_done),
                        label: const Text('Занять товар'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFF9A825),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                      ),
                    )
                  else
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          _updateStatus(ProductStatus.free);
                        },
                        icon: const Icon(Icons.undo),
                        label: const Text('Освободить товар'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.grey,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            
            // QR-код секция
            if (_showQRCode) ...[
              Container(
                color: Colors.grey.shade50,
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    const Divider(),
                    const SizedBox(height: 16),
                    const Text(
                      'QR-код товара',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Отсканируйте для быстрого доступа к информации о товаре',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    Center(
                      child: QRCodeWidget(
                        data: QrUtils.fromProduct(widget.product),
                        size: 180,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextButton.icon(
                      onPressed: () {
                        setState(() {
                          _showQRCode = false;
                        });
                      },
                      icon: const Icon(Icons.visibility_off),
                      label: const Text('Скрыть QR-код'),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
