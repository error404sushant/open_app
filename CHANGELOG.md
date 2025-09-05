# Changelog

All notable changes to the Flutter Self Launch package will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.0.0] - 2024-01-15

### Added
- Initial release of Flutter Self Launch package
- Core self-launch functionality using Android AlarmManager
- Platform channel communication between Flutter and Android
- Comprehensive permission handling for Android 12+ exact alarms
- Battery optimization bypass guidance
- Foreground service for reliable background execution
- Broadcast receiver for handling scheduled app launches
- Real-time status updates via event streams
- Boot-completed receiver for persistent scheduling
- Complete demo application with UI controls
- Comprehensive documentation and setup instructions

### Features
- **Schedule Launch**: Schedule app to launch after specified delay (1-86400 seconds)
- **Cancel Launch**: Cancel any currently scheduled launch
- **Permission Management**: Check and request necessary Android permissions
- **Status Tracking**: Real-time status updates with remaining time
- **Error Handling**: Comprehensive error reporting and handling
- **Stream Support**: Listen to status changes via Dart streams
- **Convenience Methods**: Helper methods for common use cases

### Platform Support
- **Android**: Full support for API level 21+ (Android 5.0+)
- **iOS**: Not supported (iOS does not allow background app launching)

### Technical Implementation
- **Flutter Plugin Architecture**: Modern plugin structure with null safety
- **Kotlin Native Code**: Android implementation in Kotlin
- **AlarmManager Integration**: Uses Android AlarmManager for precise timing
- **Foreground Service**: Ensures reliable execution in background
- **Permission Helper**: Dedicated class for Android 12+ permission handling
- **Status Manager**: Centralized status tracking and updates
- **Event Channels**: Real-time communication between platforms

### Dependencies
- Flutter SDK: >=3.13.0
- Dart SDK: >=3.1.0 <4.0.0
- Android: API level 21+ (Android 5.0+)
- Target SDK: 34 (Android 14)

### Documentation
- Complete README with installation and usage instructions
- API reference documentation
- Example application with comprehensive UI
- Troubleshooting guide
- Testing guidelines
- Permission handling best practices

### Example App Features
- Permission status display
- Delay input with validation
- Quick action buttons (10s, 30s, 1m, 5m, 10m)
- Real-time status updates
- Schedule and cancel controls
- Error handling and user feedback
- Responsive Material Design UI

### Android Manifest Requirements
- SCHEDULE_EXACT_ALARM permission
- USE_EXACT_ALARM permission
- WAKE_LOCK permission
- RECEIVE_BOOT_COMPLETED permission
- FOREGROUND_SERVICE permissions
- POST_NOTIFICATIONS permission
- REQUEST_IGNORE_BATTERY_OPTIMIZATIONS permission

### Known Limitations
- Android only (iOS does not support background app launching)
- Requires user interaction for Android 12+ exact alarm permissions
- Subject to system doze mode and battery optimization policies
- May show persistent notification during foreground service execution

### Testing
- Comprehensive test coverage for core functionality
- Example app for manual testing
- Permission flow testing
- Background execution testing
- Error handling validation
- Status update verification

---

## Future Releases

### Planned Features for v1.1.0
- [ ] Recurring launch schedules
- [ ] Multiple simultaneous launch requests
- [ ] Custom notification configurations
- [ ] Enhanced error reporting
- [ ] Performance optimizations

### Planned Features for v1.2.0
- [ ] Launch with custom data payload
- [ ] Integration with Flutter local notifications
- [ ] Advanced scheduling options (specific time, date)
- [ ] Launch analytics and reporting

### Long-term Roadmap
- [ ] Work profile support
- [ ] Enhanced battery optimization handling
- [ ] Custom launch intents
- [ ] Integration with system scheduler
- [ ] Advanced permission management UI

---

## Contributing

We welcome contributions! Please see our contributing guidelines for more information.

## Support

For issues, feature requests, or questions, please use our GitHub issue tracker.