import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_self_launch/flutter_self_launch.dart';
import 'package:flutter_self_launch/src/flutter_self_launch_platform_interface.dart';
import 'package:flutter_self_launch/src/flutter_self_launch_method_channel.dart';
import 'package:flutter_self_launch/src/models/launch_status.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:flutter/services.dart';

class MockFlutterSelfLaunchPlatform
    with MockPlatformInterfaceMixin
    implements FlutterSelfLaunchPlatform {
  
  bool _hasPermissions = true;
  LaunchStatus? _currentStatus;
  int? _delaySeconds;
  
  @override
  Future<bool> scheduleSelfLaunch(int delaySeconds) async {
    if (!_hasPermissions) {
      throw Exception('Permissions not granted');
    }
    if (delaySeconds < 1 || delaySeconds > 86400) {
      throw Exception('Invalid delay: must be between 1 and 86400 seconds');
    }
    _delaySeconds = delaySeconds;
    _currentStatus = LaunchStatus(
      state: LaunchState.scheduled,
      remainingSeconds: delaySeconds,
      scheduledTime: DateTime.now().add(Duration(seconds: delaySeconds)),
    );
    return true;
  }

  @override
  Future<bool> cancelScheduledLaunch() async {
    _currentStatus = LaunchStatus(
      state: LaunchState.cancelled,
      remainingSeconds: null,
      scheduledTime: null,
    );
    _delaySeconds = null;
    return true;
  }

  @override
  Future<Map<String, dynamic>> checkPermissions() async {
    return {
      'hasExactAlarm': _hasPermissions,
      'batteryOptimized': !_hasPermissions,
      'canSchedule': _hasPermissions,
    };
  }

  @override
  Future<bool> requestPermissions() async {
    _hasPermissions = true;
    return true;
  }

  @override
  Future<LaunchStatus?> getCurrentStatus() async {
    return _currentStatus;
  }

  @override
  Stream<LaunchStatus> get statusStream {
    return Stream.periodic(const Duration(seconds: 1), (count) {
      if (_currentStatus == null || _currentStatus!.state != LaunchState.scheduled) {
        return LaunchStatus(
          state: LaunchState.idle,
          remainingSeconds: null,
          scheduledTime: null,
        );
      }
      
      final remaining = (_delaySeconds ?? 0) - count;
      if (remaining <= 0) {
        _currentStatus = LaunchStatus(
          state: LaunchState.completed,
          remainingSeconds: 0,
          scheduledTime: null,
        );
        return _currentStatus!;
      }
      
      _currentStatus = LaunchStatus(
        state: LaunchState.scheduled,
        remainingSeconds: remaining,
        scheduledTime: DateTime.now().add(Duration(seconds: remaining)),
      );
      return _currentStatus!;
    }).take(100); // Limit for testing
  }
  
  // Helper methods for testing
  void setPermissions(bool hasPermissions) {
    _hasPermissions = hasPermissions;
  }
  
  void reset() {
    _hasPermissions = true;
    _currentStatus = null;
    _delaySeconds = null;
  }
}

