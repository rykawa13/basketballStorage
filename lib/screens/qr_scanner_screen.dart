import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../models/qr_product_data.dart';
import '../utils/qr_utils.dart';

class QRScannerScreen extends StatefulWidget {
  const QRScannerScreen({super.key});

  @override
  State<QRScannerScreen> createState() => _QRScannerScreenState();
}

class _QRScannerScreenState extends State<QRScannerScreen> {
  MobileScannerController? cameraController;
  bool _isProcessing = false;
  bool _hasCamera = true;
  String? _errorMessage;
  QRProductData? _scannedData;
  bool _showResult = false;

  @override
  void initState() {
    super.initState();
    _initializeCamera();
  }

  void _initializeCamera() {
    try {
      cameraController = MobileScannerController();
      setState(() {
        _hasCamera = true;
        _errorMessage = null;
      });
    } catch (e) {
      setState(() {
        _hasCamera = false;
        _errorMessage = 'Камера недоступна. Проверьте разрешения.';
      });
    }
  }

  @override
  void dispose() {
    cameraController?.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    if (_isProcessing || _showResult) return;

    final barcode = capture.barcodes.firstOrNull;
    if (barcode?.rawValue == null) return;

    setState(() {
      _isProcessing = true;
    });

    if (!QrUtils.isValidQRData(barcode!.rawValue!)) {
      setState(() {
        _isProcessing = false;
        _errorMessage = 'QR-код не содержит данных о товаре';
      });
      
      Future.delayed(const Duration(seconds: 3), () {
        if (mounted) {
          setState(() {
            _errorMessage = null;
          });
        }
      });
      return;
    }

    final qrData = QRProductData.fromJsonString(barcode.rawValue!);
    
    if (qrData == null) {
      setState(() {
        _isProcessing = false;
        _errorMessage = 'Не удалось распознать данные товара';
      });
      
      Future.delayed(const Duration(seconds: 3), () {
        if (mounted) {
          setState(() {
            _errorMessage = null;
          });
        }
      });
      return;
    }

    setState(() {
      _scannedData = qrData;
      _showResult = true;
      _isProcessing = false;
    });
  }

  void _scanAgain() {
    setState(() {
      _showResult = false;
      _scannedData = null;
      _errorMessage = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_showResult ? 'Информация о товаре' : 'Сканировать QR-код'),
        actions: [
          if (!_showResult && _hasCamera)
            IconButton(
              icon: const Icon(Icons.flash_on),
              onPressed: () => cameraController?.toggleTorch(),
              tooltip: 'Вспышка',
            ),
          if (_showResult)
            IconButton(
              icon: const Icon(Icons.qr_code_scanner),
              onPressed: _scanAgain,
              tooltip: 'Сканировать еще',
            ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_showResult && _scannedData != null) {
      return _buildScanResult();
    }

    if (!_hasCamera) {
      return _buildErrorState(
        Icons.no_photography,
        'Камера недоступна',
        _errorMessage ?? 'Не удалось получить доступ к камере устройства.',
      );
    }

    return _buildScanner();
  }

  Widget _buildScanner() {
    return Stack(
      children: [
        if (cameraController != null)
          MobileScanner(
            controller: cameraController!,
            onDetect: _onDetect,
          ),
        // Рамка сканирования
        Center(
          child: Container(
            width: 250,
            height: 250,
            decoration: BoxDecoration(
              border: Border.all(
                color: _errorMessage != null ? Colors.red : const Color(0xFFF9A825),
                width: 2,
              ),
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        // Индикатор загрузки
        if (_isProcessing)
          const Center(
            child: CircularProgressIndicator(),
          ),
        // Сообщение об ошибке
        if (_errorMessage != null)
          Positioned(
            bottom: 100,
            left: 20,
            right: 20,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.red.shade100,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.red.shade800,
                  fontSize: 14,
                ),
              ),
            ),
          ),
        // Подсказка внизу
        Positioned(
          bottom: 50,
          left: 0,
          right: 0,
          child: Text(
            _errorMessage == null 
              ? 'Наведите камеру на QR-код товара'
              : 'Попробуйте другой QR-код',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white.withOpacity(0.8),
              fontSize: 16,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildScanResult() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Icon(
                    Icons.qr_code,
                    size: 64,
                    color: const Color(0xFFF9A825),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'QR-код распознан',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          
          // Информация о товаре
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Информация о товаре:',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 20),
                  
                  _buildInfoRow('ID', _scannedData!.id),
                  const Divider(height: 24),
                  
                  _buildInfoRow('Название', _scannedData!.name),
                  const Divider(height: 24),
                  
                  _buildInfoRow('Описание', _scannedData!.description),
                  const Divider(height: 24),
                  
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(
                        width: 100,
                        child: Text(
                          'Статус:',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: _scannedData!.isFree
                                ? Colors.green.shade50
                                : Colors.red.shade50,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: _scannedData!.isFree
                                  ? Colors.green.shade200
                                  : Colors.red.shade200,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: _scannedData!.isFree
                                      ? Colors.green
                                      : Colors.red,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                _scannedData!.isFree
                                    ? 'Свободен'
                                    : 'Занят${_scannedData!.occupiedBy != null ? " (${_scannedData!.occupiedBy})" : ""}',
                                style: TextStyle(
                                  color: _scannedData!.isFree
                                      ? Colors.green.shade700
                                      : Colors.red.shade700,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          
          const SizedBox(height: 32),
          
          // Кнопки действий
          ElevatedButton.icon(
            onPressed: _scanAgain,
            icon: const Icon(Icons.qr_code_scanner),
            label: const Text('Сканировать другой QR-код'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFF9A825),
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
          ),
          
          const SizedBox(height: 12),
          
          OutlinedButton.icon(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.arrow_back),
            label: const Text('Вернуться в каталог'),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 100,
          child: Text(
            '$label:',
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 14,
              color: Colors.black87,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              color: Colors.black87,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildErrorState(IconData icon, String title, String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 80,
              color: Colors.red.shade300,
            ),
            const SizedBox(height: 24),
            Text(
              title,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              message,
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey.shade600,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.arrow_back),
              label: const Text('Вернуться назад'),
            ),
          ],
        ),
      ),
    );
  }
}