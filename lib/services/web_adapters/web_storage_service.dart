// Web端存储服务适配器
import 'package:flutter/foundation.dart';
import 'dart:convert';
import 'dart:typed_data';

// 条件导入
import 'dart:html' as html show window;
import 'dart:indexed_db' as idb;

class WebStorageService {
  static const String _dbName = 'kelivo_db';
  static const String _chatStore = 'chats';
  static const String _settingsStore = 'settings';
  static const String _filesStore = 'files';
  static const int _dbVersion = 1;
  
  static idb.Database? _database;
  
  // 初始化数据库
  static Future<void> initialize() async {
    if (!kIsWeb) return;
    
    try {
      _database = await idb.window.indexedDB!.open(
        _dbName,
        version: _dbVersion,
        onUpgradeNeeded: (idb.VersionChangeEvent event) {
          final db = event.target.result as idb.Database;
          
          // 创建聊天记录存储
          if (!db.objectStoreNames!.contains(_chatStore)) {
            final chatStore = db.createObjectStore(_chatStore, keyPath: 'id');
            chatStore.createIndex('timestamp', 'timestamp', unique: false);
          }
          
          // 创建设置存储
          if (!db.objectStoreNames!.contains(_settingsStore)) {
            db.createObjectStore(_settingsStore, keyPath: 'key');
          }
          
          // 创建文件存储
          if (!db.objectStoreNames!.contains(_filesStore)) {
            final fileStore = db.createObjectStore(_filesStore, keyPath: 'id');
            fileStore.createIndex('name', 'name', unique: false);
          }
        },
      );
    } catch (e) {
      print('Failed to initialize IndexedDB: $e');
      // 降级到localStorage
    }
  }
  
  // 保存聊天记录
  static Future<void> saveChatData(String id, Map<String, dynamic> data) async {
    if (!kIsWeb) return;
    
    if (_database != null) {
      try {
        final transaction = _database!.transaction(_chatStore, 'readwrite');
        final store = transaction.objectStore(_chatStore);
        
        final chatData = {
          'id': id,
          'data': data,
          'timestamp': DateTime.now().millisecondsSinceEpoch,
        };
        
        await store.put(chatData);
        await transaction.completed;
        return;
      } catch (e) {
        print('IndexedDB save failed, falling back to localStorage: $e');
      }
    }
    
    // 降级到localStorage
    try {
      final key = 'chat_$id';
      final jsonString = jsonEncode(data);
      html.window.localStorage[key] = jsonString;
    } catch (e) {
      print('Failed to save chat data: $e');
    }
  }
  
  // 加载聊天记录
  static Future<Map<String, dynamic>?> loadChatData(String id) async {
    if (!kIsWeb) return null;
    
    if (_database != null) {
      try {
        final transaction = _database!.transaction(_chatStore, 'readonly');
        final store = transaction.objectStore(_chatStore);
        final result = await store.getObject(id);
        
        if (result != null) {
          final chatData = result as Map<String, dynamic>;
          return chatData['data'] as Map<String, dynamic>?;
        }
      } catch (e) {
        print('IndexedDB load failed, falling back to localStorage: $e');
      }
    }
    
    // 降级到localStorage
    try {
      final key = 'chat_$id';
      final jsonString = html.window.localStorage[key];
      if (jsonString != null) {
        return jsonDecode(jsonString) as Map<String, dynamic>;
      }
    } catch (e) {
      print('Failed to load chat data: $e');
    }
    
    return null;
  }
  
  // 获取所有聊天记录ID
  static Future<List<String>> getAllChatIds() async {
    if (!kIsWeb) return [];
    
    if (_database != null) {
      try {
        final transaction = _database!.transaction(_chatStore, 'readonly');
        final store = transaction.objectStore(_chatStore);
        final keys = await store.getAllKeys();
        return keys.map((key) => key.toString()).toList();
      } catch (e) {
        print('IndexedDB getAllKeys failed, falling back to localStorage: $e');
      }
    }
    
    // 降级到localStorage
    final ids = <String>[];
    try {
      for (int i = 0; i < html.window.localStorage.length; i++) {
        final key = html.window.localStorage.keys.elementAt(i);
        if (key.startsWith('chat_')) {
          ids.add(key.substring(5)); // 移除 'chat_' 前缀
        }
      }
    } catch (e) {
      print('Failed to get chat IDs: $e');
    }
    
    return ids;
  }
  
