import '../models/qr_product_data.dart';
import '../models/product.dart';

class QrUtils {
  static QRProductData fromProduct(Product product) {
    return QRProductData(
      id: product.id,
      name: product.name,
      description: product.description,
      occupiedBy: product.occupiedBy,
    );
  }

  static bool isValidQRData(String data) {
    try {
      final qrData = QRProductData.fromJsonString(data);
      return qrData != null && qrData.id.isNotEmpty;
    } catch (e) {
      return false;
    }
  }

  static String formatQRInfo(QRProductData data) {
    return '''
Товар: ${data.name}
ID: ${data.id}
Описание: ${data.description}
Статус: ${data.occupiedBy != null ? 'Занят (${data.occupiedBy})' : 'Свободен'}
''';
  }
}