void main() {
  final FlutterSelfLaunchPlatform initialPlatform = FlutterSelfLaunchPlatform.instance;

  group('FlutterSelfLaunch', () {
    late MockFlutterSelfLaunchPlatform fakePlatform;

    setUp(() {
      fakePlatform = MockFlutterSelfLaunchPlatform();
      FlutterSelfLaunchPlatform.instance = fakePlatform;
    });

    tearDown(() {
      fakePlatform.reset();
    });

    tearDownAll(() {
      FlutterSelfLaunchPlatform.instance = initialPlatform;
    });

    group('LaunchStatus Model', () {
      test('creates valid LaunchStatus', () {
        final status = LaunchStatus(
          state: LaunchState.scheduled,
          remainingSeconds: 30,
          scheduledTime: DateTime.now(),
        );
        expect(status.state, LaunchState.scheduled);
        expect(status.remainingSeconds, 30);
        expect(status.scheduledTime, isA<DateTime>());
      });

      test('JSON serialization works correctly', () {
        final status = LaunchStatus(
          state: LaunchState.scheduled,
          remainingSeconds: 60,
          scheduledTime: DateTime.now(),
        );
        final json = status.toJson();
        final restored = LaunchStatus.fromJson(json);
        
        expect(restored.state, status.state);
        expect(restored.remainingSeconds, status.remainingSeconds);
        expect(restored.scheduledTime?.millisecondsSinceEpoch, 
               status.scheduledTime?.millisecondsSinceEpoch);
      });

      test('equality comparison works', () {
        final now = DateTime.now();
        final status1 = LaunchStatus(
          state: LaunchState.scheduled,
          remainingSeconds: 30,
          scheduledTime: now,
        );
        final status2 = LaunchStatus(
          state: LaunchState.scheduled,
          remainingSeconds: 30,
          scheduledTime: now,
        );
        final status3 = LaunchStatus(
          state: LaunchState.idle,
          remainingSeconds: null,
          scheduledTime: null,
        );
        
        expect(status1 == status2, isTrue);
        expect(status1 == status3, isFalse);
      });
    });

    group('Permission Management', () {
      test('checkPermissions returns correct status', () async {
        fakePlatform.setPermissions(true);
        final permissions = await FlutterSelfLaunch.checkPermissions();
        expect(permissions['canSchedule'], isTrue);
        
        fakePlatform.setPermissions(false);
        final permissions2 = await FlutterSelfLaunch.checkPermissions();
        expect(permissions2['canSchedule'], isFalse);
      });

      test('requestPermissions works correctly', () async {
        fakePlatform.setPermissions(false);
        var permissions = await FlutterSelfLaunch.checkPermissions();
        expect(permissions['canSchedule'], isFalse);
        
        final result = await FlutterSelfLaunch.requestPermissions();
        expect(result, isTrue);
        
        permissions = await FlutterSelfLaunch.checkPermissions();
        expect(permissions['canSchedule'], isTrue);
      });
    });

    group('Launch Scheduling', () {
      test('scheduleSelfLaunch works with valid parameters', () async {
        final result = await FlutterSelfLaunch.scheduleSelfLaunch(30);
        expect(result, isTrue);
        
        final status = await FlutterSelfLaunch.getCurrentStatus();
        expect(status?.state, LaunchState.scheduled);
        expect(status?.remainingSeconds, 30);
      });

      test('scheduleSelfLaunch fails without permissions', () async {
        fakePlatform.setPermissions(false);
        
        expect(
          () => FlutterSelfLaunch.scheduleSelfLaunch(30),
          throwsException,
        );
      });

      test('scheduleSelfLaunch validates delay range', () async {
        expect(
          () => FlutterSelfLaunch.scheduleSelfLaunch(0),
          throwsA(isA<ArgumentError>()),
        );
        
        expect(
          () => FlutterSelfLaunch.scheduleSelfLaunch(86401),
          throwsA(isA<ArgumentError>()),
        );
      });

      test('cancelScheduledLaunch works correctly', () async {
        await FlutterSelfLaunch.scheduleSelfLaunch(60);
        var status = await FlutterSelfLaunch.getCurrentStatus();
        expect(status?.state, LaunchState.scheduled);
        
        final result = await FlutterSelfLaunch.cancelScheduledLaunch();
        expect(result, isTrue);
        
        status = await FlutterSelfLaunch.getCurrentStatus();
        expect(status?.state, LaunchState.cancelled);
      });
    });



    group('Status Management', () {
      test('getCurrentStatus returns null when not scheduled', () async {
        final status = await FlutterSelfLaunch.getCurrentStatus();
        expect(status, isNull);
      });

      test('getCurrentStatus returns correct data when scheduled', () async {
        await FlutterSelfLaunch.scheduleSelfLaunch(120);
        final status = await FlutterSelfLaunch.getCurrentStatus();
        
        expect(status?.state, LaunchState.scheduled);
        expect(status?.remainingSeconds, 120);
        expect(status?.scheduledTime, isNotNull);
      });
    });

    group('Status Stream', () {
      test('statusStream emits correct initial state', () async {
        final stream = FlutterSelfLaunch.statusStream;
        final firstEvent = await stream.first;
        
        expect(firstEvent.state, LaunchState.idle);
        expect(firstEvent.remainingSeconds, isNull);
      });

      test('statusStream emits updates after scheduling', () async {
        await FlutterSelfLaunch.scheduleSelfLaunch(5);
        
        final stream = FlutterSelfLaunch.statusStream;
        final events = await stream.take(3).toList();
        
        expect(events.length, 3);
        expect(events[0].state, LaunchState.scheduled);
        expect(events[0].remainingSeconds, greaterThan(0));
      });
    });

    group('Error Handling', () {
      test('handles platform exceptions gracefully', () async {
        fakePlatform.setPermissions(false);
        
        expect(
          () => FlutterSelfLaunch.scheduleSelfLaunch(30),
          throwsA(isA<Exception>()),
        );
      });

      test('validates input parameters', () async {
        expect(
          () => FlutterSelfLaunch.scheduleSelfLaunch(-1),
          throwsA(isA<ArgumentError>()),
        );
        
        expect(
          () => FlutterSelfLaunch.scheduleSelfLaunch(100000),
          throwsA(isA<ArgumentError>()),
        );
      });
    });
  });

  group('MethodChannelFlutterSelfLaunch', () {
    MethodChannelFlutterSelfLaunch platform = MethodChannelFlutterSelfLaunch();
    const MethodChannel channel = MethodChannel('flutter_self_launch');

    TestWidgetsFlutterBinding.ensureInitialized();

    setUp(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
        channel,
        (MethodCall methodCall) async {
          switch (methodCall.method) {
            case 'checkPermissions':
              return {
                'hasExactAlarm': true,
                'batteryOptimized': false,
                'canSchedule': true,
              };
            case 'requestPermissions':
              return true;
            case 'scheduleSelfLaunch':
              return true;
            case 'cancelScheduledLaunch':
              return true;
            case 'getCurrentStatus':
              return null;
            default:
              return null;
          }
        },
      );
    });

    tearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null);
    });

    test('checkPermissions calls correct method', () async {
      final permissions = await platform.checkPermissions();
      expect(permissions['canSchedule'], isTrue);
    });

    test('requestPermissions calls correct method', () async {
      expect(await platform.requestPermissions(), isTrue);
    });

    test('scheduleSelfLaunch calls correct method with parameters', () async {
      expect(await platform.scheduleSelfLaunch(30), isTrue);
    });

    test('cancelScheduledLaunch calls correct method', () async {
      expect(await platform.cancelScheduledLaunch(), isTrue);
    });

    test('getCurrentStatus calls correct method', () async {
      final status = await platform.getCurrentStatus();
      expect(status, isNull);
    });


  });
}