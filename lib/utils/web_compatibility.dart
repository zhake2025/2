// Web兼容性工具类
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'dart:convert';
import 'dart:typed_data';
import 'dart:async';

// 条件导入，只在Web平台导入
import 'dart:html' as html show 
  window, document, FileUploadInputElement, FileReader, 
  Blob, Url, AnchorElement, TextAreaElement, File;
import 'package:js/js.dart';

class WebCompatibility {
  static bool get isWeb => kIsWeb;
  
  // 检查是否为移动端浏览器
  static bool get isMobile {
    if (!kIsWeb) return false;
    final userAgent = html.window.navigator.userAgent.toLowerCase();
    return userAgent.contains('mobile') || 
           userAgent.contains('android') || 
           userAgent.contains('iphone') || 
           userAgent.contains('ipad');
  }
  
  // 检查是否为PWA模式
  static bool get isPWA {
    if (!kIsWeb) return false;
    return html.window.navigator.standalone == true || 
           html.window.matchMedia('(display-mode: standalone)').matches;
  }
  
  // 检查是否支持文件系统访问API
  static bool get supportsFileSystemAccess {
    if (!kIsWeb) return false;
    try {
      return html.window.navigator.userAgent.contains('Chrome');
    } catch (e) {
      return false;
    }
  }
  
  // 检查是否支持Web Share API
  static bool get supportsWebShare {
    if (!kIsWeb) return false;
    try {
      return _hasProperty('navigator.share');
    } catch (e) {
      return false;
    }
  }
  
  // 检查是否支持剪贴板API
  static bool get supportsClipboard {
    if (!kIsWeb) return false;
    try {
      return _hasProperty('navigator.clipboard');
    } catch (e) {
      return false;
    }
  }
  
  // 检查是否支持通知API
  static bool get supportsNotifications {
    if (!kIsWeb) return false;
    try {
      return _hasProperty('Notification');
    } catch (e) {
      return false;
    }
  }
  
  // 检查是否支持相机API
  static bool get supportsCamera {
    if (!kIsWeb) return false;
    try {
      return _hasProperty('navigator.mediaDevices.getUserMedia');
    } catch (e) {
      return false;
    }
  }
  
  // 辅助方法：检查JS属性是否存在
  static bool _hasProperty(String path) {
    try {
      final parts = path.split('.');
      dynamic obj = html.window;
      for (final part in parts) {
        if (obj == null) return false;
        obj = _getProperty(obj, part);
      }
      return obj != null;
    } catch (e) {
      return false;
    }
  }
  
  static dynamic _getProperty(dynamic obj, String prop) {
    try {
      return js.context.callMethod('eval', ['($obj).$prop']);
    } catch (e) {
      return null;
    }
  }
  
  // Web端文件选择
  static Future<List<html.File>?> pickFiles({
    bool multiple = false,
    String? accept,
  }) async {
    if (!kIsWeb) return null;
    
    final input = html.FileUploadInputElement();
    input.multiple = multiple;
    if (accept != null) {
      input.accept = accept;
    }
    
    final completer = Completer<List<html.File>?>();
    
    input.onChange.listen((event) {
      final files = input.files;
      if (files != null && files.isNotEmpty) {
        completer.complete(files);
      } else {
        completer.complete(null);
      }
    });
    
    input.click();
    return completer.future;
  }
  
  // Web端图片选择
  static Future<html.File?> pickImage() async {
    final files = await pickFiles(
      accept: 'image/*',
      multiple: false,
    );
    return files?.isNotEmpty == true ? files!.first : null;
  }
  
  // Web端文件读取
  static Future<Uint8List> readFileAsBytes(html.File file) async {
    final reader = html.FileReader();
    final completer = Completer<Uint8List>();
    
    reader.onLoad.listen((event) {
      final result = reader.result as List<int>;
      completer.complete(Uint8List.fromList(result));
    });
    
    reader.onError.listen((event) {
      completer.completeError('Failed to read file');
    });
    
    reader.readAsArrayBuffer(file);
    return completer.future;
  }
  
  // Web端文件下载
  static void downloadFile(Uint8List bytes, String filename, {String? mimeType}) {
    if (!kIsWeb) return;
    
    final blob = html.Blob([bytes], mimeType ?? 'application/octet-stream');
    final url = html.Url.createObjectUrlFromBlob(blob);
    
    final anchor = html.AnchorElement()
      ..href = url
      ..download = filename
      ..style.display = 'none';
    
    html.document.body!.children.add(anchor);
    anchor.click();
    html.document.body!.children.remove(anchor);
    html.Url.revokeObjectUrl(url);
  }
  
