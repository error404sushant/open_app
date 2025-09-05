# Quick Start Guide - Simple App Scheduler

## 🚀 5-Minute Setup

### 1. Copy Files (2 minutes)

**Copy these 3 files to your Flutter project:**

```bash
# Copy Dart interface
cp lib/simple_app_scheduler.dart YOUR_PROJECT/lib/

# Copy Kotlin files (adjust package path)
cp android/SimpleAppScheduler.kt YOUR_PROJECT/android/app/src/main/kotlin/com/yourpackage/
cp android/SimpleAppSchedulerPlugin.kt YOUR_PROJECT/android/app/src/main/kotlin/com/yourpackage/
```

### 2. Update AndroidManifest.xml (1 minute)

**Add to `android/app/src/main/AndroidManifest.xml`:**

```xml
<!-- Add permissions before <application> -->
<uses-permission android:name="android.permission.WAKE_LOCK" />
<uses-permission android:name="android.permission.SCHEDULE_EXACT_ALARM" />

<!-- Add receiver inside <application> -->
<receiver android:name=".LaunchReceiver" android:exported="false">
    <intent-filter>
        <action android:name="com.example.simple_app_scheduler.LAUNCH_APP" />
    </intent-filter>
</receiver>
```

### 3. Register Plugin (1 minute)

**Update `MainActivity.kt`:**

```kotlin
class MainActivity: FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        flutterEngine.plugins.add(SimpleAppSchedulerPlugin()) // Add this line
    }
}
```

### 4. Update Package Names (1 minute)

**Replace `com.example.simple_app_scheduler` with your package name in:**
- `SimpleAppScheduler.kt` (line 15)
- `LaunchReceiver.kt` (line 85)
- `AndroidManifest.xml` (receiver action)

## ✅ Test It

```dart
import 'simple_app_scheduler.dart';

// Schedule app to launch in 30 seconds
SimpleAppScheduler.scheduleAppLaunch(30);

// Close app completely and wait!
```

## 🔧 Troubleshooting

**App doesn't launch?**
- Check exact alarm permission (Android 12+)
- Verify package names match
- Disable battery optimization for your app

**Permission denied?**
```dart
// Check and request permission
bool hasPermission = await SimpleAppScheduler.hasAlarmPermission();
if (!hasPermission) {
  await SimpleAppScheduler.requestAlarmPermission();
}
```

**That's it! Your app can now schedule itself to launch from terminated state.**

---

### File Structure After Setup
```
your_project/
├── lib/
│   ├── main.dart
│   └── simple_app_scheduler.dart          ← Added
└── android/
    ├── app/src/main/
    │   ├── AndroidManifest.xml             ← Modified
    │   └── kotlin/com/yourpackage/
    │       ├── MainActivity.kt             ← Modified
    │       ├── SimpleAppScheduler.kt       ← Added
    │       └── SimpleAppSchedulerPlugin.kt ← Added
```

### Minimal Usage Example
```dart
ElevatedButton(
  onPressed: () async {
    bool success = await SimpleAppScheduler.scheduleAppLaunch(60);
    print(success ? 'Scheduled!' : 'Failed!');
  },
  child: Text('Launch in 60 seconds'),
)