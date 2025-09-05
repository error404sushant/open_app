import 'launch_status.dart';

/// Represents a request to schedule an app launch
class LaunchRequest {
  /// Unique identifier for this request
  final String requestId;
  
  /// Delay time in seconds before launch
  final int delaySeconds;
  
  /// Scheduled time for the launch
  final DateTime scheduledTime;
  
  /// Time when the request was created
  final DateTime createdAt;
  
  /// Current status of the launch request
  final LaunchStatus status;

  const LaunchRequest({
    required this.requestId,
    required this.delaySeconds,
    required this.scheduledTime,
    required this.createdAt,
    required this.status,
  });

  /// Create LaunchRequest from JSON map
  factory LaunchRequest.fromJson(Map<String, dynamic> json) {
    return LaunchRequest(
      requestId: json['requestId'] as String,
      delaySeconds: json['delaySeconds'] as int,
      scheduledTime: DateTime.fromMillisecondsSinceEpoch(
        json['scheduledTime'] as int,
      ),
      createdAt: DateTime.fromMillisecondsSinceEpoch(
        json['createdAt'] as int,
      ),
      status: LaunchStatus.fromJson(
        json['status'] as Map<String, dynamic>,
      ),
    );
  }

  /// Convert LaunchRequest to JSON map
  Map<String, dynamic> toJson() {
    return {
      'requestId': requestId,
      'delaySeconds': delaySeconds,
      'scheduledTime': scheduledTime.millisecondsSinceEpoch,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'status': status.toJson(),
    };
  }

  /// Create a copy of this request with updated values
  LaunchRequest copyWith({
    String? requestId,
    int? delaySeconds,
    DateTime? scheduledTime,
    DateTime? createdAt,
    LaunchStatus? status,
  }) {
    return LaunchRequest(
      requestId: requestId ?? this.requestId,
      delaySeconds: delaySeconds ?? this.delaySeconds,
      scheduledTime: scheduledTime ?? this.scheduledTime,
      createdAt: createdAt ?? this.createdAt,
      status: status ?? this.status,
    );
  }

  @override
  String toString() {
    return 'LaunchRequest(requestId: $requestId, delaySeconds: $delaySeconds, '
        'scheduledTime: $scheduledTime, createdAt: $createdAt, status: $status)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is LaunchRequest &&
        other.requestId == requestId &&
        other.delaySeconds == delaySeconds &&
        other.scheduledTime == scheduledTime &&
        other.createdAt == createdAt &&
        other.status == status;
  }

  @override
  int get hashCode {
    return Object.hash(
      requestId,
      delaySeconds,
      scheduledTime,
      createdAt,
      status,
    );
  }
}