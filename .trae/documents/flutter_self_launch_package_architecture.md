# Flutter Self-Launch Package - Technical Architecture Document

## 1. Architecture Design

```mermaid
graph TD
    A[Flutter App UI] --> B[Platform Channel]
    B --> C[Android Native Code]
    C --> D[AlarmManager Service]
    C --> E[Foreground Service]
    D --> F[Broadcast Receiver]
    F --> G[App Launch Intent]
    G --> H[MainActivity]
    
    subgraph "Flutter Layer"
        A
        B
    end
    
    subgraph "Android Native Layer"
        C
        D
        E
        F
    end
    
    subgraph "System Services"
        G
        H
    end
```

## 2. Technology Description

* Frontend: Flutter 3.0+ with Dart 2.17+

* Native Android: Kotlin with Android SDK API 21+

* Platform Integration: Flutter Platform Channels (MethodChannel)

* Scheduling: AlarmManager with exact alarm capabilities

* Background Processing: Foreground Service with WorkManager fallback

* Build System: Gradle with Android Gradle Plugin 7.0+

## 3. Route Definitions

| Route     | Purpose                                                       |
| --------- | ------------------------------------------------------------- |
| /         | Main demo screen with delay input and launch controls         |
| /settings | Configuration screen for permissions and battery optimization |
| /status   | Real-time status monitoring and launch history                |

## 4. API Definitions

### 4.1 Core Flutter API

**Self Launch Method**

```dart
Future<bool> scheduleSelfLaunch(int delaySeconds)
```

Request:

| Param Name   | Param Type | isRequired | Description                     |
| ------------ | ---------- | ---------- | ------------------------------- |
| delaySeconds | int        | true       | Delay time in seconds (1-86400) |

Response:

| Param Name | Param Type | Description                       |
| ---------- | ---------- | --------------------------------- |
| success    | bool       | Whether scheduling was successful |

**Cancel Launch Method**

```dart
Future<bool> cancelScheduledLaunch()
```

Response:

| Param Name | Param Type | Description                         |
| ---------- | ---------- | ----------------------------------- |
| cancelled  | bool       | Whether cancellation was successful |

**Status Stream**

```dart
Stream<LaunchStatus> get statusStream
```

LaunchStatus Model:

```dart
class LaunchStatus {
  final LaunchState state;
  final int? remainingSeconds;
  final String? errorMessage;
  final DateTime? scheduledTime;
}

enum LaunchState {
  idle,
  scheduled,
  executing,
  completed,
  cancelled,
  error
}
```

### 4.2 Platform Channel API

**Schedule Launch**

```
MethodChannel: 'flutter_self_launch'
Method: 'scheduleLaunch'
```

Request:

| Param Name   | Param Type | isRequired | Description               |
| ------------ | ---------- | ---------- | ------------------------- |
| delaySeconds | int        | true       | Delay in seconds          |
| requestId    | String     | true       | Unique request identifier |

Response:

| Param Name | Param Type | Description             |
| ---------- | ---------- | ----------------------- |
| success    | boolean    | Scheduling result       |
| alarmId    | int        | System alarm identifier |

**Permission Check**

```
MethodChannel: 'flutter_self_launch'
Method: 'checkPermissions'
```

Response:

| Param Name       | Param Type | Description                       |
| ---------------- | ---------- | --------------------------------- |
| hasExactAlarm    | boolean    | SCHEDULE\_EXACT\_ALARM permission |
| batteryOptimized | boolean    | Battery optimization status       |
| canSchedule      | boolean    | Overall capability status         |

## 5. Server Architecture Diagram

```mermaid
graph TD
    A[Flutter UI Layer] --> B[Dart Business Logic]
    B --> C[Platform Channel Interface]
    C --> D[Kotlin Plugin Layer]
    D --> E[Android Service Manager]
    E --> F[AlarmManager Wrapper]
    E --> G[Foreground Service]
    F --> H[System AlarmManager]
    G --> I[Background Execution]
    
    subgraph "Flutter Framework"
        A
        B
        C
    end
    
    subgraph "Native Android Plugin"
        D
        E
        F
        G
    end
    
    subgraph "Android System"
        H
        I
    end
```

## 6. Data Model

### 6.1 Data Model Definition

```mermaid
erDiagram
    LAUNCH_REQUEST ||--o{ LAUNCH_EXECUTION : triggers
    LAUNCH_REQUEST {
        string requestId PK
        int delaySeconds
        datetime scheduledTime
        datetime createdAt
        string status
    }
    LAUNCH_EXECUTION {
        string executionId PK
        string requestId FK
        datetime executedAt
        boolean successful
        string errorMessage
    }
    APP_SETTINGS {
        string settingKey PK
        string settingValue
        datetime updatedAt
    }
```

### 6.2 Data Definition Language

**Launch Request Storage (SharedPreferences)**

```kotlin
// Kotlin data classes for local storage
data class LaunchRequest(
    val requestId: String,
    val delaySeconds: Int,
    val scheduledTime: Long,
    val createdAt: Long,
    val status: LaunchStatus
)

data class LaunchExecution(
    val executionId: String,
    val requestId: String,
    val executedAt: Long,
    val successful: Boolean,
    val errorMessage: String?
)

// SharedPreferences keys
const val PREF_ACTIVE_REQUEST = "active_launch_request"
const val PREF_LAUNCH_HISTORY = "launch_execution_history"
const val PREF_APP_SETTINGS = "app_configuration"
```

**Flutter Model Classes**

```dart
// Dart model classes
class LaunchRequest {
  final String requestId;
  final int delaySeconds;
  final DateTime scheduledTime;
  final DateTime createdAt;
  final LaunchStatus status;
  
  const LaunchRequest({
    required this.requestId,
    required this.delaySeconds,
    required this.scheduledTime,
    required this.createdAt,
    required this.status,
  });
  
  Map<String, dynamic> toJson() => {
    'requestId': requestId,
    'delaySeconds': delaySeconds,
    'scheduledTime': scheduledTime.millisecondsSinceEpoch,
    'createdAt': createdAt.millisecondsSinceEpoch,
    'status': status.name,
  };
}
```

## 7. Implementation Strategy

### 7.1 Phase 1: Core Infrastructure

* Set up Flutter plugin structure with platform channels

* Implement basic AlarmManager integration

* Create permission handling system

### 7.2 Phase 2: Scheduling System

* Develop exact alarm scheduling with Android 12+ compatibility

* Implement broadcast receiver for alarm handling

* Add foreground service for reliable background execution

### 7.3 Phase 3: App Launch Logic

* Create app launch intent system

* Implement activity lifecycle management

* Add error handling and retry mechanisms

### 7.4 Phase 4: Flutter Integration

* Develop Flutter API with method channels

* Create status monitoring and callback system

* Build demo application with UI components

### 7.5 Testing & Validation

* Test across multiple Android versions and devices

* Validate battery optimization scenarios

* Performance testing and optimization

