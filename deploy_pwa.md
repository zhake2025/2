# Kelivo PWA 部署指南

## 构建PWA

### 1. 环境准备
确保已安装Flutter SDK并配置好环境变量：
```bash
flutter --version
flutter doctor
```

### 2. 构建命令
```bash
# 使用构建脚本（推荐）
chmod +x build_web.sh
./build_web.sh

# 或手动构建
flutter clean
flutter pub get
flutter build web --release --web-renderer html --base-href /
```

### 3. 构建输出
构建完成后，所有文件将在 `build/web/` 目录中。

## 部署到服务器

### 1. 服务器要求
- **HTTPS支持**：PWA必须在HTTPS环境下运行
- **静态文件服务**：支持HTML、CSS、JS、图片等静态文件
- **正确的MIME类型**：确保服务器返回正确的Content-Type

### 2. 推荐的部署平台

#### Vercel（推荐）
```bash
# 安装Vercel CLI
npm i -g vercel

# 部署
cd build/web
vercel --prod
```

#### Netlify
1. 将 `build/web` 文件夹拖拽到 Netlify 部署页面
2. 或使用 Netlify CLI：
```bash
npm install -g netlify-cli
cd build/web
netlify deploy --prod --dir .
```

#### GitHub Pages
1. 将 `build/web` 内容推送到 `gh-pages` 分支
2. 在仓库设置中启用 GitHub Pages

#### Firebase Hosting
```bash
# 安装Firebase CLI
npm install -g firebase-tools

# 初始化项目
firebase init hosting

# 部署
firebase deploy
```

### 3. 服务器配置

#### Nginx配置示例
```nginx
server {
    listen 443 ssl http2;
    server_name your-domain.com;
    
    # SSL配置
    ssl_certificate /path/to/certificate.crt;
    ssl_certificate_key /path/to/private.key;
    
    # 静态文件根目录
    root /path/to/kelivo/build/web;
    index index.html;
    
    # 缓存策略
    location ~* \.(js|css|png|jpg|jpeg|gif|ico|svg|woff|woff2|ttf|eot)$ {
        expires 1y;
        add_header Cache-Control "public, immutable";
    }
    
    # Service Worker不缓存
    location /sw.js {
        expires 0;
        add_header Cache-Control "no-cache, no-store, must-revalidate";
    }
    
    # 单页应用路由
    location / {
        try_files $uri $uri/ /index.html;
    }
    
    # 安全头
    add_header X-Frame-Options "SAMEORIGIN" always;
    add_header X-Content-Type-Options "nosniff" always;
    add_header Referrer-Policy "no-referrer-when-downgrade" always;
    add_header Content-Security-Policy "default-src 'self' http: https: data: blob: 'unsafe-inline'" always;
}
```

#### Apache配置示例
```apache
<VirtualHost *:443>
    ServerName your-domain.com
    DocumentRoot /path/to/kelivo/build/web
    
    # SSL配置
    SSLEngine on
    SSLCertificateFile /path/to/certificate.crt
    SSLCertificateKeyFile /path/to/private.key
    
    # 缓存策略
    <LocationMatch "\.(js|css|png|jpg|jpeg|gif|ico|svg|woff|woff2|ttf|eot)$">
        ExpiresActive On
        ExpiresDefault "access plus 1 year"
        Header append Cache-Control "public, immutable"
    </LocationMatch>
    
    # Service Worker不缓存
    <Location "/sw.js">
        ExpiresActive On
        ExpiresDefault "access plus 0 seconds"
        Header set Cache-Control "no-cache, no-store, must-revalidate"
    </Location>
    
    # 单页应用路由
    RewriteEngine On
    RewriteCond %{REQUEST_FILENAME} !-f
    RewriteCond %{REQUEST_FILENAME} !-d
    RewriteRule . /index.html [L]
    
    # 安全头
    Header always set X-Frame-Options "SAMEORIGIN"
    Header always set X-Content-Type-Options "nosniff"
    Header always set Referrer-Policy "no-referrer-when-downgrade"
</VirtualHost>
```

## PWA功能测试

### 1. 基本功能测试
- [ ] 应用正常加载
- [ ] 所有页面功能正常
- [ ] 响应式设计在不同设备上正常
- [ ] 主题切换正常

### 2. PWA特性测试
- [ ] 安装提示出现
- [ ] 可以安装到主屏幕
- [ ] 离线时应用仍可访问
- [ ] Service Worker正常工作
- [ ] 缓存策略有效

### 3. 移动端测试
- [ ] iOS Safari中可以"添加到主屏幕"
- [ ] Android Chrome中可以安装PWA
- [ ] 触摸交互正常
- [ ] 虚拟键盘适配正常

### 4. 性能测试
使用Chrome DevTools的Lighthouse进行测试：
- Performance: 90+
- Accessibility: 90+
- Best Practices: 90+
- SEO: 90+
- PWA: 100

## 常见问题

### 1. PWA安装提示不出现
- 确保使用HTTPS
- 检查manifest.json格式
- 确保Service Worker正常注册
- 检查图标文件是否存在

### 2. 离线功能不工作
- 检查Service Worker是否正确缓存资源
- 查看浏览器控制台错误信息
- 确认缓存策略配置正确

### 3. 文件上传/下载问题
- Web端文件操作有安全限制
- 使用Web适配的文件服务
- 检查浏览器兼容性

### 4. 相机/扫码功能问题
- 确保使用HTTPS（相机API要求）
- 检查浏览器权限设置
- 使用Web兼容的扫码库

## 监控和维护

### 1. 性能监控
- 使用Google Analytics或其他分析工具
- 监控Core Web Vitals指标
- 定期进行Lighthouse测试

### 2. 错误监控
- 集成Sentry等错误监控服务
- 监控Service Worker错误
- 收集用户反馈

### 3. 更新策略
- 定期更新Service Worker版本
- 提供应用更新提示
- 测试更新流程

## 安全考虑

### 1. HTTPS
- 使用有效的SSL证书
- 配置HSTS头
- 定期更新证书

### 2. 内容安全策略
- 配置适当的CSP头
- 限制外部资源加载
- 防止XSS攻击

### 3. 数据保护
- 敏感数据加密存储
- 遵守GDPR等隐私法规
- 提供数据导出/删除功能