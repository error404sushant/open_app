package com.example.flutter_self_launch

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.util.Log

class SelfLaunchReceiver : BroadcastReceiver() {
    companion object {
        private const val TAG = "SelfLaunchReceiver"
        const val ACTION_SELF_LAUNCH = "com.example.flutter_self_launch.SELF_LAUNCH"
    }

    override fun onReceive(context: Context, intent: Intent) {
        Log.d(TAG, "Received broadcast: ${intent.action}")
        
        when (intent.action) {
            ACTION_SELF_LAUNCH -> {
                handleSelfLaunch(context, intent)
            }
            Intent.ACTION_BOOT_COMPLETED -> {
                // Handle device boot - could reschedule pending launches if needed
                Log.d(TAG, "Device boot completed")
            }
        }
    }

    private fun handleSelfLaunch(context: Context, intent: Intent) {
        try {
            val requestId = intent.getStringExtra("requestId")
            Log.d(TAG, "Handling self launch for request: $requestId")

            // Start the foreground service to handle the launch
            val serviceIntent = Intent(context, SelfLaunchService::class.java).apply {
                action = SelfLaunchService.ACTION_EXECUTE_LAUNCH
                putExtra("requestId", requestId)
            }

            // Start as foreground service for reliability
            context.startForegroundService(serviceIntent)

        } catch (e: Exception) {
            Log.e(TAG, "Error handling self launch", e)
        }
    }

    private fun launchApp(context: Context) {
        try {
            val packageManager = context.packageManager
            val packageName = context.packageName
            
            // Get the launch intent for the app
            val launchIntent = packageManager.getLaunchIntentForPackage(packageName)
            
            if (launchIntent != null) {
                launchIntent.addFlags(
                    Intent.FLAG_ACTIVITY_NEW_TASK or 
                    Intent.FLAG_ACTIVITY_CLEAR_TOP or
                    Intent.FLAG_ACTIVITY_SINGLE_TOP
                )
                
                Log.d(TAG, "Launching app: $packageName")
                context.startActivity(launchIntent)
                
            } else {
                Log.e(TAG, "Could not find launch intent for package: $packageName")
            }
            
        } catch (e: Exception) {
            Log.e(TAG, "Error launching app", e)
        }
    }
}