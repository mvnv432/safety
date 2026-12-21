# StrideSense

StrideSense is a real-time marathon health monitoring application built with Flutter. It is designed to help marathon officials monitor participants' vital measurements, identify potential health risks and quickly access individual runner observations.

The application consumes continuous and event-based wearable device reports through WebSocket connections and evaluates runner health in real time.

<p align="center">
<img src="docs/marathon03.png" height="550" alt="StrideSense login" />
  <img src="docs/marathon01.png" height="550" alt="StrideSense dashboard" />
  <img src="docs/marathon02.png" height="550" alt="Runner health observations" />
</p>

## Features

- Real-time monitoring of marathon participants.
- Participant sorting by distance covered and device ID.
- Filtering by current health status.
- Visual normal, warning and emergency health indicators.
- Automatic emergency classification when multiple health warnings occur simultaneously.
- Individual runner health observation pages.
- Live heart rate and breathing rate charts covering the last 10 minutes.
- Blood pressure, blood oxygen and temperature event history.
- Local system notifications for health warnings and emergencies.
- Password-protected application access.

### Additional features

- Configurable notification preferences:
  - All health alerts.
  - Event-based alerts only.
  - Notifications disabled.
- Direct navigation to individual runner observations by tapping a notification.
- Notification incident tracking to reduce repeated alerts.
- Color-coded health zones in vital measurement charts.
- Detailed explanations of active health warnings and emergencies.

- Automatic reconnection after WebSocket connection loss or report inactivity.
- Preservation of runner measurements and histories during temporary connection failures.
- Manual monitoring session reset without interrupting active WebSocket connections.

## Technologies

- Flutter and Dart
- WebSocket
- Docker and Docker Compose
- Apache Kafka
- Syncfusion Flutter Charts
- Flutter Local Notifications
- Flutter Dotenv

## Project structure

```text
app/
├── android/
├── lib/
│   ├── models/
│   ├── screens/
│   ├── services/
│   ├── state/
│   ├── theme/
│   ├── utils/
│   ├── widgets/
│   └── main.dart
├── .env.example
└── pubspec.yaml
```

The application separates data models, communication services, state management, health evaluation and UI components.

## Setup instructions

### 1. Start the data generator

Docker and Docker Compose are required to run the provided marathon data generator.

From the repository root, start the containers:

```bash
docker compose up -d
```

Verify that the containers are running:

```bash
docker compose ps
```

Open a terminal and start the data producer:

```bash
docker compose exec data-generator /bin/sh
./producer
```

Open another terminal and start the WebSocket server:

```bash
docker compose exec data-generator /bin/sh
./client
```

Keep both processes running while using the application.

The data generator exposes two WebSocket endpoints:

```text
ws://localhost:8080/time_based_reports
ws://localhost:8080/event_based_reports
```

### 2. Configure the application

When running the application from source, navigate to the Flutter project directory:

```bash
cd app
cp .env.example .env
```

The environment configuration contains:

```env
APP_PASSWORD=password
SERVER_URL=ws://10.0.2.2:8080
```

The default server address is configured for the Android Studio emulator.

Depending on the testing environment, a different server address may be required.

| Environment | Server address |
|---|---|
| Android Studio emulator | `ws://10.0.2.2:8080` |
| Physical Android device | `ws://<host-ip>:8080` |
| Genymotion emulator | `ws://10.0.3.2:8080` |

For physical devices, the device and the computer running the data generator must be on a network that allows communication between them.

### 3. Run from source

Flutter and the Android development tools are required for this method.

```bash
flutter pub get
flutter run
```

### 4. Run using the APK

A prebuilt Android release APK is available for testing without a full Flutter development environment.

