# Simple App Scheduler - Standalone Module

A minimal, standalone Flutter module for scheduling app launches using only AlarmManager. No foreground services or complex dependencies required.

## Features

- ✅ Minimal implementation using only AlarmManager
- ✅ No foreground services required
- ✅ Works from terminated app state
- ✅ Simple Flutter interface
- ✅ Easy integration into any Flutter project
- ✅ Handles Android 12+ exact alarm permissions

## Quick Integration

### Step 1: Copy Files to Your Project

Copy these files to your Flutter project:

```
your_flutter_project/
├── lib/
│   └── simple_app_scheduler.dart          # Copy this file
└── android/
    └── app/src/main/kotlin/
        └── com/yourpackage/
            ├── SimpleAppScheduler.kt      # Copy this file
            └── SimpleAppSchedulerPlugin.kt # Copy this file
```

### Step 2: Update Android Manifest

Add these permissions and receiver to your `android/app/src/main/AndroidManifest.xml`:

```xml
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    
    <!-- Add these permissions -->
    <uses-permission android:name="android.permission.WAKE_LOCK" />
    <uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED" />
    <uses-permission android:name="android.permission.SCHEDULE_EXACT_ALARM" />
    <uses-permission android:name="android.permission.USE_EXACT_ALARM" />

    <application>
        <!-- Add this receiver -->
        <receiver android:name=".LaunchReceiver"
            android:enabled="true"
            android:exported="false">
            <intent-filter>
                <action android:name="com.example.simple_app_scheduler.LAUNCH_APP" />
            </intent-filter>
        </receiver>
    </application>
</manifest>
```

### Step 3: Register Plugin in MainActivity

Update your `android/app/src/main/kotlin/.../MainActivity.kt`:

```kotlin
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity: FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        flutterEngine.plugins.add(SimpleAppSchedulerPlugin())
    }
}
```

### Step 4: Update Package Names

Replace `com.example.simple_app_scheduler` with your app's package name in:
- `SimpleAppScheduler.kt` (ACTION_LAUNCH_APP constant)
- `LaunchReceiver.kt` (intent action check)
- `AndroidManifest.xml` (receiver intent-filter)

## Usage

### Basic Usage

```dart
import 'simple_app_scheduler.dart';

// Schedule app to launch in 30 seconds
bool success = await SimpleAppScheduler.scheduleAppLaunch(30);
if (success) {
  print('App launch scheduled successfully');
}

// Cancel scheduled launch
await SimpleAppScheduler.cancelScheduledLaunch();
```

### Check Permissions (Android 12+)

```dart
// Check if exact alarm permission is granted
bool hasPermission = await SimpleAppScheduler.hasAlarmPermission();

if (!hasPermission) {
  // Request permission (opens system settings)
  await SimpleAppScheduler.requestAlarmPermission();
}
```

### Complete Example

```dart
import 'package:flutter/material.dart';
import 'simple_app_scheduler.dart';

class SchedulerExample extends StatefulWidget {
  @override
  _SchedulerExampleState createState() => _SchedulerExampleState();
}

class _SchedulerExampleState extends State<SchedulerExample> {
  
  Future<void> _scheduleAppLaunch() async {
    // Check permission first (Android 12+)
    bool hasPermission = await SimpleAppScheduler.hasAlarmPermission();
    
    if (!hasPermission) {
      // Show dialog to user
      bool? shouldRequest = await _showPermissionDialog();
      if (shouldRequest == true) {
        await SimpleAppScheduler.requestAlarmPermission();
        return;
      }
    }
    
    // Schedule launch in 60 seconds
    bool success = await SimpleAppScheduler.scheduleAppLaunch(60);
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(success 
          ? 'App will launch in 60 seconds' 
          : 'Failed to schedule launch'),
      ),
    );
  }
  
  Future<bool?> _showPermissionDialog() {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Permission Required'),
        content: Text('This app needs permission to schedule exact alarms. '
                     'You will be taken to system settings.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('Grant Permission'),
          ),
        ],
      ),
    );
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Simple App Scheduler')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton(
              onPressed: _scheduleAppLaunch,
              child: Text('Schedule Launch (60s)'),
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: () async {
                await SimpleAppScheduler.cancelScheduledLaunch();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Scheduled launch cancelled')),
                );
              },
              child: Text('Cancel Scheduled Launch'),
            ),
          ],
        ),
      ),
    );
  }
}
```

## How It Works

1. **AlarmManager**: Uses Android's AlarmManager to schedule exact alarms
2. **BroadcastReceiver**: Receives the alarm broadcast when time expires
3. **App Launch**: Directly launches the app using PackageManager
4. **No Services**: No foreground services or background processing required

## Permissions Explained

- `WAKE_LOCK`: Allows the device to wake up for the alarm
- `RECEIVE_BOOT_COMPLETED`: Maintains alarms after device restart
- `SCHEDULE_EXACT_ALARM`: Required for exact alarms on Android 12+
- `USE_EXACT_ALARM`: Alternative permission for Android 14+

## Limitations

- Only works on Android (iOS requires different approach)
- Requires user permission on Android 12+ for exact alarms
- Alarms may be limited by device battery optimization settings
- Single scheduled launch at a time (cancels previous when scheduling new)

## Troubleshooting

### App doesn't launch
1. Check if exact alarm permission is granted (Android 12+)
2. Verify package name is correct in all files
3. Check if battery optimization is disabled for your app
4. Ensure receiver is properly registered in AndroidManifest.xml

### Permission issues
1. Make sure all required permissions are in AndroidManifest.xml
2. For Android 12+, user must manually grant exact alarm permission
3. Check if your app is whitelisted from battery optimization

### Plugin not found
1. Verify SimpleAppSchedulerPlugin is registered in MainActivity
2. Check that Kotlin files are in correct package directory
3. Ensure package names match throughout all files

## Minimal File Structure

```
your_project/
├── lib/
│   ├── main.dart
│   └── simple_app_scheduler.dart
└── android/
    ├── app/src/main/
    │   ├── AndroidManifest.xml
    │   └── kotlin/com/yourpackage/
    │       ├── MainActivity.kt
    │       ├── SimpleAppScheduler.kt
    │       └── SimpleAppSchedulerPlugin.kt
    └── build.gradle
```

That's it! This minimal setup provides reliable app scheduling without complex dependencies or services.