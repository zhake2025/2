# Flutter SDK 安装指南

## 🚀 Windows 系统 Flutter 安装

### 方法一：使用 Flutter 官方安装器（推荐）

#### 1. 下载 Flutter SDK
```bash
# 访问 Flutter 官网下载
https://docs.flutter.dev/get-started/install/windows

# 或直接下载稳定版
https://storage.googleapis.com/flutter_infra_release/releases/stable/windows/flutter_windows_3.24.5-stable.zip
```

#### 2. 解压并配置环境变量
```bash
# 1. 将下载的zip文件解压到 C:\flutter
# 2. 添加 C:\flutter\bin 到系统 PATH 环境变量

# 在PowerShell中验证安装
flutter --version
flutter doctor
```

#### 3. 配置环境变量步骤
1. 右键"此电脑" → "属性" → "高级系统设置"
2. 点击"环境变量"
3. 在"系统变量"中找到"Path"，点击"编辑"
4. 点击"新建"，添加：`C:\flutter\bin`
5. 点击"确定"保存
6. 重启PowerShell或命令提示符

### 方法二：使用 Chocolatey 包管理器

#### 1. 安装 Chocolatey（如果没有）
```powershell
# 以管理员身份运行PowerShell
Set-ExecutionPolicy Bypass -Scope Process -Force; [System.Net.ServicePointManager]::SecurityProtocol = [System.Net.ServicePointManager]::SecurityProtocol -bor 3072; iex ((New-Object System.Net.WebClient).DownloadString('https://community.chocolatey.org/install.ps1'))
```

#### 2. 使用 Chocolatey 安装 Flutter
```powershell
# 安装Flutter
choco install flutter

# 验证安装
flutter --version
```

### 方法三：使用 Scoop 包管理器

#### 1. 安装 Scoop（如果没有）
```powershell
# 在PowerShell中运行
Set-ExecutionPolicy RemoteSigned -Scope CurrentUser
irm get.scoop.sh | iex
```

#### 2. 使用 Scoop 安装 Flutter
```powershell
# 添加extras bucket
scoop bucket add extras

# 安装Flutter
scoop install flutter

# 验证安装
flutter --version
```

## 🔧 安装后配置

### 1. 运行 Flutter Doctor
```bash
flutter doctor
```

### 2. 安装必要的依赖
```bash
# 如果需要Android开发
flutter doctor --android-licenses

# 如果需要Web开发（我们的PWA需要）
flutter config --enable-web
```

### 3. 验证Web支持
```bash
# 检查Web支持
flutter devices

# 应该看到类似输出：
# Chrome (web) • chrome • web-javascript • Google Chrome xxx
# Web Server (web) • web-server • web-javascript • Flutter Tools
```

## 🌐 仅构建Web版本的轻量方案

如果你只需要构建PWA，不需要完整的Flutter开发环境，可以考虑：

### 方案一：使用 GitHub Actions（推荐）

创建 `.github/workflows/build-pwa.yml`：

```yaml
name: Build PWA
on:
  push:
    branches: [ main ]
  pull_request:
    branches: [ main ]

jobs:
  build:
    runs-on: ubuntu-latest
    steps:
    - uses: actions/checkout@v3
    
    - name: Setup Flutter
      uses: subosito/flutter-action@v2
      with:
        flutter-version: '3.24.5'
        channel: 'stable'
    
    - name: Install dependencies
      run: flutter pub get
    
    - name: Build web
      run: flutter build web --release --web-renderer html
    
    - name: Deploy to GitHub Pages
      uses: peaceiris/actions-gh-pages@v3
      with:
        github_token: ${{ secrets.GITHUB_TOKEN }}
        publish_dir: ./build/web
```

### 方案二：使用 Docker

创建 `Dockerfile.build`：

```dockerfile
FROM cirrusci/flutter:stable

WORKDIR /app
COPY . .

RUN flutter pub get
RUN flutter build web --release --web-renderer html

FROM nginx:alpine
COPY --from=0 /app/build/web /usr/share/nginx/html
COPY nginx.conf /etc/nginx/nginx.conf
```

然后运行：
```bash
docker build -f Dockerfile.build -t kelivo-pwa .
docker run -p 8080:80 kelivo-pwa
```

### 方案三：使用在线构建服务

1. **Codemagic** - 支持Flutter项目的在线构建
2. **GitHub Codespaces** - 在线开发环境
3. **Gitpod** - 基于浏览器的开发环境

## 🚀 快速开始（安装Flutter后）

### 1. 验证环境
```bash
# 检查Flutter安装
flutter --version

# 检查Web支持
flutter config --enable-web
flutter devices
```

### 2. 构建PWA
```bash
# 清理项目
flutter clean

# 获取依赖
flutter pub get

# 构建Web版本
flutter build web --release --web-renderer html --base-href /
```

### 3. 本地测试
```bash
# 进入构建目录
cd build/web

# 启动本地服务器（Python）
python -m http.server 8080

# 或使用Node.js
npx serve -s . -l 8080

# 访问 http://localhost:8080
```

## 🔍 常见问题解决

### 问题1：Flutter命令不识别
**解决方案：**
- 确认Flutter已正确安装
- 检查PATH环境变量是否包含Flutter bin目录
- 重启终端或PowerShell
- 以管理员身份运行

### 问题2：Web支持未启用
**解决方案：**
```bash
flutter config --enable-web
flutter create --platforms web .
```

### 问题3：构建失败
**解决方案：**
```bash
# 清理并重新获取依赖
flutter clean
flutter pub get
flutter pub upgrade

# 检查依赖冲突
flutter pub deps
```

### 问题4：权限问题
**解决方案：**
- 以管理员身份运行PowerShell
- 检查防火墙和杀毒软件设置
- 确保有足够的磁盘空间

## 📱 验证PWA功能

### 1. 本地测试清单
- [ ] 应用正常加载
- [ ] 所有功能正常工作
- [ ] 响应式设计正常
- [ ] PWA安装提示出现

### 2. 浏览器测试
- [ ] Chrome - 完整PWA支持
- [ ] Edge - 完整PWA支持  
- [ ] Firefox - 基本PWA支持
- [ ] Safari - 基本PWA支持

### 3. 移动设备测试
- [ ] Android Chrome - 可安装PWA
- [ ] iOS Safari - 可添加到主屏幕
- [ ] 离线功能正常
- [ ] 推送通知正常（Android）

## 🎯 下一步

安装完Flutter后，你就可以：

1. **构建PWA版本** - 使用提供的构建脚本
2. **部署到服务器** - 参考deploy_pwa.md文档
3. **测试所有功能** - 确保PWA功能正常
4. **分享给用户** - 让用户立即体验，无需等待App Store

**记住：PWA的最大优势就是无需等待审核，立即可用！** 🚀