**Download:** [StrideSense APK (51 MB)](https://drive.google.com/file/d/1oGTdOuxpr1XvEvXiIn0QONR8nxnWnWAn/view?usp=sharing)

#### Physical Android device

Download the APK, transfer it to the device if necessary, and install it. Android may require permission to install applications from external sources.

#### Android emulator

With an Android emulator running, install the downloaded APK using:

```bash
adb install stridesense.apk
```

Alternatively, use the emulator's APK installation functionality.

#### Server configuration

Before logging in, open Server settings on the login screen and configure the appropriate WebSocket server address.

| Environment | Server address |
|---|---|
| Android Studio emulator | `ws://10.0.2.2:8080` |
| Physical Android device | `ws://<host-ip>:8080` |
| Genymotion emulator | `ws://10.0.3.2:8080` |

For physical device, get the host IP with:

```bash
hostname -I
```

The data generator must be running and accessible from the device.

The server address can be changed without rebuilding the application. The selected address is preserved when logging out but resets to the default when the application is restarted.

## Usage guide

### Login

Use password provided in .env to access the application:

### Dashboard

The dashboard displays all marathon participants whose devices have submitted reports.

Participants are sorted by distance covered in descending order by default.

The official can:

- View the number of participants in each health state.
- Sort participants by distance or device ID.
- Filter participants by health status.
- Monitor current heart rate, breathing rate and distance.
- Select a participant to open their individual health observations.

### Runner observations

The individual runner page displays:

- Current health status and active health alert reasons.
- Latest measurement timestamp.
- Heart rate and breathing rate.
- Blood pressure, blood oxygen and temperature.
- Distance covered.
- Heart rate and breathing rate history charts.
- Recorded event-based measurement changes.

Measurements that have not yet been received are displayed as unavailable.

### Notifications

Allow notification permissions when prompted by Android.

Notification preferences can be changed using the notification icon in the dashboard.

Three notification modes are available:

| Mode | Description |
|---|---|
| All health alerts | Notifications based on all monitored health parameters. |
| Event-based alerts only | Notifications based on blood pressure, blood oxygen and temperature. |
| Disabled | Health monitoring continues without system notifications. |

Tapping a notification opens the corresponding runner's health observation page during an active application session.

Notification preferences do not affect health calculations or visual health indicators.

### Connection recovery

The dashboard displays the current connection status.

If a WebSocket connection is lost or continuous reports stop arriving for 10 seconds, the application attempts to reconnect automatically.

Reconnection attempts are repeated after a five-second waiting period until the connection is restored.

Existing runner measurements, health states and measurement histories remain available during connection interruptions. Live monitoring resumes automatically when the connection is restored.

### Restart monitoring

A new monitoring session can be started using the restart icon in the dashboard.

After confirmation, the application clears:

- Current runner measurements and health states.
- Heart rate and breathing rate histories.
- Event-based measurement histories.
- Notification incident tracking.
- Active and queued notifications.

Notification preferences, sorting and filtering settings are preserved.

Existing WebSocket connections remain active, and incoming reports automatically populate the new monitoring session.

Restarting monitoring resets the application's local session without restarting the data generator or the simulated race.

## Health evaluation

Runner health is evaluated using the thresholds defined in the assignment.

| Measurement | Normal | Warning | Emergency |
|---|---|---|---|
| Heart rate (BPM) | 60–150 | 40–59 / 151–170 | Below 40 / Above 170 |
| Breathing rate (BrPM) | 45–60 | 25–44 / 61–85 | Below 25 / Above 85 |
| Systolic BP (mmHg) | Below 130 | 130–140 | Above 140 |
| Diastolic BP (mmHg) | Below 80 | 80–90 | Above 90 |
| Blood oxygen (%) | 95–100 | 90–94 | Below 90 |
| Temperature (°C) | 36–38.5 | Above 38.5–39 | Above 39 |

A runner is classified as being in an emergency state when at least one emergency condition or two concurrent warning conditions are detected.

Heart rate and breathing rate are calculated using a rolling window of the last five reports.

## Performance

Incoming reports are processed immediately, independently of the UI refresh cycle.

The application maintains runner state in memory and refreshes the interface at controlled intervals to avoid rebuilding the interface for every incoming WebSocket message.

Continuous vital measurement history is limited to the last 10 minutes to control memory usage.

Dashboard updates are paused while individual runner observations are open, avoiding unnecessary participant sorting, health status counting and dashboard rebuilds.

The dashboard refreshes immediately when returning from runner observations. Incoming report processing and health notifications continue independently.

While individual off-screen widget rebuilds are not explicitly prevented, unnecessary updates to the hidden dashboard are avoided.

## Known limitations and troubleshooting

### Data generator stability

The provided data generator may occasionally stop producing reports or experience Kafka connection errors.

The provided WebSocket server may also terminate unexpectedly when connections are closed and reopened. During development, the following server-side panic was observed:

```text
panic: concurrent write to websocket connection
```

This error originates from the provided Go WebSocket server and cannot be resolved within the Flutter application.

To reduce unnecessary reconnections, the application's manual monitoring reset preserves existing WebSocket connections.

If the WebSocket server terminates, restart the client process:

```bash
docker compose exec data-generator /bin/sh
./client
```

The application will attempt to reconnect automatically.

If the containers fail to remain running, execute:

```bash
docker compose up -d
```

If the generator stops producing reports during a session, restart its container:

```bash
docker compose restart data-generator
```

Then restart both the producer and client processes.

### Simulated health warnings

The simulated data may produce a large number of simultaneous health warnings and emergencies.

Event-based notification mode is provided as an alternative to reduce notification noise without affecting health monitoring.

### Android notification limitations

Android limits the number and frequency of active system notifications. During large bursts of health alerts, some notifications may be suppressed by the operating system.

The application uses local system notifications rather than a remote push notification service. Notification generation requires an active application session receiving wearable reports.

### Session data

Runner state and measurement history are maintained in memory during the current monitoring session.

Temporary connection failures do not clear existing runner data. However, measurements missed during a connection interruption are not guaranteed to be recovered.

Session data is cleared when monitoring is manually restarted or the application session ends.

Persistent storage of historical race data is outside the scope of this application.
