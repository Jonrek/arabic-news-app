package com.arabicnews.arabic_news

import android.app.NotificationChannel
import android.app.NotificationManager
import android.os.Build
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity

class MainActivity : FlutterActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        createNotificationChannels()
    }

    private fun createNotificationChannels() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
        val manager = getSystemService(NotificationManager::class.java) ?: return

        val defaultChannel = NotificationChannel(
            "news_default",
            "إشعارات الأخبار",
            NotificationManager.IMPORTANCE_DEFAULT,
        ).apply {
            description = "إشعارات الأخبار والتحديثات العامة"
        }

        val breakingChannel = NotificationChannel(
            "news_breaking",
            "الأخبار العاجلة",
            NotificationManager.IMPORTANCE_HIGH,
        ).apply {
            description = "تنبيهات الأخبار العاجلة"
        }

        manager.createNotificationChannel(defaultChannel)
        manager.createNotificationChannel(breakingChannel)
    }
}
