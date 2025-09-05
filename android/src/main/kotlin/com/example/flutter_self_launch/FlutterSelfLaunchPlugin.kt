package com.example.flutter_self_launch

import android.app.AlarmManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.os.Build
import android.provider.Settings
import android.util.Log
import androidx.annotation.NonNull
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodChannel.MethodCallHandler
import io.flutter.plugin.common.MethodChannel.Result
import java.util.*

/** FlutterSelfLaunchPlugin */
class FlutterSelfLaunchPlugin: FlutterPlugin, MethodCallHandler, EventChannel.StreamHandler {
    companion object {
        private const val TAG = "FlutterSelfLaunch"
        private const val METHOD_CHANNEL = "flutter_self_launch"
        private const val EVENT_CHANNEL = "flutter_self_launch/status"
        private const val REQUEST_CODE_LAUNCH = 1001
        private const val PREFS_NAME = "flutter_self_launch_prefs"
        private const val KEY_SCHEDULED_TIME = "scheduled_time"
        private const val KEY_REQUEST_ID = "request_id"
    }

    private lateinit var methodChannel: MethodChannel
    private lateinit var eventChannel: EventChannel
    private lateinit var context: Context
    private var eventSink: EventChannel.EventSink? = null
    private val statusManager = LaunchStatusManager()
    private lateinit var permissionHelper: PermissionHelper

    override fun onAttachedToEngine(@NonNull flutterPluginBinding: FlutterPlugin.FlutterPluginBinding) {
        context = flutterPluginBinding.applicationContext
        permissionHelper = PermissionHelper(context)
        
        methodChannel = MethodChannel(flutterPluginBinding.binaryMessenger, METHOD_CHANNEL)
        methodChannel.setMethodCallHandler(this)
        
        eventChannel = EventChannel(flutterPluginBinding.binaryMessenger, EVENT_CHANNEL)
        eventChannel.setStreamHandler(this)
        
        // Initialize status manager with context
        statusManager.initialize(context) { status ->
            eventSink?.success(status)
        }
    }

    override fun onMethodCall(@NonNull call: MethodCall, @NonNull result: Result) {
        when (call.method) {
            "scheduleSelfLaunch" -> {
                val delaySeconds = call.argument<Int>("delaySeconds")
                if (delaySeconds == null) {
                    result.error("INVALID_ARGUMENT", "delaySeconds is required", null)
                    return
                }
                scheduleSelfLaunch(delaySeconds, result)
            }
            "cancelScheduledLaunch" -> {
                cancelScheduledLaunch(result)
            }
            "checkPermissions" -> {
                checkPermissions(result)
            }
            "requestPermissions" -> {
                requestPermissions(result)
            }
            "getCurrentStatus" -> {
                getCurrentStatus(result)
            }
            else -> {
                result.notImplemented()
            }
        }
    }

