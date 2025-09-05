# Flutter Self Launch Package

A Flutter plugin that enables Android apps to schedule and launch themselves at specified times using AlarmManager. This package provides reliable background execution with proper permission handling for Android 12+ devices.

## Features

- ✅ Schedule app launches with precise timing using AlarmManager
- ✅ Android 12+ exact alarm permission handling
- ✅ Battery optimization bypass guidance
- ✅ Foreground service for reliable background execution
- ✅ Real-time status updates via streams
- ✅ Comprehensive permission checking
- ✅ Boot-completed receiver for persistent scheduling
- ✅ Modern Flutter plugin architecture with null safety

## Requirements

- Flutter SDK: >=3.13.0
- Dart SDK: >=3.1.0 <4.0.0
- Android: API level 21+ (Android 5.0+)
- Target SDK: 34 (Android 14)

## Installation

Add this package to your `pubspec.yaml`:

```yaml
dependencies:
  flutter_self_launch: ^1.0.0
```

Run:

```bash
flutter pub get
```

## Android Setup

### 1. Update Android Manifest

Add the following permissions to your `android/app/src/main/AndroidManifest.xml`:

```xml
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <!-- Required permissions -->
    <uses-permission android:name="android.permission.SCHEDULE_EXACT_ALARM" />
    <uses-permission android:name="android.permission.USE_EXACT_ALARM" />
    <uses-permission android:name="android.permission.WAKE_LOCK" />
    <uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED" />
    <uses-permission android:name="android.permission.FOREGROUND_SERVICE" />
    <uses-permission android:name="android.permission.FOREGROUND_SERVICE_SYSTEM_EXEMPTED" />
    <uses-permission android:name="android.permission.POST_NOTIFICATIONS" />
    <uses-permission android:name="android.permission.REQUEST_IGNORE_BATTERY_OPTIMIZATIONS" />
    
    <application>
        <!-- Your existing activity configuration -->
        <activity
            android:name=".MainActivity"
            android:launchMode="singleTop"
            android:exported="true">
            <!-- Add intent filter for self-launch -->
            <intent-filter>
                <action android:name="android.intent.action.VIEW" />
                <category android:name="android.intent.category.DEFAULT" />
                <category android:name="android.intent.category.BROWSABLE" />
                <data android:scheme="flutter_self_launch" />
            </intent-filter>
        </activity>
    </application>
</manifest>
```

### 2. Minimum SDK Version

Ensure your `android/app/build.gradle` has minimum SDK 21:

```gradle
android {
    compileSdkVersion 34
    
    defaultConfig {
        minSdkVersion 21
        targetSdkVersion 34
    }
}
```

## Usage

### Basic Example

```dart
import 'package:flutter_self_launch/flutter_self_launch.dart';

// Check permissions
final permissions = await FlutterSelfLaunch.checkPermissions();
if (!permissions['canSchedule']) {
  // Request permissions
  await FlutterSelfLaunch.requestPermissions();
}

// Schedule app launch in 30 seconds
final success = await FlutterSelfLaunch.scheduleLaunch(30);
if (success) {
  print('Launch scheduled successfully!');
}

// Get current status
final status = await FlutterSelfLaunch.getCurrentStatus();
print('Current state: ${status.state}');
print('Remaining time: ${status.remainingSeconds} seconds');

// Listen to status updates
FlutterSelfLaunch.statusStream.listen((LaunchStatus status) {
  print('Status updated: ${status.state}');
});

// Cancel scheduled launch
final cancelled = await FlutterSelfLaunch.cancelScheduledLaunch();
```

### Advanced Usage with Permission Handling

```dart
import 'package:flutter_self_launch/flutter_self_launch.dart';

class SelfLaunchManager {
  static Future<bool> scheduleWithPermissionCheck(int delaySeconds) async {
    try {
      // Check current permissions
      final permissions = await FlutterSelfLaunch.checkPermissions();
      
      if (!permissions['canSchedule']) {
        print('Missing permissions. Requesting...');
        
        // Request permissions
        final granted = await FlutterSelfLaunch.requestPermissions();
        if (!granted) {
          print('Permissions not granted');
          return false;
        }
        
        // Wait a moment and check again
        await Future.delayed(Duration(seconds: 1));
        final updatedPermissions = await FlutterSelfLaunch.checkPermissions();
        
        if (!updatedPermissions['canSchedule']) {
          print('Permissions still not sufficient');
          return false;
        }
      }
      
      // Schedule the launch
      return await FlutterSelfLaunch.scheduleLaunch(delaySeconds);
      
    } catch (e) {
      print('Error scheduling launch: $e');
      return false;
    }
  }
}

// Usage
final success = await SelfLaunchManager.scheduleWithPermissionCheck(60);
```

## API Reference

### Methods

#### `scheduleLaunch(int delaySeconds)`
Schedules the app to launch after the specified delay.
- **Parameters**: `delaySeconds` - Delay in seconds (1-86400)
- **Returns**: `Future<bool>` - Success status
- **Throws**: `PlatformException` on permission or scheduling errors

#### `cancelScheduledLaunch()`
Cancels any currently scheduled launch.
- **Returns**: `Future<bool>` - Success status

#### `checkPermissions()`
Checks current permission status.
- **Returns**: `Future<Map<String, dynamic>>` with keys:
  - `hasExactAlarm`: Exact alarm permission status
  - `batteryOptimized`: Battery optimization status
  - `canSchedule`: Overall ability to schedule launches
  - `androidVersion`: Current Android API level

