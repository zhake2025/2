// Web端扫码服务适配器
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'dart:typed_data';
import 'dart:convert';
import 'dart:async';
import '../../utils/web_compatibility.dart';

class WebScannerService {
  static bool get isSupported {
    return kIsWeb && WebCompatibility.supportsCamera;
  }
  
  // 创建Web端二维码扫描器
  static Widget createScanner({
    required Function(String) onDetect,
    Function(String)? onError,
  }) {
    if (!kIsWeb) {
      return const Center(
        child: Text('Web扫码功能仅在Web平台可用'),
      );
    }
    
    return WebQRScanner(
      onDetect: onDetect,
      onError: onError,
    );
  }
  
  // 从图片文件扫描二维码
  static Future<String?> scanFromImage(Uint8List imageBytes) async {
    if (!kIsWeb) return null;
    
    try {
      // 使用Web API扫描图片中的二维码
      final result = await _scanImageWithWebAPI(imageBytes);
      return result;
    } catch (e) {
      print('Failed to scan QR code from image: $e');
      return null;
    }
  }
  
  static Future<String?> _scanImageWithWebAPI(Uint8List imageBytes) async {
    // 这里可以集成Web端的二维码识别库
    // 比如使用 qr-scanner 或 jsQR
    try {
      // 创建图片元素
      final base64 = base64Encode(imageBytes);
      final dataUrl = 'data:image/png;base64,$base64';
      
      // 调用JS二维码识别库
      final result = await _callQRScanner(dataUrl);
      return result;
    } catch (e) {
      throw Exception('QR scan failed: $e');
    }
  }
  
  static Future<String?> _callQRScanner(String imageDataUrl) async {
    // 这里需要在index.html中引入二维码识别库
    // 然后通过JS互操作调用
    try {
      final result = await WebCompatibility._callMethod('scanQRCode', imageDataUrl);
      return result?.toString();
    } catch (e) {
      return null;
    }
  }
}

class WebQRScanner extends StatefulWidget {
  final Function(String) onDetect;
  final Function(String)? onError;
  
  const WebQRScanner({
    super.key,
    required this.onDetect,
    this.onError,
  });
  
  @override
  State<WebQRScanner> createState() => _WebQRScannerState();
}

class _WebQRScannerState extends State<WebQRScanner> {
  bool _isScanning = false;
  String? _error;
  
  @override
  void initState() {
    super.initState();
    _startScanning();
  }
  
  Future<void> _startScanning() async {
    if (!WebCompatibility.supportsCamera) {
      setState(() {
        _error = '您的浏览器不支持相机访问';
      });
      widget.onError?.call(_error!);
      return;
    }
    
    setState(() {
      _isScanning = true;
      _error = null;
    });
    
    try {
      // 请求相机权限并开始扫描
      await _requestCameraAndScan();
    } catch (e) {
      setState(() {
        _error = '相机访问失败: $e';
        _isScanning = false;
      });
      widget.onError?.call(_error!);
    }
  }
  
  Future<void> _requestCameraAndScan() async {
    try {
      // 这里需要实现Web端的相机访问和二维码识别
      // 可以使用 getUserMedia API 获取相机流
      // 然后使用 Canvas 和二维码识别库进行实时扫描
      
      await WebCompatibility._callMethod('startQRScanning', {
        'onDetect': 'handleQRDetect',
        'onError': 'handleQRError',
      });
      
    } catch (e) {
      throw Exception('Failed to start camera: $e');
    }
  }
  
  @override
  Widget build(BuildContext context) {
    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.red,
            ),
            const SizedBox(height: 16),
            Text(
              _error!,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.red),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _startScanning,
              child: const Text('重试'),
            ),
          ],
        ),
      );
    }
    
    if (_isScanning) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('正在启动相机...'),
          ],
        ),
      );
    }
    
    // 这里应该显示相机预览和扫描界面
    return Container(
      width: double.infinity,
      height: double.infinity,
      color: Colors.black,
      child: Stack(
        children: [
          // 相机预览区域
          const Center(
            child: Text(
              '相机预览区域\n(需要集成Web相机API)',
              style: TextStyle(color: Colors.white),
              textAlign: TextAlign.center,
            ),
          ),
          
          // 扫描框
          Center(
            child: Container(
              width: 250,
              height: 250,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.white, width: 2),
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          
          // 提示文字
          const Positioned(
            bottom: 100,
            left: 0,
            right: 0,
            child: Text(
              '将二维码放入扫描框内',
              style: TextStyle(color: Colors.white, fontSize: 16),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
  
  @override
  void dispose() {
    // 停止相机扫描
    if (_isScanning) {
      WebCompatibility._callMethod('stopQRScanning').catchError((e) {
        print('Failed to stop QR scanning: $e');
      });
    }
    super.dispose();
  }
}