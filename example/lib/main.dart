import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_self_launch/flutter_self_launch.dart';
import 'dart:async';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Self Launch Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const MyHomePage(title: 'Flutter Self Launch Demo'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  final TextEditingController _delayController = TextEditingController(text: '30');
  LaunchStatus? _currentStatus;
  Map<String, dynamic>? _permissions;
  StreamSubscription<LaunchStatus>? _statusSubscription;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _checkPermissions();
    _getCurrentStatus();
    _listenToStatusUpdates();
  }

  @override
  void dispose() {
    _statusSubscription?.cancel();
    _delayController.dispose();
    super.dispose();
  }

  void _listenToStatusUpdates() {
    _statusSubscription = FlutterSelfLaunch.statusStream.listen(
      (LaunchStatus status) {
        setState(() {
          _currentStatus = status;
        });
      },
      onError: (error) {
        _showSnackBar('Status stream error: $error', isError: true);
      },
    );
  }

  Future<void> _checkPermissions() async {
    try {
      final permissions = await FlutterSelfLaunch.checkPermissions();
      setState(() {
        _permissions = permissions;
      });
    } catch (e) {
      _showSnackBar('Error checking permissions: $e', isError: true);
    }
  }

  Future<void> _getCurrentStatus() async {
    try {
      final status = await FlutterSelfLaunch.getCurrentStatus();
      setState(() {
        _currentStatus = status;
      });
    } catch (e) {
      _showSnackBar('Error getting status: $e', isError: true);
    }
  }

  Future<void> _requestPermissions() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final granted = await FlutterSelfLaunch.requestPermissions();
      if (granted) {
        _showSnackBar('Permissions granted successfully!');
      } else {
        _showSnackBar('Some permissions were not granted', isError: true);
      }
      await _checkPermissions();
    } catch (e) {
      _showSnackBar('Error requesting permissions: $e', isError: true);
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _scheduleLaunch() async {
    final delayText = _delayController.text.trim();
    if (delayText.isEmpty) {
      _showSnackBar('Please enter a delay time', isError: true);
      return;
    }

    final delaySeconds = int.tryParse(delayText);
    if (delaySeconds == null || delaySeconds < 1 || delaySeconds > 86400) {
      _showSnackBar('Delay must be between 1 and 86400 seconds', isError: true);
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final success = await FlutterSelfLaunch.scheduleWithPermissionCheck(delaySeconds);
      if (success) {
        _showSnackBar('Launch scheduled for $delaySeconds seconds!');
        await _getCurrentStatus();
      } else {
        _showSnackBar('Failed to schedule launch', isError: true);
      }
    } catch (e) {
      _showSnackBar('Error scheduling launch: $e', isError: true);
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _cancelLaunch() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final success = await FlutterSelfLaunch.cancelScheduledLaunch();
      if (success) {
        _showSnackBar('Launch cancelled successfully!');
        await _getCurrentStatus();
      } else {
        _showSnackBar('Failed to cancel launch', isError: true);
      }
    } catch (e) {
      _showSnackBar('Error cancelling launch: $e', isError: true);
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  Widget _buildPermissionStatus() {
    if (_permissions == null) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(16.0),
          child: Text('Checking permissions...'),
        ),
      );
    }

    final hasExactAlarm = _permissions!['hasExactAlarm'] ?? false;
    final batteryOptimized = _permissions!['batteryOptimized'] ?? true;
    final canSchedule = _permissions!['canSchedule'] ?? false;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Permission Status',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            _buildPermissionRow('Exact Alarm Permission', hasExactAlarm),
            _buildPermissionRow('Battery Optimization Disabled', !batteryOptimized),
            _buildPermissionRow('Can Schedule Launches', canSchedule),
            const SizedBox(height: 16),
            if (!canSchedule)
              ElevatedButton(
                onPressed: _isLoading ? null : _requestPermissions,
                child: const Text('Request Permissions'),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildPermissionRow(String label, bool granted) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          Icon(
            granted ? Icons.check_circle : Icons.cancel,
            color: granted ? Colors.green : Colors.red,
            size: 20,
          ),
          const SizedBox(width: 8),
          Expanded(child: Text(label)),
        ],
      ),
    );
  }

  Widget _buildCurrentStatus() {
    if (_currentStatus == null) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(16.0),
          child: Text('No active launch request'),
        ),
      );
    }

    final status = _currentStatus!;
    Color statusColor;
    IconData statusIcon;

    switch (status.state) {
      case LaunchState.scheduled:
        statusColor = Colors.orange;
        statusIcon = Icons.schedule;
        break;
      case LaunchState.executing:
        statusColor = Colors.blue;
        statusIcon = Icons.play_arrow;
        break;
      case LaunchState.completed:
        statusColor = Colors.green;
        statusIcon = Icons.check_circle;
        break;
      case LaunchState.cancelled:
        statusColor = Colors.grey;
        statusIcon = Icons.cancel;
        break;
      case LaunchState.error:
        statusColor = Colors.red;
        statusIcon = Icons.error;
        break;
      default:
        statusColor = Colors.grey;
        statusIcon = Icons.info;
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(statusIcon, color: statusColor),
                const SizedBox(width: 8),
                Text(
                  'Status: ${status.state.name.toUpperCase()}',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: statusColor,
                  ),
                ),
              ],
            ),
            if (status.remainingSeconds != null) ...[
              const SizedBox(height: 8),
              Text(
                'Time remaining: ${status.remainingSeconds} seconds',
                style: const TextStyle(fontSize: 14),
              ),
            ],
            if (status.scheduledTime != null) ...[
              const SizedBox(height: 8),
              Text(
                'Scheduled for: ${status.scheduledTime}',
                style: const TextStyle(fontSize: 14),
              ),
            ],
            if (status.errorMessage != null) ...[
              const SizedBox(height: 8),
              Text(
                'Error: ${status.errorMessage}',
                style: const TextStyle(fontSize: 14, color: Colors.red),
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              _checkPermissions();
              _getCurrentStatus();
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildPermissionStatus(),
            const SizedBox(height: 16),
            _buildCurrentStatus(),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Schedule Launch',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _delayController,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: const InputDecoration(
                        labelText: 'Delay (seconds)',
                        hintText: 'Enter delay between 1 and 86400 seconds',
                        border: OutlineInputBorder(),
                        suffixText: 'seconds',
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton(
                            onPressed: _isLoading ? null : _scheduleLaunch,
                            child: _isLoading
                                ? const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(strokeWidth: 2),
                                  )
                                : const Text('Schedule Launch'),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: _isLoading ? null : _cancelLaunch,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red,
                              foregroundColor: Colors.white,
                            ),
                            child: const Text('Cancel Launch'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Quick Actions',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        ElevatedButton(
                          onPressed: () {
                            _delayController.text = '10';
                          },
                          child: const Text('10s'),
                        ),
                        ElevatedButton(
                          onPressed: () {
                            _delayController.text = '30';
                          },
                          child: const Text('30s'),
                        ),
                        ElevatedButton(
                          onPressed: () {
                            _delayController.text = '60';
                          },
                          child: const Text('1m'),
                        ),
                        ElevatedButton(
                          onPressed: () {
                            _delayController.text = '300';
                          },
                          child: const Text('5m'),
                        ),
                        ElevatedButton(
                          onPressed: () {
                            _delayController.text = '600';
                          },
                          child: const Text('10m'),
                        ),
                      ],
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