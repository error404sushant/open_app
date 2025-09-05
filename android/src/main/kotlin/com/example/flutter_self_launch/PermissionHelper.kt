package com.example.flutter_self_launch

import android.app.AlarmManager
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.PowerManager
import android.provider.Settings
import androidx.annotation.RequiresApi

/**
 * Helper class for managing permissions required for self-launch functionality
 */
class PermissionHelper(private val context: Context) {
    
    companion object {
        const val REQUEST_EXACT_ALARM_PERMISSION = 1001
        const val REQUEST_IGNORE_BATTERY_OPTIMIZATION = 1002
        const val REQUEST_SYSTEM_ALERT_WINDOW = 1003
    }
    
    private val alarmManager: AlarmManager by lazy {
        context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
    }
    
    private val powerManager: PowerManager by lazy {
        context.getSystemService(Context.POWER_SERVICE) as PowerManager
    }
    
    /**
     * Check if the app has exact alarm permission (Android 12+)
     */
    fun hasExactAlarmPermission(): Boolean {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            alarmManager.canScheduleExactAlarms()
        } else {
            true // Permission not required on older versions
        }
    }
    
    /**
     * Check if the app is whitelisted from battery optimization
     */
    fun isBatteryOptimizationDisabled(): Boolean {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            powerManager.isIgnoringBatteryOptimizations(context.packageName)
        } else {
            true // Not applicable on older versions
        }
    }
    
    /**
     * Check if the app has system alert window permission
     */
    fun hasSystemAlertWindowPermission(): Boolean {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            Settings.canDrawOverlays(context)
        } else {
            true // Permission not required on older versions
        }
    }
    
    /**
     * Check if the app can schedule exact alarms (combines all necessary permissions)
     */
    fun canScheduleExactAlarms(): Boolean {
        return hasExactAlarmPermission() && isBatteryOptimizationDisabled()
    }
    
    /**
     * Get comprehensive permission status
     */
    fun getPermissionStatus(): Map<String, Any> {
        return mapOf(
            "hasExactAlarm" to hasExactAlarmPermission(),
            "batteryOptimized" to !isBatteryOptimizationDisabled(),
            "hasSystemAlertWindow" to hasSystemAlertWindowPermission(),
            "canSchedule" to canScheduleExactAlarms(),
            "androidVersion" to Build.VERSION.SDK_INT,
            "requiresExactAlarmPermission" to (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S)
        )
    }
    
    /**
     * Request exact alarm permission (Android 12+)
     */
    @RequiresApi(Build.VERSION_CODES.S)
    fun requestExactAlarmPermission(): Intent {
        return Intent(
            Settings.ACTION_REQUEST_SCHEDULE_EXACT_ALARM,
            Uri.parse("package:${context.packageName}")
        ).apply {
            flags = Intent.FLAG_ACTIVITY_NEW_TASK
        }
    }
    
    /**
     * Request to ignore battery optimization
     */
    @RequiresApi(Build.VERSION_CODES.M)
    fun requestIgnoreBatteryOptimization(): Intent {
        return Intent(
            Settings.ACTION_REQUEST_IGNORE_BATTERY_OPTIMIZATIONS,
            Uri.parse("package:${context.packageName}")
        ).apply {
            flags = Intent.FLAG_ACTIVITY_NEW_TASK
        }
    }
    
    /**
     * Request system alert window permission
     */
    @RequiresApi(Build.VERSION_CODES.M)
    fun requestSystemAlertWindowPermission(): Intent {
        return Intent(
            Settings.ACTION_MANAGE_OVERLAY_PERMISSION,
            Uri.parse("package:${context.packageName}")
        ).apply {
            flags = Intent.FLAG_ACTIVITY_NEW_TASK
        }
    }
    
    /**
     * Open app settings page
     */
    fun openAppSettings(): Intent {
        return Intent(
            Settings.ACTION_APPLICATION_DETAILS_SETTINGS,
            Uri.parse("package:${context.packageName}")
        ).apply {
            flags = Intent.FLAG_ACTIVITY_NEW_TASK
        }
    }
    
    /**
     * Request all necessary permissions
     * Returns a list of intents that need to be started for permission requests
     */
    fun requestAllPermissions(): List<Intent> {
        val intents = mutableListOf<Intent>()
        
        // Request exact alarm permission (Android 12+)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S && !hasExactAlarmPermission()) {
            intents.add(requestExactAlarmPermission())
        }
        
        // Request battery optimization exemption
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M && !isBatteryOptimizationDisabled()) {
            intents.add(requestIgnoreBatteryOptimization())
        }
        
        // Request system alert window permission (optional, for better UX)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M && !hasSystemAlertWindowPermission()) {
            intents.add(requestSystemAlertWindowPermission())
        }
        
        return intents
    }
    
    /**
     * Get user-friendly permission descriptions
     */
    fun getPermissionDescriptions(): Map<String, String> {
        return mapOf(
            "exactAlarm" to "Allow app to schedule exact alarms for precise launch timing",
            "batteryOptimization" to "Disable battery optimization to ensure reliable background execution",
            "systemAlertWindow" to "Allow app to display over other apps (optional, improves user experience)"
        )
    }
    
    /**
     * Get missing permissions with descriptions
     */
    fun getMissingPermissions(): Map<String, String> {
        val missing = mutableMapOf<String, String>()
        val descriptions = getPermissionDescriptions()
        
        if (!hasExactAlarmPermission()) {
            missing["exactAlarm"] = descriptions["exactAlarm"] ?: ""
        }
        
        if (!isBatteryOptimizationDisabled()) {
            missing["batteryOptimization"] = descriptions["batteryOptimization"] ?: ""
        }
        
        if (!hasSystemAlertWindowPermission()) {
            missing["systemAlertWindow"] = descriptions["systemAlertWindow"] ?: ""
        }
        
        return missing
    }
}