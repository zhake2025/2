// Web端文件服务适配器
import 'package:flutter/foundation.dart';
import 'dart:typed_data';
import 'dart:convert';
import '../../utils/web_compatibility.dart';

// 条件导入
import 'dart:html' as html show File, window;

class WebFileService {
  static const String _storagePrefix = 'kelivo_files_';
  
  // 选择文件
  static Future<WebFileResult?> pickFile({
    List<String>? allowedExtensions,
    bool allowMultiple = false,
  }) async {
    if (!kIsWeb) return null;
    
    String? accept;
    if (allowedExtensions != null) {
      accept = allowedExtensions.map((ext) => '.$ext').join(',');
    }
    
    final files = await WebCompatibility.pickFiles(
      multiple: allowMultiple,
      accept: accept,
    );
    
    if (files == null || files.isEmpty) return null;
    
    final file = files.first;
    final bytes = await WebCompatibility.readFileAsBytes(file);
    
    return WebFileResult(
      name: file.name,
      bytes: bytes,
      size: file.size,
      type: file.type,
    );
  }
  
  // 选择图片
  static Future<WebFileResult?> pickImage() async {
    if (!kIsWeb) return null;
    
    final file = await WebCompatibility.pickImage();
    if (file == null) return null;
    
    final bytes = await WebCompatibility.readFileAsBytes(file);
    
    return WebFileResult(
      name: file.name,
      bytes: bytes,
      size: file.size,
      type: file.type,
    );
  }
  
  // 保存文件到本地存储
  static Future<String> saveToLocalStorage(String filename, Uint8List bytes) async {
    final key = '$_storagePrefix$filename';
    final base64 = base64Encode(bytes);
    
    try {
      html.window.localStorage[key] = base64;
      return key;
    } catch (e) {
      throw Exception('Failed to save file to local storage: $e');
    }
  }
  
  // 从本地存储读取文件
  static Future<Uint8List?> loadFromLocalStorage(String key) async {
    try {
      final base64 = html.window.localStorage[key];
      if (base64 == null) return null;
      
      return base64Decode(base64);
    } catch (e) {
      print('Failed to load file from local storage: $e');
      return null;
    }
  }
  
  // 删除本地存储的文件
  static Future<void> deleteFromLocalStorage(String key) async {
    try {
      html.window.localStorage.remove(key);
    } catch (e) {
      print('Failed to delete file from local storage: $e');
    }
  }
  
  // 下载文件
  static void downloadFile(Uint8List bytes, String filename, {String? mimeType}) {
    WebCompatibility.downloadFile(bytes, filename, mimeType: mimeType);
  }
  
  // 获取所有存储的文件
  static List<String> getStoredFileKeys() {
    final keys = <String>[];
    try {
      for (int i = 0; i < html.window.localStorage.length; i++) {
        final key = html.window.localStorage.keys.elementAt(i);
        if (key.startsWith(_storagePrefix)) {
          keys.add(key);
        }
      }
    } catch (e) {
      print('Failed to get stored file keys: $e');
    }
    return keys;
  }
  
  // 清理所有存储的文件
  static Future<void> clearAllStoredFiles() async {
    final keys = getStoredFileKeys();
    for (final key in keys) {
      await deleteFromLocalStorage(key);
    }
  }
  
  // 获取存储使用情况
  static Map<String, dynamic> getStorageInfo() {
    final keys = getStoredFileKeys();
    int totalSize = 0;
    
    for (final key in keys) {
      try {
        final base64 = html.window.localStorage[key];
        if (base64 != null) {
          totalSize += base64.length;
        }
      } catch (e) {
        // 忽略错误
      }
    }
    
    return {
      'fileCount': keys.length,
      'totalSize': totalSize,
      'totalSizeFormatted': _formatBytes(totalSize),
    };
  }
  
  static String _formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    if (bytes < 1024 * 1024 * 1024) return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
  }
}

class WebFileResult {
  final String name;
  final Uint8List bytes;
  final int size;
  final String type;
  
  const WebFileResult({
    required this.name,
    required this.bytes,
    required this.size,
    required this.type,
  });
  
  String get extension {
    final parts = name.split('.');
    return parts.length > 1 ? parts.last.toLowerCase() : '';
  }
  
  bool get isImage {
    return type.startsWith('image/') || 
           ['jpg', 'jpeg', 'png', 'gif', 'webp', 'svg'].contains(extension);
  }
  
  bool get isPdf {
    return type == 'application/pdf' || extension == 'pdf';
  }
  
  bool get isText {
    return type.startsWith('text/') || 
           ['txt', 'md', 'json', 'xml', 'csv'].contains(extension);
  }
}