  // 删除聊天记录
  static Future<void> deleteChatData(String id) async {
    if (!kIsWeb) return;
    
    if (_database != null) {
      try {
        final transaction = _database!.transaction(_chatStore, 'readwrite');
        final store = transaction.objectStore(_chatStore);
        await store.delete(id);
        await transaction.completed;
        return;
      } catch (e) {
        print('IndexedDB delete failed, falling back to localStorage: $e');
      }
    }
    
    // 降级到localStorage
    try {
      final key = 'chat_$id';
      html.window.localStorage.remove(key);
    } catch (e) {
      print('Failed to delete chat data: $e');
    }
  }
  
  // 保存设置
  static Future<void> saveSetting(String key, dynamic value) async {
    if (!kIsWeb) return;
    
    if (_database != null) {
      try {
        final transaction = _database!.transaction(_settingsStore, 'readwrite');
        final store = transaction.objectStore(_settingsStore);
        
        final settingData = {
          'key': key,
          'value': value,
          'timestamp': DateTime.now().millisecondsSinceEpoch,
        };
        
        await store.put(settingData);
        await transaction.completed;
        return;
      } catch (e) {
        print('IndexedDB save setting failed, falling back to localStorage: $e');
      }
    }
    
    // 降级到localStorage
    try {
      final settingKey = 'setting_$key';
      final jsonString = jsonEncode(value);
      html.window.localStorage[settingKey] = jsonString;
    } catch (e) {
      print('Failed to save setting: $e');
    }
  }
  
  // 加载设置
  static Future<T?> loadSetting<T>(String key) async {
    if (!kIsWeb) return null;
    
    if (_database != null) {
      try {
        final transaction = _database!.transaction(_settingsStore, 'readonly');
        final store = transaction.objectStore(_settingsStore);
        final result = await store.getObject(key);
        
        if (result != null) {
          final settingData = result as Map<String, dynamic>;
          return settingData['value'] as T?;
        }
      } catch (e) {
        print('IndexedDB load setting failed, falling back to localStorage: $e');
      }
    }
    
    // 降级到localStorage
    try {
      final settingKey = 'setting_$key';
      final jsonString = html.window.localStorage[settingKey];
      if (jsonString != null) {
        final value = jsonDecode(jsonString);
        return value as T?;
      }
    } catch (e) {
      print('Failed to load setting: $e');
    }
    
    return null;
  }
  
  // 保存文件
  static Future<String> saveFile(String name, Uint8List bytes, {String? mimeType}) async {
    if (!kIsWeb) throw Exception('File operations only supported on web');
    
    final id = DateTime.now().millisecondsSinceEpoch.toString();
    
    if (_database != null) {
      try {
        final transaction = _database!.transaction(_filesStore, 'readwrite');
        final store = transaction.objectStore(_filesStore);
        
        final fileData = {
          'id': id,
          'name': name,
          'bytes': bytes,
          'mimeType': mimeType,
          'size': bytes.length,
          'timestamp': DateTime.now().millisecondsSinceEpoch,
        };
        
        await store.put(fileData);
        await transaction.completed;
        return id;
      } catch (e) {
        print('IndexedDB save file failed, falling back to localStorage: $e');
      }
    }
    
    // 降级到localStorage（注意大小限制）
    try {
      final key = 'file_$id';
      final base64 = base64Encode(bytes);
      final fileData = {
        'name': name,
        'data': base64,
        'mimeType': mimeType,
        'size': bytes.length,
        'timestamp': DateTime.now().millisecondsSinceEpoch,
      };
      html.window.localStorage[key] = jsonEncode(fileData);
      return id;
    } catch (e) {
      throw Exception('Failed to save file: $e');
    }
  }
  
  // 加载文件
  static Future<Uint8List?> loadFile(String id) async {
    if (!kIsWeb) return null;
    
    if (_database != null) {
      try {
        final transaction = _database!.transaction(_filesStore, 'readonly');
        final store = transaction.objectStore(_filesStore);
        final result = await store.getObject(id);
        
        if (result != null) {
          final fileData = result as Map<String, dynamic>;
          return fileData['bytes'] as Uint8List?;
        }
      } catch (e) {
        print('IndexedDB load file failed, falling back to localStorage: $e');
      }
    }
    
    // 降级到localStorage
    try {
      final key = 'file_$id';
      final jsonString = html.window.localStorage[key];
      if (jsonString != null) {
        final fileData = jsonDecode(jsonString) as Map<String, dynamic>;
        final base64 = fileData['data'] as String;
        return base64Decode(base64);
      }
    } catch (e) {
      print('Failed to load file: $e');
    }
    
    return null;
  }
  
