/// Represents the current state of a launch request
enum LaunchState {
  /// No active launch request
  idle,
  /// Launch has been scheduled
  scheduled,
  /// Launch is currently executing
  executing,
  /// Launch completed successfully
  completed,
  /// Launch was cancelled
  cancelled,
  /// Launch failed with error
  error,
}

/// Status information for a launch request
class LaunchStatus {
  /// Current state of the launch
  final LaunchState state;
  
  /// Remaining seconds until launch (null if not applicable)
  final int? remainingSeconds;
  
  /// Error message if state is error (null otherwise)
  final String? errorMessage;
  
  /// Scheduled time for the launch (null if not scheduled)
  final DateTime? scheduledTime;

  const LaunchStatus({
    required this.state,
    this.remainingSeconds,
    this.errorMessage,
    this.scheduledTime,
  });

  /// Create LaunchStatus from JSON map
  factory LaunchStatus.fromJson(Map<String, dynamic> json) {
    return LaunchStatus(
      state: LaunchState.values.firstWhere(
        (e) => e.name == json['state'],
        orElse: () => LaunchState.idle,
      ),
      remainingSeconds: json['remainingSeconds'] as int?,
      errorMessage: json['errorMessage'] as String?,
      scheduledTime: json['scheduledTime'] != null
          ? DateTime.fromMillisecondsSinceEpoch(json['scheduledTime'] as int)
          : null,
    );
  }

  /// Convert LaunchStatus to JSON map
  Map<String, dynamic> toJson() {
    return {
      'state': state.name,
      'remainingSeconds': remainingSeconds,
      'errorMessage': errorMessage,
      'scheduledTime': scheduledTime?.millisecondsSinceEpoch,
    };
  }

  @override
  String toString() {
    return 'LaunchStatus(state: $state, remainingSeconds: $remainingSeconds, '
        'errorMessage: $errorMessage, scheduledTime: $scheduledTime)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is LaunchStatus &&
        other.state == state &&
        other.remainingSeconds == remainingSeconds &&
        other.errorMessage == errorMessage &&
        other.scheduledTime == scheduledTime;
  }

  @override
  int get hashCode {
    return Object.hash(state, remainingSeconds, errorMessage, scheduledTime);
  }
}