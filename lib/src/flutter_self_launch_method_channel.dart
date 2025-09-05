import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'flutter_self_launch_platform_interface.dart';
import 'models/launch_status.dart';

/// An implementation of [FlutterSelfLaunchPlatform] that uses method channels.
class MethodChannelFlutterSelfLaunch extends FlutterSelfLaunchPlatform {
  /// The method channel used to interact with the native platform.
  @visibleForTesting
  final methodChannel = const MethodChannel('flutter_self_launch');

  /// The event channel for status updates.
  @visibleForTesting
  final eventChannel = const EventChannel('flutter_self_launch/status');

  StreamController<LaunchStatus>? _statusController;
  StreamSubscription? _statusSubscription;

  @override
  Future<bool> scheduleSelfLaunch(int delaySeconds) async {
    try {
      final result = await methodChannel.invokeMethod<bool>(
        'scheduleSelfLaunch',
        {'delaySeconds': delaySeconds},
      );
      return result ?? false;
    } on PlatformException catch (e) {
      debugPrint('Error scheduling self launch: ${e.message}');
      return false;
    }
  }

  @override
  Future<bool> cancelScheduledLaunch() async {
    try {
      final result = await methodChannel.invokeMethod<bool>(
        'cancelScheduledLaunch',
      );
      return result ?? false;
    } on PlatformException catch (e) {
      debugPrint('Error cancelling scheduled launch: ${e.message}');
      return false;
    }
  }

  @override
  Future<Map<String, dynamic>> checkPermissions() async {
    try {
      final result = await methodChannel.invokeMethod<Map<Object?, Object?>>(
        'checkPermissions',
      );
      return Map<String, dynamic>.from(result ?? {});
    } on PlatformException catch (e) {
      debugPrint('Error checking permissions: ${e.message}');
      return {
        'hasExactAlarm': false,
        'batteryOptimized': true,
        'canSchedule': false,
      };
    }
  }

  @override
  Future<bool> requestPermissions() async {
    try {
      final result = await methodChannel.invokeMethod<bool>(
        'requestPermissions',
      );
      return result ?? false;
    } on PlatformException catch (e) {
      debugPrint('Error requesting permissions: ${e.message}');
      return false;
    }
  }

  @override
  Future<LaunchStatus?> getCurrentStatus() async {
    try {
      final result = await methodChannel.invokeMethod<Map<Object?, Object?>>(
        'getCurrentStatus',
      );
      if (result == null) return null;
      
      final statusMap = Map<String, dynamic>.from(result);
      return LaunchStatus.fromJson(statusMap);
    } on PlatformException catch (e) {
      debugPrint('Error getting current status: ${e.message}');
      return null;
    }
  }

  @override
  Stream<LaunchStatus> get statusStream {
    _statusController ??= StreamController<LaunchStatus>.broadcast(
      onListen: _startListening,
      onCancel: _stopListening,
    );
    return _statusController!.stream;
  }

  void _startListening() {
    _statusSubscription = eventChannel
        .receiveBroadcastStream()
        .map((dynamic event) {
          if (event is Map) {
            final statusMap = Map<String, dynamic>.from(event);
            return LaunchStatus.fromJson(statusMap);
          }
          throw FormatException('Invalid status event format: $event');
        })
        .listen(
          (LaunchStatus status) {
            _statusController?.add(status);
          },
          onError: (error) {
            debugPrint('Error in status stream: $error');
            _statusController?.addError(error);
          },
        );
  }

  void _stopListening() {
    _statusSubscription?.cancel();
    _statusSubscription = null;
  }

  /// Dispose resources when no longer needed
  void dispose() {
    _stopListening();
    _statusController?.close();
    _statusController = null;
  }
}