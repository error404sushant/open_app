import 'dart:async';

import 'flutter_self_launch_platform_interface.dart';
import 'models/launch_status.dart';

/// Main class for Flutter Self Launch functionality
class FlutterSelfLaunch {
  static FlutterSelfLaunchPlatform get _platform =>
      FlutterSelfLaunchPlatform.instance;

  /// Schedule the app to launch itself after the specified delay.
  ///
  /// [delaySeconds] must be between 1 and 86400 (24 hours).
  /// 
  /// Returns `true` if scheduling was successful, `false` otherwise.
  /// 
  /// Throws [ArgumentError] if [delaySeconds] is out of range.
  /// 
  /// Example:
  /// ```dart
  /// // Schedule launch in 30 seconds
  /// bool success = await FlutterSelfLaunch.scheduleSelfLaunch(30);
  /// if (success) {
  ///   print('Launch scheduled successfully');
  /// } else {
  ///   print('Failed to schedule launch');
  /// }
  /// ```
  static Future<bool> scheduleSelfLaunch(int delaySeconds) async {
    if (delaySeconds < 1 || delaySeconds > 86400) {
      throw ArgumentError(
        'delaySeconds must be between 1 and 86400 (24 hours), '
        'got: $delaySeconds',
      );
    }
    return _platform.scheduleSelfLaunch(delaySeconds);
  }

  /// Cancel any pending scheduled launch.
  ///
  /// Returns `true` if cancellation was successful, `false` otherwise.
  /// 
  /// Example:
  /// ```dart
  /// bool cancelled = await FlutterSelfLaunch.cancelScheduledLaunch();
  /// if (cancelled) {
  ///   print('Launch cancelled successfully');
  /// }
  /// ```
  static Future<bool> cancelScheduledLaunch() async {
    return _platform.cancelScheduledLaunch();
  }

  /// Check if the app has the necessary permissions to schedule launches.
  ///
  /// Returns a map with permission status information:
  /// - `hasExactAlarm`: boolean indicating SCHEDULE_EXACT_ALARM permission
  /// - `batteryOptimized`: boolean indicating if battery optimization is enabled
  /// - `canSchedule`: boolean indicating overall capability to schedule
  /// 
  /// Example:
  /// ```dart
  /// Map<String, dynamic> permissions = await FlutterSelfLaunch.checkPermissions();
  /// if (!permissions['canSchedule']) {
  ///   print('Cannot schedule launches - missing permissions');
  /// }
  /// ```
  static Future<Map<String, dynamic>> checkPermissions() async {
    return _platform.checkPermissions();
  }

  /// Request necessary permissions for scheduling launches.
  ///
  /// This will guide the user through enabling required permissions.
  /// Returns `true` if all permissions were granted, `false` otherwise.
  /// 
  /// Example:
  /// ```dart
  /// bool granted = await FlutterSelfLaunch.requestPermissions();
  /// if (granted) {
  ///   print('All permissions granted');
  /// } else {
  ///   print('Some permissions were denied');
  /// }
  /// ```
  static Future<bool> requestPermissions() async {
    return _platform.requestPermissions();
  }

  /// Get the current status of any active launch request.
  ///
  /// Returns `null` if no launch is scheduled.
  /// 
  /// Example:
  /// ```dart
  /// LaunchStatus? status = await FlutterSelfLaunch.getCurrentStatus();
  /// if (status != null) {
  ///   print('Current state: ${status.state}');
  ///   if (status.remainingSeconds != null) {
  ///     print('Remaining: ${status.remainingSeconds} seconds');
  ///   }
  /// }
  /// ```
  static Future<LaunchStatus?> getCurrentStatus() async {
    return _platform.getCurrentStatus();
  }

  /// Stream of launch status updates.
  ///
  /// Emits status changes for active launch requests.
  /// 
  /// Example:
  /// ```dart
  /// FlutterSelfLaunch.statusStream.listen((LaunchStatus status) {
  ///   print('Status update: ${status.state}');
  ///   if (status.remainingSeconds != null) {
  ///     print('Time remaining: ${status.remainingSeconds}s');
  ///   }
  /// });
  /// ```
  static Stream<LaunchStatus> get statusStream => _platform.statusStream;

  /// Convenience method to check if scheduling is currently possible.
  ///
  /// Returns `true` if all required permissions are available and the device
  /// supports scheduling exact alarms.
  /// 
  /// Example:
  /// ```dart
  /// bool canSchedule = await FlutterSelfLaunch.canScheduleLaunches();
  /// if (!canSchedule) {
  ///   // Show permission request UI
  ///   await FlutterSelfLaunch.requestPermissions();
  /// }
  /// ```
  static Future<bool> canScheduleLaunches() async {
    final permissions = await checkPermissions();
    return permissions['canSchedule'] == true;
  }

  /// Convenience method to schedule a launch with automatic permission handling.
  ///
  /// This method will first check permissions and request them if needed,
  /// then schedule the launch if permissions are available.
  /// 
  /// Returns `true` if the launch was successfully scheduled, `false` otherwise.
  /// 
  /// Example:
  /// ```dart
  /// bool success = await FlutterSelfLaunch.scheduleWithPermissionCheck(60);
  /// if (success) {
  ///   print('Launch scheduled with permissions handled');
  /// }
  /// ```
  static Future<bool> scheduleWithPermissionCheck(int delaySeconds) async {
    // Check if we can schedule
    if (!await canScheduleLaunches()) {
      // Request permissions
      final granted = await requestPermissions();
      if (!granted) {
        return false;
      }
    }
    
    // Schedule the launch
    return scheduleSelfLaunch(delaySeconds);
  }
}