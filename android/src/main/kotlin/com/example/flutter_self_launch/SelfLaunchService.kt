package com.example.flutter_self_launch

import android.app.*
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import android.os.IBinder
import android.util.Log
import androidx.core.app.NotificationCompat

class SelfLaunchService : Service() {
    companion object {
        private const val TAG = "SelfLaunchService"
        const val ACTION_EXECUTE_LAUNCH = "com.example.flutter_self_launch.EXECUTE_LAUNCH"
        private const val NOTIFICATION_ID = 1001
        private const val CHANNEL_ID = "flutter_self_launch_channel"
        private const val CHANNEL_NAME = "Flutter Self Launch"
    }

    override fun onCreate() {
        super.onCreate()
        createNotificationChannel()
        Log.d(TAG, "SelfLaunchService created")
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        Log.d(TAG, "Service started with action: ${intent?.action}")
        
        when (intent?.action) {
            ACTION_EXECUTE_LAUNCH -> {
                val requestId = intent.getStringExtra("requestId")
                executeLaunch(requestId)
            }
        }
        
        // Return START_NOT_STICKY so the service doesn't restart if killed
        return START_NOT_STICKY
    }

    override fun onBind(intent: Intent?): IBinder? {
        return null
    }

    private fun executeLaunch(requestId: String?) {
        try {
            Log.d(TAG, "Executing launch for request: $requestId")
            
            // Start foreground notification
            startForeground(NOTIFICATION_ID, createNotification("Launching app..."))
            
            // Update status to executing
            notifyStatusChange(LaunchState.EXECUTING)
            
            // Launch the app
            val success = launchApp()
            
            if (success) {
                Log.d(TAG, "App launched successfully")
                notifyStatusChange(LaunchState.COMPLETED)
                
                // Update notification
                updateNotification("App launched successfully")
                
                // Stop service after a short delay
                android.os.Handler(mainLooper).postDelayed({
                    stopSelf()
                }, 2000)
                
            } else {
                Log.e(TAG, "Failed to launch app")
                notifyStatusChange(LaunchState.ERROR, "Failed to launch app")
                
                // Update notification
                updateNotification("Failed to launch app")
                
                // Stop service after a delay
                android.os.Handler(mainLooper).postDelayed({
                    stopSelf()
                }, 5000)
            }
            
        } catch (e: Exception) {
            Log.e(TAG, "Error executing launch", e)
            notifyStatusChange(LaunchState.ERROR, "Launch error: ${e.message}")
            
            updateNotification("Launch failed: ${e.message}")
            
            android.os.Handler(mainLooper).postDelayed({
                stopSelf()
            }, 5000)
        }
    }

    private fun launchApp(): Boolean {
        return try {
            val packageManager = packageManager
            val packageName = packageName
            
            // Get the launch intent for the app
            val launchIntent = packageManager.getLaunchIntentForPackage(packageName)
            
            if (launchIntent != null) {
                launchIntent.addFlags(
                    Intent.FLAG_ACTIVITY_NEW_TASK or 
                    Intent.FLAG_ACTIVITY_CLEAR_TOP or
                    Intent.FLAG_ACTIVITY_SINGLE_TOP or
                    Intent.FLAG_ACTIVITY_REORDER_TO_FRONT
                )
                
                Log.d(TAG, "Starting activity for package: $packageName")
                startActivity(launchIntent)
                true
                
            } else {
                Log.e(TAG, "Could not find launch intent for package: $packageName")
                false
            }
            
        } catch (e: Exception) {
            Log.e(TAG, "Error launching app", e)
            false
        }
    }

    private fun notifyStatusChange(state: LaunchState, errorMessage: String? = null) {
        // In a real implementation, you would notify the Flutter plugin
        // about status changes through a mechanism like shared preferences,
        // broadcast intents, or a singleton status manager
        Log.d(TAG, "Status changed to: $state, error: $errorMessage")
    }

    private fun createNotificationChannel() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(
                CHANNEL_ID,
                CHANNEL_NAME,
                NotificationManager.IMPORTANCE_LOW
            ).apply {
                description = "Notifications for Flutter Self Launch operations"
                setShowBadge(false)
            }
            
            val notificationManager = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
            notificationManager.createNotificationChannel(channel)
        }
    }

    private fun createNotification(message: String): Notification {
        val intent = packageManager.getLaunchIntentForPackage(packageName)
        val pendingIntent = PendingIntent.getActivity(
            this,
            0,
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )

        return NotificationCompat.Builder(this, CHANNEL_ID)
            .setContentTitle("Flutter Self Launch")
            .setContentText(message)
            .setSmallIcon(android.R.drawable.ic_dialog_info)
            .setContentIntent(pendingIntent)
            .setAutoCancel(true)
            .setPriority(NotificationCompat.PRIORITY_LOW)
            .setOngoing(false)
            .build()
    }

    private fun updateNotification(message: String) {
        val notificationManager = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        val notification = createNotification(message)
        notificationManager.notify(NOTIFICATION_ID, notification)
    }

    override fun onDestroy() {
        super.onDestroy()
        Log.d(TAG, "SelfLaunchService destroyed")
    }
}