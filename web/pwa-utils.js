// PWA工具函数
class PWAUtils {
  constructor() {
    this.installPrompt = null;
    this.isInstalled = false;
    this.checkInstallStatus();
  }

  // 检查安装状态
  checkInstallStatus() {
    // 检查是否在独立模式运行
    this.isInstalled = window.matchMedia('(display-mode: standalone)').matches ||
                      window.navigator.standalone === true;
    
    // 监听安装事件
    window.addEventListener('beforeinstallprompt', (e) => {
      e.preventDefault();
      this.installPrompt = e;
      this.showInstallButton();
    });

    window.addEventListener('appinstalled', () => {
      this.isInstalled = true;
      this.hideInstallButton();
      this.showInstallSuccess();
    });
  }

  // 显示安装按钮
  showInstallButton() {
    const event = new CustomEvent('pwa-install-available');
    window.dispatchEvent(event);
  }

  // 隐藏安装按钮
  hideInstallButton() {
    const event = new CustomEvent('pwa-install-hidden');
    window.dispatchEvent(event);
  }

  // 显示安装成功提示
  showInstallSuccess() {
    const event = new CustomEvent('pwa-install-success');
    window.dispatchEvent(event);
  }

  // 触发安装
  async install() {
    if (!this.installPrompt) {
      return false;
    }

    try {
      this.installPrompt.prompt();
      const result = await this.installPrompt.userChoice;
      
      if (result.outcome === 'accepted') {
        console.log('用户接受了PWA安装');
        return true;
      } else {
        console.log('用户拒绝了PWA安装');
        return false;
      }
    } catch (error) {
      console.error('PWA安装失败:', error);
      return false;
    } finally {
      this.installPrompt = null;
    }
  }

  // 检查更新
  async checkForUpdates() {
    if ('serviceWorker' in navigator) {
      try {
        const registration = await navigator.serviceWorker.getRegistration();
        if (registration) {
          await registration.update();
          return true;
        }
      } catch (error) {
        console.error('检查更新失败:', error);
      }
    }
    return false;
  }

  // 获取网络状态
  getNetworkStatus() {
    return {
      online: navigator.onLine,
      connection: navigator.connection ? {
        effectiveType: navigator.connection.effectiveType,
        downlink: navigator.connection.downlink,
        rtt: navigator.connection.rtt
      } : null
    };
  }

  // 请求通知权限
  async requestNotificationPermission() {
    if (!('Notification' in window)) {
      return 'not-supported';
    }

    if (Notification.permission === 'granted') {
      return 'granted';
    }

    if (Notification.permission === 'denied') {
      return 'denied';
    }

    try {
      const permission = await Notification.requestPermission();
      return permission;
    } catch (error) {
      console.error('请求通知权限失败:', error);
      return 'error';
    }
  }

  // 显示通知
  showNotification(title, options = {}) {
    if (Notification.permission !== 'granted') {
      return false;
    }

    try {
      const notification = new Notification(title, {
        icon: '/icons/Icon-192.png',
        badge: '/icons/Icon-72.png',
        ...options
      });

      // 自动关闭通知
      if (options.autoClose !== false) {
        setTimeout(() => {
          notification.close();
        }, options.duration || 5000);
      }

      return true;
    } catch (error) {
      console.error('显示通知失败:', error);
      return false;
    }
  }

  // 振动反馈
  vibrate(pattern = [200]) {
    if ('vibrate' in navigator) {
      try {
        navigator.vibrate(pattern);
        return true;
      } catch (error) {
        console.error('振动失败:', error);
      }
    }
    return false;
  }

  // 分享内容
  async share(data) {
    if (navigator.share) {
      try {
        await navigator.share(data);
        return true;
      } catch (error) {
        if (error.name !== 'AbortError') {
          console.error('分享失败:', error);
        }
        return false;
      }
    }

    // 降级到剪贴板
    return await this.copyToClipboard(data.text || data.url || '');
  }

  // 复制到剪贴板
  async copyToClipboard(text) {
    if (navigator.clipboard && navigator.clipboard.writeText) {
      try {
        await navigator.clipboard.writeText(text);
        return true;
      } catch (error) {
        console.error('剪贴板API失败:', error);
      }
    }

    // 降级方案
    try {
      const textarea = document.createElement('textarea');
      textarea.value = text;
      textarea.style.position = 'fixed';
      textarea.style.opacity = '0';
      document.body.appendChild(textarea);
      textarea.select();
      const success = document.execCommand('copy');
      document.body.removeChild(textarea);
      return success;
    } catch (error) {
      console.error('复制失败:', error);
      return false;
    }
  }

