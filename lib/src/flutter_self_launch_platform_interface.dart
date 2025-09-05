import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import 'flutter_self_launch_method_channel.dart';
import 'models/launch_status.dart';

/// The interface that implementations of flutter_self_launch must implement.
abstract class FlutterSelfLaunchPlatform extends PlatformInterface {
  /// Constructs a FlutterSelfLaunchPlatform.
  FlutterSelfLaunchPlatform() : super(token: _token);

  static final Object _token = Object();

  static FlutterSelfLaunchPlatform _instance = MethodChannelFlutterSelfLaunch();

  /// The default instance of [FlutterSelfLaunchPlatform] to use.
  ///
  /// Defaults to [MethodChannelFlutterSelfLaunch].
  static FlutterSelfLaunchPlatform get instance => _instance;

  /// Platform-specific implementations should set this with their own
  /// platform-specific class that extends [FlutterSelfLaunchPlatform] when
  /// they register themselves.
  static set instance(FlutterSelfLaunchPlatform instance) {
    PlatformInterface.verifyToken(instance, _token);
    _instance = instance;
  }

  /// Schedule the app to launch itself after the specified delay.
  ///
  /// [delaySeconds] must be between 1 and 86400 (24 hours).
  /// Returns true if scheduling was successful, false otherwise.
  Future<bool> scheduleSelfLaunch(int delaySeconds) {
    throw UnimplementedError('scheduleSelfLaunch() has not been implemented.');
  }

  /// Cancel any pending scheduled launch.
  ///
  /// Returns true if cancellation was successful, false otherwise.
  Future<bool> cancelScheduledLaunch() {
    throw UnimplementedError('cancelScheduledLaunch() has not been implemented.');
  }

  /// Check if the app has the necessary permissions to schedule launches.
  ///
  /// Returns a map with permission status information:
  /// - 'hasExactAlarm': boolean indicating SCHEDULE_EXACT_ALARM permission
  /// - 'batteryOptimized': boolean indicating if battery optimization is enabled
  /// - 'canSchedule': boolean indicating overall capability to schedule
  Future<Map<String, dynamic>> checkPermissions() {
    throw UnimplementedError('checkPermissions() has not been implemented.');
  }

  /// Request necessary permissions for scheduling launches.
  ///
  /// This will guide the user through enabling required permissions.
  /// Returns true if all permissions were granted, false otherwise.
  Future<bool> requestPermissions() {
    throw UnimplementedError('requestPermissions() has not been implemented.');
  }

  /// Get the current status of any active launch request.
  ///
  /// Returns null if no launch is scheduled.
  Future<LaunchStatus?> getCurrentStatus() {
    throw UnimplementedError('getCurrentStatus() has not been implemented.');
  }

  /// Stream of launch status updates.
  ///
  /// Emits status changes for active launch requests.
  Stream<LaunchStatus> get statusStream {
    throw UnimplementedError('statusStream has not been implemented.');
  }
}