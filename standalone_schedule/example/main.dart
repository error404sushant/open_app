import 'package:flutter/material.dart';
import '../lib/simple_app_scheduler.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Simple App Scheduler Example',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: SchedulerHomePage(),
    );
  }
}

class SchedulerHomePage extends StatefulWidget {
  @override
  _SchedulerHomePageState createState() => _SchedulerHomePageState();
}

class _SchedulerHomePageState extends State<SchedulerHomePage> {
  bool _isScheduled = false;
  int _selectedDelay = 30;
  String _statusMessage = 'No scheduled launch';

  final List<int> _delayOptions = [10, 30, 60, 120, 300]; // seconds

  @override
  void initState() {
    super.initState();
    _checkPermissions();
  }

  Future<void> _checkPermissions() async {
    bool hasPermission = await SimpleAppScheduler.hasAlarmPermission();
    if (!hasPermission) {
      setState(() {
        _statusMessage = 'Exact alarm permission required (Android 12+)';
      });
    }
  }

  Future<void> _scheduleAppLaunch() async {
    // Check permission first
    bool hasPermission = await SimpleAppScheduler.hasAlarmPermission();
    
    if (!hasPermission) {
      bool? shouldRequest = await _showPermissionDialog();
      if (shouldRequest == true) {
        await SimpleAppScheduler.requestAlarmPermission();
        return;
      } else {
        return;
      }
    }
    
    // Schedule the launch
    bool success = await SimpleAppScheduler.scheduleAppLaunch(_selectedDelay);
    
    setState(() {
      if (success) {
        _isScheduled = true;
        _statusMessage = 'App will launch in $_selectedDelay seconds';
      } else {
        _statusMessage = 'Failed to schedule launch';
      }
    });
    
    _showSnackBar(success 
      ? 'Launch scheduled for $_selectedDelay seconds' 
      : 'Failed to schedule launch');
  }

  Future<void> _cancelScheduledLaunch() async {
    await SimpleAppScheduler.cancelScheduledLaunch();
    
    setState(() {
      _isScheduled = false;
      _statusMessage = 'Scheduled launch cancelled';
    });
    
    _showSnackBar('Scheduled launch cancelled');
  }

  Future<bool?> _showPermissionDialog() {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Permission Required'),
        content: Text(
          'This app needs permission to schedule exact alarms. '
          'You will be taken to system settings to grant this permission.'
        ),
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

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Simple App Scheduler'),
        backgroundColor: Colors.blue,
      ),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Status Card
            Card(
              elevation: 4,
              child: Padding(
                padding: EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    Icon(
                      _isScheduled ? Icons.schedule : Icons.schedule_outlined,
                      size: 48,
                      color: _isScheduled ? Colors.green : Colors.grey,
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Status',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      _statusMessage,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
            
            SizedBox(height: 24),
            
            // Delay Selection
            Text(
              'Select Delay (seconds):',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
            SizedBox(height: 8),
            
            Wrap(
              spacing: 8,
              children: _delayOptions.map((delay) {
                return ChoiceChip(
                  label: Text('${delay}s'),
                  selected: _selectedDelay == delay,
                  onSelected: (selected) {
                    if (selected) {
                      setState(() {
                        _selectedDelay = delay;
                      });
                    }
                  },
                );
              }).toList(),
            ),
            
            SizedBox(height: 32),
            
            // Action Buttons
            ElevatedButton.icon(
              onPressed: _isScheduled ? null : _scheduleAppLaunch,
              icon: Icon(Icons.play_arrow),
              label: Text('Schedule Launch ($_selectedDelay s)'),
              style: ElevatedButton.styleFrom(
                padding: EdgeInsets.symmetric(vertical: 12),
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
              ),
            ),
            
            SizedBox(height: 12),
            
            ElevatedButton.icon(
              onPressed: _isScheduled ? _cancelScheduledLaunch : null,
              icon: Icon(Icons.stop),
              label: Text('Cancel Scheduled Launch'),
              style: ElevatedButton.styleFrom(
                padding: EdgeInsets.symmetric(vertical: 12),
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
            ),
            
            SizedBox(height: 32),
            
            // Instructions
            Card(
              color: Colors.blue[50],
              child: Padding(
                padding: EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.info_outline, color: Colors.blue),
                        SizedBox(width: 8),
                        Text(
                          'How to Test',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.blue[800],
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 8),
                    Text(
                      '1. Select a delay time\n'
                      '2. Tap "Schedule Launch"\n'
                      '3. Close the app completely\n'
                      '4. Wait for the scheduled time\n'
                      '5. The app will automatically launch',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.blue[700],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}