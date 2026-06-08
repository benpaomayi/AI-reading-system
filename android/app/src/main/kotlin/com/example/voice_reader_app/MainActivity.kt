package com.example.voice_reader_app

import android.os.Build
import android.os.Bundle
import android.view.WindowManager
import io.flutter.embedding.android.FlutterActivity

class MainActivity : FlutterActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        
        // 鸿蒙 6.1 性能优化
        // 启用硬件加速
        window.setFlags(
            WindowManager.LayoutParams.FLAG_HARDWARE_ACCELERATED,
            WindowManager.LayoutParams.FLAG_HARDWARE_ACCELERATED
        )
        
        // 保持屏幕常亮（阅读应用）
        window.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
        
        // 优化大内存设备性能
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
            window.setElevation(0f)
        }
    }
}
