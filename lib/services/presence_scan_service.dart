import 'dart:io' show Platform;
import 'package:flutter_foreground_task/flutter_foreground_task.dart';

class PresenceScanService {
  static bool get isAndroid => Platform.isAndroid;
}

// Foreground task handler - simplified keep-alive only
// BLE advertising runs in main isolate via provider, this just keeps the service alive
@pragma('vm:entry-point')
void presenceScanStartCallback() {
  FlutterForegroundTask.setTaskHandler(PresenceScanTaskHandler());
}

class PresenceScanTaskHandler extends TaskHandler {
  @override
  Future<void> onStart(DateTime timestamp, TaskStarter starter) async {
    // Keep-alive only - advertising runs in main isolate
  }

  @override
  void onRepeatEvent(DateTime timestamp) {
    // Keep-alive, no action needed
  }

  @override
  Future<void> onDestroy(DateTime timestamp, bool isAppTerminated) async {
    // Nothing to clean up - advertising is managed by main isolate
  }

  @override
  void onReceiveData(Object data) {
    // No data handling needed
  }
}

class PresenceScanForegroundService {
  static Future<void> initForegroundTask() async {
    FlutterForegroundTask.init(
      androidNotificationOptions: AndroidNotificationOptions(
        channelId: 'presence_detection_service',
        channelName: 'Presence Detection',
        channelDescription: 'Broadcasting presence to PanBotka device',
        channelImportance: NotificationChannelImportance.LOW,
        priority: NotificationPriority.LOW,
      ),
      iosNotificationOptions: const IOSNotificationOptions(),
      foregroundTaskOptions: ForegroundTaskOptions(
        eventAction: ForegroundTaskEventAction.repeat(60000), // 1 minute
        autoRunOnBoot: true,
        autoRunOnMyPackageReplaced: true,
        allowWakeLock: true,
        allowWifiLock: false,
      ),
    );
  }

  static Future<bool> startForegroundService() async {
    if (!PresenceScanService.isAndroid) return false;

    await initForegroundTask();

    final result = await FlutterForegroundTask.startService(
      notificationTitle: 'Presence Detection Active',
      notificationText: 'Broadcasting to PanBotka device',
      callback: presenceScanStartCallback,
    );

    return result is ServiceRequestSuccess;
  }

  static Future<void> stopForegroundService() async {
    await FlutterForegroundTask.stopService();
  }

  static Future<bool> isRunningService() async {
    return await FlutterForegroundTask.isRunningService;
  }
}
