#!/bin/bash

# Kelivo PWA构建脚本
echo "🚀 开始构建Kelivo PWA..."

# 检查Flutter环境
if ! command -v flutter &> /dev/null; then
    echo "❌ Flutter未安装或未添加到PATH"
    exit 1
fi

# 清理之前的构建
echo "🧹 清理之前的构建..."
flutter clean

# 获取依赖
echo "📦 获取依赖..."
flutter pub get

# 构建Web版本
echo "🔨 构建Web版本..."
flutter build web --release --web-renderer html --base-href /

# 检查构建结果
if [ $? -eq 0 ]; then
    echo "✅ 构建成功！"
    echo "📁 构建文件位于: build/web/"
    
    # 显示构建统计
    echo ""
    echo "📊 构建统计:"
    echo "文件数量: $(find build/web -type f | wc -l)"
    echo "总大小: $(du -sh build/web | cut -f1)"
    
    # 检查关键文件
    echo ""
    echo "🔍 关键文件检查:"
    
    if [ -f "build/web/index.html" ]; then
        echo "✅ index.html"
    else
        echo "❌ index.html 缺失"
    fi
    
    if [ -f "build/web/manifest.json" ]; then
        echo "✅ manifest.json"
    else
        echo "❌ manifest.json 缺失"
    fi
    
    if [ -f "build/web/sw.js" ]; then
        echo "✅ sw.js (Service Worker)"
    else
        echo "❌ sw.js 缺失"
    fi
    
    if [ -f "build/web/flutter.js" ]; then
        echo "✅ flutter.js"
    else
        echo "❌ flutter.js 缺失"
    fi
    
    # 检查图标文件
    if [ -d "build/web/icons" ]; then
        echo "✅ 图标文件夹"
        echo "   图标数量: $(find build/web/icons -name "*.png" | wc -l)"
    else
        echo "❌ 图标文件夹缺失"
    fi
    
    echo ""
    echo "🎉 PWA构建完成！"
    echo ""
    echo "📋 部署说明:"
    echo "1. 将 build/web/ 目录下的所有文件上传到Web服务器"
    echo "2. 确保服务器支持HTTPS（PWA必需）"
    echo "3. 配置服务器返回正确的MIME类型"
    echo "4. 测试PWA功能：安装、离线使用、推送通知等"
    echo ""
    echo "🔗 本地测试:"
    echo "cd build/web && python3 -m http.server 8080"
    echo "然后访问: http://localhost:8080"
    
else
    echo "❌ 构建失败！"
    exit 1
fi