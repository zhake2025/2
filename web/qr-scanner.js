// 二维码扫描库 - 简化版实现
class QRScanner {
  constructor() {
    this.video = null;
    this.canvas = null;
    this.context = null;
    this.stream = null;
    this.scanning = false;
    this.onDetect = null;
    this.onError = null;
  }

  // 开始扫描
  async startScanning(options = {}) {
    try {
      this.onDetect = options.onDetect || (() => {});
      this.onError = options.onError || (() => {});

      // 创建视频元素
      this.video = document.createElement('video');
      this.video.setAttribute('playsinline', true);
      this.video.style.width = '100%';
      this.video.style.height = '100%';
      this.video.style.objectFit = 'cover';

      // 创建canvas用于图像处理
      this.canvas = document.createElement('canvas');
      this.context = this.canvas.getContext('2d');

      // 获取相机权限
      this.stream = await navigator.mediaDevices.getUserMedia({
        video: { 
          facingMode: 'environment',
          width: { ideal: 1280 },
          height: { ideal: 720 }
        }
      });

      this.video.srcObject = this.stream;
      await this.video.play();

      // 设置canvas尺寸
      this.canvas.width = this.video.videoWidth;
      this.canvas.height = this.video.videoHeight;

      this.scanning = true;
      this.scanFrame();

      return this.video;
    } catch (error) {
      this.onError(`相机访问失败: ${error.message}`);
      throw error;
    }
  }

  // 停止扫描
  stopScanning() {
    this.scanning = false;
    
    if (this.stream) {
      this.stream.getTracks().forEach(track => track.stop());
      this.stream = null;
    }

    if (this.video) {
      this.video.srcObject = null;
      this.video = null;
    }
  }

  // 扫描帧
  scanFrame() {
    if (!this.scanning || !this.video || !this.canvas) {
      return;
    }

    try {
      // 将视频帧绘制到canvas
      this.context.drawImage(this.video, 0, 0, this.canvas.width, this.canvas.height);
      
      // 获取图像数据
      const imageData = this.context.getImageData(0, 0, this.canvas.width, this.canvas.height);
      
      // 尝试检测二维码
      const result = this.detectQRCode(imageData);
      
      if (result) {
        this.onDetect(result);
        return;
      }
    } catch (error) {
      console.error('扫描帧错误:', error);
    }

    // 继续扫描下一帧
    requestAnimationFrame(() => this.scanFrame());
  }

  // 简化的二维码检测（实际项目中应使用专业库如jsQR）
  detectQRCode(imageData) {
    // 这里应该集成真正的二维码识别算法
    // 为了演示，我们返回null（未检测到）
    // 在实际项目中，可以使用jsQR库：
    // const code = jsQR(imageData.data, imageData.width, imageData.height);
    // return code ? code.data : null;
    
    return null;
  }

  // 从图片扫描二维码
  static async scanFromImage(imageElement) {
    try {
      const canvas = document.createElement('canvas');
      const context = canvas.getContext('2d');
      
      canvas.width = imageElement.naturalWidth || imageElement.width;
      canvas.height = imageElement.naturalHeight || imageElement.height;
      
      context.drawImage(imageElement, 0, 0);
      const imageData = context.getImageData(0, 0, canvas.width, canvas.height);
      
      // 这里应该使用真正的二维码识别
      // const code = jsQR(imageData.data, imageData.width, imageData.height);
      // return code ? code.data : null;
      
      return null;
    } catch (error) {
      console.error('图片扫描错误:', error);
      return null;
    }
  }
}

// 全局函数供Flutter调用
window.qrScanner = new QRScanner();

window.startQRScanning = async function(options) {
  try {
    const video = await window.qrScanner.startScanning({
      onDetect: (data) => {
        if (window.handleQRDetect) {
          window.handleQRDetect(data);
        }
      },
      onError: (error) => {
        if (window.handleQRError) {
          window.handleQRError(error);
        }
      }
    });
    
    // 将视频元素添加到页面
    const container = document.getElementById('qr-scanner-container');
    if (container) {
      container.appendChild(video);
    }
    
    return true;
  } catch (error) {
    console.error('启动二维码扫描失败:', error);
    return false;
  }
};

window.stopQRScanning = function() {
  window.qrScanner.stopScanning();
  
  const container = document.getElementById('qr-scanner-container');
  if (container) {
    container.innerHTML = '';
  }
};

window.scanQRCode = async function(imageDataUrl) {
  try {
    const img = new Image();
    img.src = imageDataUrl;
    
    await new Promise((resolve, reject) => {
      img.onload = resolve;
      img.onerror = reject;
    });
    
    return await QRScanner.scanFromImage(img);
  } catch (error) {
    console.error('二维码识别失败:', error);
    return null;
  }
};