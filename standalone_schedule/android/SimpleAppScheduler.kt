package com.example.simple_app_scheduler

import android.app.AlarmManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import android.util.Log

/**
 * Simple App Scheduler - Minimal implementation for scheduling app launches
 * Uses only AlarmManager without foreground services
 */
class SimpleAppScheduler {
    
    companion object {
        private const val TAG = "SimpleAppScheduler"
        private const val ACTION_LAUNCH_APP = "com.example.simple_app_scheduler.LAUNCH_APP"
        private const val REQUEST_CODE = 12345
        
        /**
         * Schedule the app to launch after specified delay
         * @param context Application context
         * @param delayMillis Delay in milliseconds before launching
         * @return true if scheduled successfully, false otherwise
         */
        fun scheduleAppLaunch(context: Context, delayMillis: Long): Boolean {
            return try {
                val alarmManager = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
                val intent = Intent(context, LaunchReceiver::class.java)
                intent.action = ACTION_LAUNCH_APP
                
                val pendingIntent = PendingIntent.getBroadcast(
                    context,
                    REQUEST_CODE,
                    intent,
                    PendingIntent.FLAG_UPDATE_CURRENT or 
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) PendingIntent.FLAG_IMMUTABLE else 0
                )
                
                val triggerTime = System.currentTimeMillis() + delayMillis
                
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                    alarmManager.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, triggerTime, pendingIntent)
                } else {
                    alarmManager.setExact(AlarmManager.RTC_WAKEUP, triggerTime, pendingIntent)
                }
                
                Log.d(TAG, "App launch scheduled for ${delayMillis}ms from now")
                true
            } catch (e: Exception) {
                Log.e(TAG, "Failed to schedule app launch", e)
                false
            }
        }
        
        /**
         * Cancel any scheduled app launch
         * @param context Application context
         */
        fun cancelScheduledLaunch(context: Context) {
            try {
                val alarmManager = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
                val intent = Intent(context, LaunchReceiver::class.java)
                intent.action = ACTION_LAUNCH_APP
                
                val pendingIntent = PendingIntent.getBroadcast(
                    context,
                    REQUEST_CODE,
                    intent,
                    PendingIntent.FLAG_UPDATE_CURRENT or 
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) PendingIntent.FLAG_IMMUTABLE else 0
                )
                
                alarmManager.cancel(pendingIntent)
                Log.d(TAG, "Scheduled app launch cancelled")
            } catch (e: Exception) {
                Log.e(TAG, "Failed to cancel scheduled launch", e)
            }
        }
    }
}

/**
 * Broadcast receiver that handles the scheduled app launch
 */
class LaunchReceiver : BroadcastReceiver() {
    
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action == "com.example.simple_app_scheduler.LAUNCH_APP") {
            Log.d("SimpleAppScheduler", "Received launch intent, starting app")
            launchApp(context)
        }
    }
    
    private fun launchApp(context: Context) {
        try {
            val packageManager = context.packageManager
            val launchIntent = packageManager.getLaunchIntentForPackage(context.packageName)
            
            if (launchIntent != null) {
                launchIntent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                launchIntent.addFlags(Intent.FLAG_ACTIVITY_CLEAR_TOP)
                launchIntent.addFlags(Intent.FLAG_ACTIVITY_SINGLE_TOP)
                
                context.startActivity(launchIntent)
                Log.d("SimpleAppScheduler", "App launched successfully")
            } else {
                Log.e("SimpleAppScheduler", "Could not find launch intent for package")
            }
        } catch (e: Exception) {
            Log.e("SimpleAppScheduler", "Failed to launch app", e)
        }
    }
}