    private fun scheduleSelfLaunch(delaySeconds: Int, result: Result) {
        try {
            if (delaySeconds < 1 || delaySeconds > 86400) {
                result.error("INVALID_DELAY", "Delay must be between 1 and 86400 seconds", null)
                return
            }

            // Check permissions first
            if (!permissionHelper.canScheduleExactAlarms()) {
                val missingPermissions = permissionHelper.getMissingPermissions()
                val errorMessage = "Missing permissions: ${missingPermissions.keys.joinToString(", ")}"
                result.error("PERMISSION_DENIED", errorMessage, missingPermissions)
                return
            }

            val alarmManager = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
            val scheduledTime = System.currentTimeMillis() + (delaySeconds * 1000L)
            val requestId = UUID.randomUUID().toString()

            // Create intent for the broadcast receiver
            val intent = Intent(context, SelfLaunchReceiver::class.java).apply {
                action = SelfLaunchReceiver.ACTION_SELF_LAUNCH
                putExtra("requestId", requestId)
            }

            val pendingIntent = PendingIntent.getBroadcast(
                context,
                REQUEST_CODE_LAUNCH,
                intent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )

            // Schedule the alarm
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                alarmManager.setExactAndAllowWhileIdle(
                    AlarmManager.RTC_WAKEUP,
                    scheduledTime,
                    pendingIntent
                )
            } else {
                alarmManager.setExact(
                    AlarmManager.RTC_WAKEUP,
                    scheduledTime,
                    pendingIntent
                )
            }

            // Save scheduled info to preferences
            saveScheduledInfo(scheduledTime, requestId)

            // Update status
            statusManager.updateStatus(
                LaunchState.SCHEDULED,
                delaySeconds,
                null,
                Date(scheduledTime)
            )

            Log.d(TAG, "Self launch scheduled for ${Date(scheduledTime)} (delay: ${delaySeconds}s)")
            result.success(true)

        } catch (e: Exception) {
            Log.e(TAG, "Error scheduling self launch", e)
            statusManager.updateStatus(
                LaunchState.ERROR,
                null,
                "Failed to schedule: ${e.message}",
                null
            )
            result.error("SCHEDULE_ERROR", e.message, null)
        }
    }

    private fun cancelScheduledLaunch(result: Result) {
        try {
            val alarmManager = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
            
            val intent = Intent(context, SelfLaunchReceiver::class.java).apply {
                action = SelfLaunchReceiver.ACTION_SELF_LAUNCH
            }
            
            val pendingIntent = PendingIntent.getBroadcast(
                context,
                REQUEST_CODE_LAUNCH,
                intent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )

            alarmManager.cancel(pendingIntent)
            clearScheduledInfo()
            
            statusManager.updateStatus(
                LaunchState.CANCELLED,
                null,
                null,
                null
            )

            Log.d(TAG, "Scheduled launch cancelled")
            result.success(true)

        } catch (e: Exception) {
            Log.e(TAG, "Error cancelling scheduled launch", e)
            result.error("CANCEL_ERROR", e.message, null)
        }
    }

    private fun checkPermissions(result: Result) {
        try {
            val permissions = permissionHelper.getPermissionStatus()
            result.success(permissions)
        } catch (e: Exception) {
            result.error("PERMISSION_CHECK_ERROR", e.message, null)
        }
    }

    private fun requestPermissions(result: Result) {
        try {
            val missingPermissions = permissionHelper.getMissingPermissions()
            
            if (missingPermissions.isEmpty()) {
                result.success(true)
                return
            }
            
            // Get the first required permission intent
            val permissionIntents = permissionHelper.requestAllPermissions()
            
            if (permissionIntents.isNotEmpty()) {
                // Start the first permission request
                // Note: In a real app, you might want to handle this through an Activity
                try {
                    context.startActivity(permissionIntents.first())
                    result.success(false) // Permissions requested, but not yet granted
                } catch (e: Exception) {
                    // If we can't start the permission activity, open app settings
                    context.startActivity(permissionHelper.openAppSettings())
                    result.success(false)
                }
            } else {
                result.success(true)
            }
        } catch (e: Exception) {
            result.error("PERMISSION_REQUEST_ERROR", e.message, null)
        }
    }

    private fun getCurrentStatus(result: Result) {
        val status = statusManager.getCurrentStatus()
        result.success(status)
    }

    private fun hasRequiredPermissions(): Boolean {
        return hasExactAlarmPermission() && !isBatteryOptimized()
    }

    private fun hasExactAlarmPermission(): Boolean {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            val alarmManager = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
            alarmManager.canScheduleExactAlarms()
        } else {
            true // Permission not required for older versions
        }
    }

    private fun isBatteryOptimized(): Boolean {
        // This is a simplified check - in a real implementation,
        // you might want to check the actual battery optimization status
        return false
    }

    private fun saveScheduledInfo(scheduledTime: Long, requestId: String) {
        val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        prefs.edit()
            .putLong(KEY_SCHEDULED_TIME, scheduledTime)
            .putString(KEY_REQUEST_ID, requestId)
            .apply()
    }

    private fun clearScheduledInfo() {
        val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        prefs.edit()
            .remove(KEY_SCHEDULED_TIME)
            .remove(KEY_REQUEST_ID)
            .apply()
    }

    override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
        eventSink = events
        Log.d(TAG, "Event channel listener attached")
    }

    override fun onCancel(arguments: Any?) {
        eventSink = null
        Log.d(TAG, "Event channel listener cancelled")
    }

    override fun onDetachedFromEngine(@NonNull binding: FlutterPlugin.FlutterPluginBinding) {
        methodChannel.setMethodCallHandler(null)
        eventChannel.setStreamHandler(null)
        statusManager.cleanup()
    }
}