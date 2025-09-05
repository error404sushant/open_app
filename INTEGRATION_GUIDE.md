# Flutter Self Launch - Integration Guide

This guide will help you integrate the `flutter_self_launch` package into your own Flutter project (not the example).

## Step 1: Add Package as Local Dependency

### Option A: Local Path Dependency (Recommended for Development)

In your Flutter project's `pubspec.yaml`, add the package as a local dependency:

```yaml
dependencies:
  flutter:
    sdk: flutter
  # Add this line - adjust the path to where you have the flutter_self_launch package
  flutter_self_launch:
    path: ../open_app  # Path to the flutter_self_launch package directory
```

### Option B: Git Dependency (If hosted on Git)

```yaml
dependencies:
  flutter:
    sdk: flutter
  flutter_self_launch:
    git:
      url: https://github.com/yourusername/flutter_self_launch.git
      ref: main  # or specific branch/tag
```

## Step 2: Install Dependencies

Run the following command in your project directory:

```bash
flutter pub get
```

## Step 3: Android Configuration

### 3.1 Update Android Manifest

Add the following permissions and service declarations to your `android/app/src/main/AndroidManifest.xml`:

```xml
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <!-- Add these permissions -->
    <uses-permission android:name="android.permission.SCHEDULE_EXACT_ALARM" />
    <uses-permission android:name="android.permission.USE_EXACT_ALARM" />
    <uses-permission android:name="android.permission.WAKE_LOCK" />
    <uses-permission android:name="android.permission.FOREGROUND_SERVICE" />
    <uses-permission android:name="android.permission.POST_NOTIFICATIONS" />

    <application
        android:label="your_app_name"
        android:name="${applicationName}"
        android:icon="@mipmap/ic_launcher">
        
        <!-- Your existing activity -->
        <activity
            android:name=".MainActivity"
            android:exported="true"
            android:launchMode="singleTop"
            android:theme="@style/LaunchTheme"
            android:configChanges="orientation|keyboardHidden|keyboard|screenSize|smallestScreenSize|locale|layoutDirection|fontScale|screenLayout|density|uiMode"
            android:hardwareAccelerated="true"
            android:windowSoftInputMode="adjustResize">
            <!-- Your existing intent filters -->
        </activity>
        
        <!-- Add these service and receiver declarations -->
        <service
            android:name="com.example.flutter_self_launch.SelfLaunchService"
            android:enabled="true"
            android:exported="false"
            android:foregroundServiceType="shortService" />
            
        <receiver
            android:name="com.example.flutter_self_launch.SelfLaunchReceiver"
            android:enabled="true"
            android:exported="false" />
    </application>
</manifest>
```

### 3.2 Update build.gradle (if needed)

Ensure your `android/app/build.gradle` has the minimum SDK version:

```gradle
android {
    compileSdkVersion 34
    
    defaultConfig {
        minSdkVersion 21  // Minimum required
        targetSdkVersion 34
        // ... other configurations
    }
}
```

## Step 4: Import and Use in Your Flutter App

### 4.1 Import the Package

```dart
import 'package:flutter_self_launch/flutter_self_launch.dart';
```

### 4.2 Basic Usage Example

```dart
import 'package:flutter/material.dart';
import 'package:flutter_self_launch/flutter_self_launch.dart';

class MyHomePage extends StatefulWidget {
  @override
  _MyHomePageState createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  final FlutterSelfLaunch _flutterSelfLaunch = FlutterSelfLaunch();
  String _status = 'Not scheduled';

  @override
  void initState() {
    super.initState();
    _checkLaunchStatus();
  }

  Future<void> _checkLaunchStatus() async {
    try {
      final status = await _flutterSelfLaunch.getLaunchStatus();
      setState(() {
        _status = status;
      });
    } catch (e) {
      print('Error checking launch status: $e');
    }
  }

  Future<void> _scheduleLaunch() async {
    try {
      // Check permissions first
      final hasPermission = await _flutterSelfLaunch.checkExactAlarmPermission();
      if (!hasPermission) {
        await _flutterSelfLaunch.requestExactAlarmPermission();
        return;
      }

      // Schedule launch after 30 seconds
      final result = await _flutterSelfLaunch.scheduleSelfLaunch(30);
      if (result) {
        setState(() {
          _status = 'Scheduled for 30 seconds';
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Self-launch scheduled successfully!')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  Future<void> _cancelLaunch() async {
    try {
      final result = await _flutterSelfLaunch.cancelSelfLaunch();
      if (result) {
        setState(() {
          _status = 'Cancelled';
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Self-launch cancelled')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Flutter Self Launch Demo'),
      ),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Launch Status: $_status',
              style: TextStyle(fontSize: 18),
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: _scheduleLaunch,
              child: Text('Schedule Launch (30s)'),
            ),
            SizedBox(height: 10),
            ElevatedButton(
              onPressed: _cancelLaunch,
              child: Text('Cancel Launch'),
            ),
            SizedBox(height: 10),
            ElevatedButton(
              onPressed: _checkLaunchStatus,
              child: Text('Check Status'),
            ),
          ],
        ),
      ),
    );
  }
}
```

## Step 5: Advanced Usage

### 5.1 Custom Delay

```dart
// Schedule launch after 2 minutes (120 seconds)
await _flutterSelfLaunch.scheduleSelfLaunch(120);
```

### 5.2 Listen to Launch Events

```dart
@override
void initState() {
  super.initState();
  
  // Listen to launch status changes
  _flutterSelfLaunch.onLaunchStatusChanged.listen((status) {
    setState(() {
      _status = status;
    });
  });
}
```

### 5.3 Integration with Notifications

```dart
// Example: Schedule launch when user receives a notification
Future<void> onNotificationReceived() async {
  // Schedule app to launch after 5 seconds
  await _flutterSelfLaunch.scheduleSelfLaunch(5);
}
```

## Troubleshooting

### Common Issues and Solutions

#### 1. "Package not found" Error
- **Solution**: Ensure the path in `pubspec.yaml` is correct and points to the flutter_self_launch directory
- Run `flutter clean` and `flutter pub get`

#### 2. Android Build Errors
- **Solution**: Check that all required permissions are added to AndroidManifest.xml
- Ensure minSdkVersion is at least 21
- Clean and rebuild: `flutter clean && flutter build apk`

#### 3. Permission Denied Errors
- **Solution**: On Android 12+, exact alarm permission must be granted manually
- Use `checkExactAlarmPermission()` and `requestExactAlarmPermission()` methods

#### 4. App Not Launching from Terminated State
- **Solution**: Ensure the service and receiver are properly declared in AndroidManifest.xml
- Check that the app has necessary background execution permissions
- Test on a physical device (emulators may have limitations)

#### 5. "Plugin not registered" Error
- **Solution**: Run `flutter clean` and `flutter pub get`
- Restart your IDE and rebuild the project

### Testing Tips

1. **Test on Physical Device**: Background execution works better on real devices
2. **Check Logs**: Use `flutter logs` or `adb logcat` to see detailed error messages
3. **Battery Optimization**: Disable battery optimization for your app during testing
4. **Permissions**: Always check and request necessary permissions before scheduling

## Complete Example Project Structure

```
your_flutter_project/
├── android/
│   └── app/
│       └── src/
│           └── main/
│               └── AndroidManifest.xml  # Updated with permissions
├── lib/
│   ├── main.dart                        # Your main app file
│   └── pages/
│       └── home_page.dart              # Page using flutter_self_launch
└── pubspec.yaml                        # Updated with dependency
```

That's it! You should now be able to use the flutter_self_launch package in your own Flutter project. Remember to test thoroughly on physical devices for the best results.