  // 全屏控制
  async requestFullscreen(element = document.documentElement) {
    try {
      if (element.requestFullscreen) {
        await element.requestFullscreen();
      } else if (element.webkitRequestFullscreen) {
        await element.webkitRequestFullscreen();
      } else if (element.msRequestFullscreen) {
        await element.msRequestFullscreen();
      }
      return true;
    } catch (error) {
      console.error('全屏请求失败:', error);
      return false;
    }
  }

  async exitFullscreen() {
    try {
      if (document.exitFullscreen) {
        await document.exitFullscreen();
      } else if (document.webkitExitFullscreen) {
        await document.webkitExitFullscreen();
      } else if (document.msExitFullscreen) {
        await document.msExitFullscreen();
      }
      return true;
    } catch (error) {
      console.error('退出全屏失败:', error);
      return false;
    }
  }

  // 获取设备信息
  getDeviceInfo() {
    const ua = navigator.userAgent;
    const platform = navigator.platform;
    
    return {
      userAgent: ua,
      platform: platform,
      language: navigator.language,
      languages: navigator.languages,
      cookieEnabled: navigator.cookieEnabled,
      onLine: navigator.onLine,
      hardwareConcurrency: navigator.hardwareConcurrency,
      maxTouchPoints: navigator.maxTouchPoints,
      deviceMemory: navigator.deviceMemory,
      connection: navigator.connection ? {
        effectiveType: navigator.connection.effectiveType,
        downlink: navigator.connection.downlink,
        rtt: navigator.connection.rtt,
        saveData: navigator.connection.saveData
      } : null,
      screen: {
        width: screen.width,
        height: screen.height,
        availWidth: screen.availWidth,
        availHeight: screen.availHeight,
        colorDepth: screen.colorDepth,
        pixelDepth: screen.pixelDepth
      },
      viewport: {
        width: window.innerWidth,
        height: window.innerHeight,
        devicePixelRatio: window.devicePixelRatio
      }
    };
  }

  // 性能监控
  getPerformanceInfo() {
    if (!performance) return null;

    const navigation = performance.getEntriesByType('navigation')[0];
    const paint = performance.getEntriesByType('paint');
    
    return {
      navigation: navigation ? {
        domContentLoaded: navigation.domContentLoadedEventEnd - navigation.domContentLoadedEventStart,
        loadComplete: navigation.loadEventEnd - navigation.loadEventStart,
        firstByte: navigation.responseStart - navigation.requestStart,
        domInteractive: navigation.domInteractive - navigation.navigationStart
      } : null,
      paint: paint.reduce((acc, entry) => {
        acc[entry.name] = entry.startTime;
        return acc;
      }, {}),
      memory: performance.memory ? {
        used: performance.memory.usedJSHeapSize,
        total: performance.memory.totalJSHeapSize,
        limit: performance.memory.jsHeapSizeLimit
      } : null
    };
  }
}

// 初始化PWA工具
window.pwaUtils = new PWAUtils();

// 导出全局函数供Flutter调用
window.installPWA = () => window.pwaUtils.install();
window.checkPWAUpdates = () => window.pwaUtils.checkForUpdates();
window.getNetworkStatus = () => window.pwaUtils.getNetworkStatus();
window.requestNotificationPermission = () => window.pwaUtils.requestNotificationPermission();
window.showNotification = (title, options) => window.pwaUtils.showNotification(title, options);
window.vibrate = (pattern) => window.pwaUtils.vibrate(pattern);
window.shareContent = (data) => window.pwaUtils.share(data);
window.copyToClipboard = (text) => window.pwaUtils.copyToClipboard(text);
window.requestFullscreen = (element) => window.pwaUtils.requestFullscreen(element);
window.exitFullscreen = () => window.pwaUtils.exitFullscreen();
window.getDeviceInfo = () => window.pwaUtils.getDeviceInfo();
window.getPerformanceInfo = () => window.pwaUtils.getPerformanceInfo();