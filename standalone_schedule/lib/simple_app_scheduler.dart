import 'package:flutter/services.dart';

/// Simple App Scheduler - Flutter interface for scheduling app launches
/// Minimal implementation without foreground services
class SimpleAppScheduler {
  static const MethodChannel _channel = MethodChannel('simple_app_scheduler');

  /// Schedule the app to launch after a specified delay
  /// 
  /// [delaySeconds] - Number of seconds to wait before launching the app
  /// Returns true if scheduling was successful, false otherwise
  static Future<bool> scheduleAppLaunch(int delaySeconds) async {
    try {
      final bool result = await _channel.invokeMethod('scheduleAppLaunch', {
        'delayMillis': delaySeconds * 1000,
      });
      return result;
    } on PlatformException catch (e) {
      print('Failed to schedule app launch: ${e.message}');
      return false;
    }
  }

  /// Cancel any previously scheduled app launch
  /// 
  /// Returns true if cancellation was successful, false otherwise
  static Future<bool> cancelScheduledLaunch() async {
    try {
      final bool result = await _channel.invokeMethod('cancelScheduledLaunch');
      return result;
    } on PlatformException catch (e) {
      print('Failed to cancel scheduled launch: ${e.message}');
      return false;
    }
  }

  /// Check if alarm permission is granted (Android 12+)
  /// 
  /// Returns true if permission is granted or not required
  static Future<bool> hasAlarmPermission() async {
    try {
      final bool result = await _channel.invokeMethod('hasAlarmPermission');
      return result;
    } on PlatformException catch (e) {
      print('Failed to check alarm permission: ${e.message}');
      return false;
    }
  }

  /// Request alarm permission (Android 12+)
  /// 
  /// Opens system settings for the user to grant permission
  static Future<void> requestAlarmPermission() async {
    try {
      await _channel.invokeMethod('requestAlarmPermission');
    } on PlatformException catch (e) {
      print('Failed to request alarm permission: ${e.message}');
    }
  }
}