  // Web端分享
  static Future<bool> share({
    required String text,
    String? title,
    String? url,
  }) async {
    if (!kIsWeb) return false;
    
    if (supportsWebShare) {
      try {
        await _callMethod('navigator.share', {
          'title': title ?? 'Kelivo',
          'text': text,
          'url': url ?? html.window.location.href,
        });
        return true;
      } catch (e) {
        print('Web Share API failed: $e');
      }
    }
    
    // 降级到剪贴板
    return await copyToClipboard(text);
  }
  
  // 复制到剪贴板
  static Future<bool> copyToClipboard(String text) async {
    if (!kIsWeb) return false;
    
    if (supportsClipboard) {
      try {
        await _callMethod('navigator.clipboard.writeText', text);
        return true;
      } catch (e) {
        print('Clipboard API failed: $e');
      }
    }
    
    // 降级方案
    try {
      final textarea = html.TextAreaElement();
      textarea.value = text;
      textarea.style.position = 'fixed';
      textarea.style.opacity = '0';
      html.document.body!.children.add(textarea);
      textarea.select();
      final success = html.document.execCommand('copy');
      html.document.body!.children.remove(textarea);
      return success;
    } catch (e) {
      print('Fallback copy failed: $e');
      return false;
    }
  }
  
  // 辅助方法：调用JS方法
  static Future<dynamic> _callMethod(String method, [dynamic args]) async {
    try {
      final result = js.context.callMethod('eval', [
        args != null 
          ? '($method)(${jsonEncode(args)})'
          : '($method)()'
      ]);
      return result;
    } catch (e) {
      throw Exception('Failed to call $method: $e');
    }
  }
  
  // 请求通知权限
  static Future<bool> requestNotificationPermission() async {
    if (!kIsWeb || !supportsNotifications) return false;
    
    try {
      final permission = await _callMethod('Notification.requestPermission');
      return permission == 'granted';
    } catch (e) {
      print('Notification permission request failed: $e');
      return false;
    }
  }
  
  // 显示通知
  static void showNotification({
    required String title,
    String? body,
    String? icon,
  }) {
    if (!kIsWeb || !supportsNotifications) return;
    
    try {
      _callMethod('eval', '''
        if (Notification.permission === 'granted') {
          new Notification('$title', {
            body: '${body ?? ''}',
            icon: '${icon ?? '/icons/Icon-192.png'}'
          });
        }
      ''');
    } catch (e) {
      print('Show notification failed: $e');
    }
  }
  
  // 振动反馈（如果支持）
  static void vibrate([List<int>? pattern]) {
    if (!kIsWeb) return;
    
    try {
      if (pattern != null) {
        _callMethod('navigator.vibrate', pattern);
      } else {
        _callMethod('navigator.vibrate', [200]);
      }
    } catch (e) {
      // 静默失败，振动不是关键功能
    }
  }
  
  // 获取设备信息
  static Map<String, String> getDeviceInfo() {
    if (!kIsWeb) return {};
    
    final navigator = html.window.navigator;
    return {
      'userAgent': navigator.userAgent,
      'platform': navigator.platform ?? 'unknown',
      'language': navigator.language,
      'cookieEnabled': navigator.cookieEnabled.toString(),
      'onLine': navigator.onLine.toString(),
      'hardwareConcurrency': navigator.hardwareConcurrency.toString(),
    };
  }
  
  // 全屏API
  static Future<void> requestFullscreen() async {
    if (!kIsWeb) return;
    
    try {
      await html.document.documentElement?.requestFullscreen();
    } catch (e) {
      print('Fullscreen request failed: $e');
    }
  }
  
  static Future<void> exitFullscreen() async {
    if (!kIsWeb) return;
    
    try {
      await html.document.exitFullscreen();
    } catch (e) {
      print('Exit fullscreen failed: $e');
    }
  }
  
  // 检查网络状态
  static bool get isOnline {
    if (!kIsWeb) return true;
    return html.window.navigator.onLine;
  }
  
  // 监听网络状态变化
  static Stream<bool> get onNetworkChange {
    if (!kIsWeb) return Stream.value(true);
    
    final controller = StreamController<bool>();
    
    html.window.addEventListener('online', (event) {
      controller.add(true);
    });
    
    html.window.addEventListener('offline', (event) {
      controller.add(false);
    });
    
    return controller.stream;
  }
}