  // 删除文件
  static Future<void> deleteFile(String id) async {
    if (!kIsWeb) return;
    
    if (_database != null) {
      try {
        final transaction = _database!.transaction(_filesStore, 'readwrite');
        final store = transaction.objectStore(_filesStore);
        await store.delete(id);
        await transaction.completed;
        return;
      } catch (e) {
        print('IndexedDB delete file failed, falling back to localStorage: $e');
      }
    }
    
    // 降级到localStorage
    try {
      final key = 'file_$id';
      html.window.localStorage.remove(key);
    } catch (e) {
      print('Failed to delete file: $e');
    }
  }
  
  // 获取存储统计信息
  static Future<Map<String, dynamic>> getStorageStats() async {
    if (!kIsWeb) return {};
    
    int chatCount = 0;
    int fileCount = 0;
    int totalSize = 0;
    
    if (_database != null) {
      try {
        // 统计聊天记录
        final chatTransaction = _database!.transaction(_chatStore, 'readonly');
        final chatStore = chatTransaction.objectStore(_chatStore);
        final chatKeys = await chatStore.getAllKeys();
        chatCount = chatKeys.length;
        
        // 统计文件
        final fileTransaction = _database!.transaction(_filesStore, 'readonly');
        final fileStore = fileTransaction.objectStore(_filesStore);
        final fileKeys = await fileStore.getAllKeys();
        fileCount = fileKeys.length;
        
        // 计算总大小（近似）
        for (final key in fileKeys) {
          final fileData = await fileStore.getObject(key) as Map<String, dynamic>?;
          if (fileData != null) {
            totalSize += (fileData['size'] as int? ?? 0);
          }
        }
      } catch (e) {
        print('Failed to get IndexedDB stats: $e');
      }
    } else {
      // 从localStorage统计
      try {
        for (int i = 0; i < html.window.localStorage.length; i++) {
          final key = html.window.localStorage.keys.elementAt(i);
          final value = html.window.localStorage[key] ?? '';
          
          if (key.startsWith('chat_')) {
            chatCount++;
          } else if (key.startsWith('file_')) {
            fileCount++;
          }
          
          totalSize += value.length;
        }
      } catch (e) {
        print('Failed to get localStorage stats: $e');
      }
    }
    
    return {
      'chatCount': chatCount,
      'fileCount': fileCount,
      'totalSize': totalSize,
      'totalSizeFormatted': _formatBytes(totalSize),
      'storageType': _database != null ? 'IndexedDB' : 'localStorage',
    };
  }
  
  // 清理所有数据
  static Future<void> clearAllData() async {
    if (!kIsWeb) return;
    
    if (_database != null) {
      try {
        // 清理IndexedDB
        final chatTransaction = _database!.transaction(_chatStore, 'readwrite');
        final chatStore = chatTransaction.objectStore(_chatStore);
        await chatStore.clear();
        
        final settingsTransaction = _database!.transaction(_settingsStore, 'readwrite');
        final settingsStore = settingsTransaction.objectStore(_settingsStore);
        await settingsStore.clear();
        
        final filesTransaction = _database!.transaction(_filesStore, 'readwrite');
        final filesStore = filesTransaction.objectStore(_filesStore);
        await filesStore.clear();
        
        await Future.wait([
          chatTransaction.completed,
          settingsTransaction.completed,
          filesTransaction.completed,
        ]);
      } catch (e) {
        print('Failed to clear IndexedDB: $e');
      }
    }
    
    // 清理localStorage中的相关数据
    try {
      final keysToRemove = <String>[];
      for (int i = 0; i < html.window.localStorage.length; i++) {
        final key = html.window.localStorage.keys.elementAt(i);
        if (key.startsWith('chat_') || 
            key.startsWith('setting_') || 
            key.startsWith('file_') ||
            key.startsWith('kelivo_')) {
          keysToRemove.add(key);
        }
      }
      
      for (final key in keysToRemove) {
        html.window.localStorage.remove(key);
      }
    } catch (e) {
      print('Failed to clear localStorage: $e');
    }
  }
  
  static String _formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    if (bytes < 1024 * 1024 * 1024) return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
  }
}