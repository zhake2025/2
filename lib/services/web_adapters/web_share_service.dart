// Web端分享服务适配器
import 'package:flutter/foundation.dart';
import 'dart:convert';
import '../../utils/web_compatibility.dart';

class WebShareService {
  // 分享文本
  static Future<bool> shareText({
    required String text,
    String? subject,
    String? title,
  }) async {
    if (!kIsWeb) return false;
    
    return await WebCompatibility.share(
      text: text,
      title: title ?? subject,
    );
  }
  
  // 分享链接
  static Future<bool> shareUrl({
    required String url,
    String? title,
    String? text,
  }) async {
    if (!kIsWeb) return false;
    
    return await WebCompatibility.share(
      text: text ?? url,
      title: title,
      url: url,
    );
  }
  
  // 复制到剪贴板
  static Future<bool> copyToClipboard(String text) async {
    if (!kIsWeb) return false;
    
    return await WebCompatibility.copyToClipboard(text);
  }
  
  // 生成分享链接
  static String generateShareUrl({
    required String baseUrl,
    Map<String, String>? params,
  }) {
    if (params == null || params.isEmpty) {
      return baseUrl;
    }
    
    final uri = Uri.parse(baseUrl);
    final newParams = Map<String, String>.from(uri.queryParameters);
    newParams.addAll(params);
    
    return uri.replace(queryParameters: newParams).toString();
  }
  
  // 分享配置（生成二维码数据）
  static Map<String, dynamic> createShareableConfig({
    required String type,
    required Map<String, dynamic> data,
  }) {
    return {
      'version': '1.0',
      'type': type,
      'timestamp': DateTime.now().millisecondsSinceEpoch,
      'data': data,
    };
  }
  
  // 解析分享的配置
  static Map<String, dynamic>? parseSharedConfig(String jsonString) {
    try {
      final data = jsonDecode(jsonString) as Map<String, dynamic>;
      
      // 验证基本结构
      if (!data.containsKey('version') || 
          !data.containsKey('type') || 
          !data.containsKey('data')) {
        return null;
      }
      
      return data;
    } catch (e) {
      print('Failed to parse shared config: $e');
      return null;
    }
  }
  
  // 检查是否支持Web Share API
  static bool get isWebShareSupported {
    return WebCompatibility.supportsWebShare;
  }
  
  // 检查是否支持剪贴板API
  static bool get isClipboardSupported {
    return WebCompatibility.supportsClipboard;
  }
}