#### `requestPermissions()`
Requests necessary permissions from the user.
- **Returns**: `Future<bool>` - Whether permissions were granted

#### `getCurrentStatus()`
Gets the current launch status.
- **Returns**: `Future<LaunchStatus>` - Current status object

#### `scheduleWithPermissionCheck(int delaySeconds)`
Convenience method that checks permissions before scheduling.
- **Parameters**: `delaySeconds` - Delay in seconds
- **Returns**: `Future<bool>` - Success status

### Streams

#### `statusStream`
Provides real-time updates on launch status.
- **Type**: `Stream<LaunchStatus>`
- **Usage**: Listen for status changes during scheduling and execution

### Models

#### `LaunchStatus`
```dart
class LaunchStatus {
  final LaunchState state;           // Current state
  final DateTime? scheduledTime;     // When launch is scheduled
  final int? remainingSeconds;       // Time remaining
  final String? errorMessage;        // Error details if any
}
```

#### `LaunchState`
```dart
enum LaunchState {
  idle,        // No active launch
  scheduled,   // Launch is scheduled
  executing,   // Launch is in progress
  completed,   // Launch completed successfully
  cancelled,   // Launch was cancelled
  error        // Launch failed with error
}
```

#### `LaunchRequest`
```dart
class LaunchRequest {
  final int delaySeconds;           // Delay in seconds
  final DateTime requestTime;       // When request was made
  final DateTime scheduledTime;     // When launch is scheduled
}
```

## Permission Handling

### Android 12+ Requirements

Starting with Android 12 (API level 31), apps need explicit permission to schedule exact alarms:

1. **SCHEDULE_EXACT_ALARM Permission**: Required for precise timing
2. **Battery Optimization Exemption**: Recommended for reliable execution
3. **Notification Permission**: Required for foreground service

### Permission Flow

1. Call `checkPermissions()` to verify current status
2. If permissions are missing, call `requestPermissions()`
3. The system will guide users through the permission dialogs
4. Re-check permissions after user interaction

### Handling Permission Denials

```dart
final permissions = await FlutterSelfLaunch.checkPermissions();

if (!permissions['hasExactAlarm']) {
  // Show explanation to user
  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: Text('Permission Required'),
      content: Text(
        'This app needs permission to schedule exact alarms for '
        'reliable self-launch functionality. Please grant the permission '
        'in the next screen.'
      ),
      actions: [
        TextButton(
          onPressed: () async {
            Navigator.pop(context);
            await FlutterSelfLaunch.requestPermissions();
          },
          child: Text('Grant Permission'),
        ),
      ],
    ),
  );
}
```

## Testing

### Running the Example App

1. Navigate to the example directory:
   ```bash
   cd example
   ```

2. Install dependencies:
   ```bash
   flutter pub get
   ```

3. Run on Android device:
   ```bash
   flutter run
   ```

### Testing Self-Launch Functionality

1. **Grant Permissions**: Use the app to request all necessary permissions
2. **Schedule Short Launch**: Test with 10-30 second delays
3. **Background Test**: Schedule launch, then minimize the app
4. **Permission Test**: Revoke permissions and verify error handling
5. **Cancellation Test**: Schedule and then cancel launches

### Testing Checklist

- [ ] Permissions are properly requested and granted
- [ ] Short delays (10-30 seconds) work reliably
- [ ] App launches from background state
- [ ] Status updates are received in real-time
- [ ] Cancellation works correctly
- [ ] Error handling works for permission denials
- [ ] Battery optimization bypass is offered
- [ ] Notifications appear during foreground service

## Troubleshooting

### Common Issues

#### "Permission denied for exact alarms"
- **Solution**: Ensure `SCHEDULE_EXACT_ALARM` permission is in manifest
- **Android 12+**: User must manually grant permission in system settings

#### "Launch not executing reliably"
- **Solution**: Request battery optimization exemption
- **Check**: Verify foreground service is running during launch

#### "App not launching from background"
- **Solution**: Ensure `launchMode="singleTop"` in activity configuration
- **Check**: Verify intent filters are correctly configured

#### "Status updates not received"
- **Solution**: Ensure proper stream subscription and disposal
- **Check**: Verify event channel is properly initialized

### Debug Mode

Enable debug logging by checking Android logs:

```bash
adb logcat | grep -E "(FlutterSelfLaunch|SelfLaunchReceiver|SelfLaunchService)"
```

### Performance Considerations

- **Battery Usage**: Foreground service runs only during launch execution
- **Memory**: Plugin uses minimal memory footprint
- **Network**: No network requests are made by the plugin
- **Storage**: Minimal shared preferences usage for status tracking

## Limitations

- **Android Only**: iOS does not support background app launching
- **Exact Timing**: Subject to system doze mode and battery optimization
- **User Permissions**: Requires user interaction for Android 12+ permissions
- **Foreground Service**: May show persistent notification during execution

## Contributing

Contributions are welcome! Please read our contributing guidelines and submit pull requests to our GitHub repository.

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Support

For issues and feature requests, please use the GitHub issue tracker.

---

**Note**: This plugin is designed for legitimate use cases such as alarm apps, reminder apps, or scheduled task applications. Please ensure your use case complies with Google Play Store policies regarding background execution.