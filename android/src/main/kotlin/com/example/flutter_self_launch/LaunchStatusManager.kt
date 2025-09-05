package com.example.flutter_self_launch

import android.content.Context
import android.os.Handler
import android.os.Looper
import android.util.Log
import java.util.*

enum class LaunchState {
    IDLE,
    SCHEDULED,
    EXECUTING,
    COMPLETED,
    CANCELLED,
    ERROR
}

class LaunchStatusManager {
    companion object {
        private const val TAG = "LaunchStatusManager"
        private const val UPDATE_INTERVAL = 1000L // 1 second
    }

    private var context: Context? = null
    private var statusCallback: ((Map<String, Any?>) -> Unit)? = null
    private var currentState = LaunchState.IDLE
    private var scheduledTime: Date? = null
    private var errorMessage: String? = null
    private val handler = Handler(Looper.getMainLooper())
    private var updateRunnable: Runnable? = null

    fun initialize(context: Context, callback: (Map<String, Any?>) -> Unit) {
        this.context = context
        this.statusCallback = callback
        startPeriodicUpdates()
    }

    fun updateStatus(
        state: LaunchState,
        remainingSeconds: Int? = null,
        error: String? = null,
        scheduled: Date? = null
    ) {
        currentState = state
        errorMessage = error
        scheduledTime = scheduled

        val status = createStatusMap(remainingSeconds)
        statusCallback?.invoke(status)
        
        Log.d(TAG, "Status updated: $state, remaining: $remainingSeconds, error: $error")
    }

    fun getCurrentStatus(): Map<String, Any?> {
        val remainingSeconds = calculateRemainingSeconds()
        return createStatusMap(remainingSeconds)
    }

    private fun createStatusMap(remainingSeconds: Int?): Map<String, Any?> {
        return mapOf(
            "state" to currentState.name.lowercase(),
            "remainingSeconds" to remainingSeconds,
            "errorMessage" to errorMessage,
            "scheduledTime" to scheduledTime?.time
        )
    }

    private fun calculateRemainingSeconds(): Int? {
        return if (currentState == LaunchState.SCHEDULED && scheduledTime != null) {
            val remaining = (scheduledTime!!.time - System.currentTimeMillis()) / 1000
            maxOf(0, remaining.toInt())
        } else {
            null
        }
    }

    private fun startPeriodicUpdates() {
        updateRunnable = object : Runnable {
            override fun run() {
                if (currentState == LaunchState.SCHEDULED) {
                    val remainingSeconds = calculateRemainingSeconds()
                    if (remainingSeconds != null) {
                        if (remainingSeconds <= 0) {
                            // Time has elapsed, but we haven't received the launch signal yet
                            // Keep the status as scheduled until we get confirmation
                        } else {
                            val status = createStatusMap(remainingSeconds)
                            statusCallback?.invoke(status)
                        }
                    }
                }
                
                // Schedule next update
                handler.postDelayed(this, UPDATE_INTERVAL)
            }
        }
        
        handler.post(updateRunnable!!)
    }

    fun onLaunchExecuting() {
        updateStatus(LaunchState.EXECUTING)
    }

    fun onLaunchCompleted() {
        updateStatus(LaunchState.COMPLETED)
        // Reset to idle after a short delay
        handler.postDelayed({
            updateStatus(LaunchState.IDLE)
        }, 3000)
    }

    fun onLaunchFailed(error: String) {
        updateStatus(LaunchState.ERROR, error = error)
        // Reset to idle after a delay
        handler.postDelayed({
            updateStatus(LaunchState.IDLE)
        }, 5000)
    }

    fun cleanup() {
        updateRunnable?.let { handler.removeCallbacks(it) }
        updateRunnable = null
        statusCallback = null
        context = null
    }
}