#!/bin/bash

echo "🐳 使用Docker构建Kelivo PWA..."

# 创建临时Dockerfile
cat > Dockerfile.temp << 'EOF'
FROM cirrusci/flutter:stable

WORKDIR /app
COPY . .

# 启用Web支持
RUN flutter config --enable-web

# 获取依赖
RUN flutter pub get

# 构建Web版本
RUN flutter build web --release --web-renderer html --base-href /

# 创建输出目录
RUN mkdir -p /output
RUN cp -r build/web/* /output/

CMD ["echo", "Build completed"]
EOF

# 构建Docker镜像
echo "📦 构建Docker镜像..."
docker build -f Dockerfile.temp -t kelivo-builder .

# 运行容器并复制构建结果
echo "🔨 执行构建..."
docker run --name kelivo-build kelivo-builder

# 复制构建结果到本地
echo "📁 复制构建结果..."
docker cp kelivo-build:/output ./build/web

# 清理
echo "🧹 清理临时文件..."
docker rm kelivo-build
docker rmi kelivo-builder
rm Dockerfile.temp

echo "✅ Docker构建完成！"
echo "📁 构建文件位于: build/web/"
echo ""
echo "🔗 本地测试:"
echo "cd build/web && python -m http.server 8080"
echo "然后访问: http://localhost:8080"