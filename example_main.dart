// Example main.dart for YOUR Flutter project
// Copy this code to your own project's lib/main.dart and modify as needed

import 'package:flutter/material.dart';
import 'package:flutter_self_launch/flutter_self_launch.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Your App with Self Launch',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: MyHomePage(title: 'Self Launch Demo'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  MyHomePage({Key? key, required this.title}) : super(key: key);
  final String title;

  @override
  _MyHomePageState createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  final FlutterSelfLaunch _flutterSelfLaunch = FlutterSelfLaunch();
  String _status = 'Not scheduled';
  int _delaySeconds = 30;
  final TextEditingController _delayController = TextEditingController(text: '30');

  @override
  void initState() {
    super.initState();
    _checkLaunchStatus();
    _setupLaunchListener();
  }

  void _setupLaunchListener() {
    // Listen to launch status changes
    _flutterSelfLaunch.onLaunchStatusChanged.listen((status) {
      if (mounted) {
        setState(() {
          _status = status;
        });
      }
    });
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
      // Parse delay from text field
      _delaySeconds = int.tryParse(_delayController.text) ?? 30;
      
      // Check permissions first (required for Android 12+)
      final hasPermission = await _flutterSelfLaunch.checkExactAlarmPermission();
      if (!hasPermission) {
        final granted = await _flutterSelfLaunch.requestExactAlarmPermission();
        if (!granted) {
          _showMessage('Exact alarm permission is required for self-launch');
          return;
        }
      }

      // Schedule the launch
      final result = await _flutterSelfLaunch.scheduleSelfLaunch(_delaySeconds);
      if (result) {
        setState(() {
          _status = 'Scheduled for $_delaySeconds seconds';
        });
        _showMessage('Self-launch scheduled successfully!');
      } else {
        _showMessage('Failed to schedule self-launch');
      }
    } catch (e) {
      _showMessage('Error: $e');
    }
  }

  Future<void> _cancelLaunch() async {
    try {
      final result = await _flutterSelfLaunch.cancelSelfLaunch();
      if (result) {
        setState(() {
          _status = 'Cancelled';
        });
        _showMessage('Self-launch cancelled');
      } else {
        _showMessage('Failed to cancel self-launch');
      }
    } catch (e) {
      _showMessage('Error: $e');
    }
  }

  void _showMessage(String message) {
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
        title: Text(widget.title),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Icon(
              Icons.schedule,
              size: 64,
              color: Colors.blue,
            ),
            SizedBox(height: 20),
            Text(
              'Launch Status:',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                _status,
                style: TextStyle(fontSize: 18, color: Colors.blue[800]),
                textAlign: TextAlign.center,
              ),
            ),
            SizedBox(height: 30),
            Text(
              'Delay (seconds):',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Container(
              width: 120,
              child: TextField(
                controller: _delayController,
                keyboardType: TextInputType.number,
                textAlign: TextAlign.center,
                decoration: InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: '30',
                ),
              ),
            ),
            SizedBox(height: 30),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton.icon(
                  onPressed: _scheduleLaunch,
                  icon: Icon(Icons.play_arrow),
                  label: Text('Schedule'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: _cancelLaunch,
                  icon: Icon(Icons.stop),
                  label: Text('Cancel'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
            SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: _checkLaunchStatus,
              icon: Icon(Icons.refresh),
              label: Text('Check Status'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
              ),
            ),
            SizedBox(height: 30),
            Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.orange[50],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.orange[200]!),
              ),
              child: Column(
                children: [
                  Icon(Icons.info, color: Colors.orange[800]),
                  SizedBox(height: 8),
                  Text(
                    'How to test:',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.orange[800],
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    '1. Set delay (e.g., 10 seconds)\n'
                    '2. Tap "Schedule"\n'
                    '3. Close the app completely\n'
                    '4. Wait for the delay time\n'
                    '5. App should launch automatically',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.orange[700],
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _delayController.dispose();
    super.dispose();
  }
}

// INTEGRATION NOTES:
// 1. Make sure you've added the dependency to pubspec.yaml
// 2. Update your AndroidManifest.xml with required permissions
// 3. Test on a physical device for best results
// 4. Check INTEGRATION_GUIDE.md for complete setup instructions