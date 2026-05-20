import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../models/qr_product_data.dart';

class QRCodeWidget extends StatelessWidget {
  final QRProductData data;
  final double size;

  const QRCodeWidget({
    super.key,
    required this.data,
    this.size = 200,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.2),
            spreadRadius: 2,
            blurRadius: 8,
          ),
        ],
      ),
      child: QrImageView(
        data: data.toJsonString(),
        version: QrVersions.auto,
        size: size,
        gapless: false,
        eyeStyle: const QrEyeStyle(
          color: Color(0xFFF9A825),
        ),
        dataModuleStyle: const QrDataModuleStyle(
          color: Color(0xFF333333),
        ),
      ),
    );
  }
}