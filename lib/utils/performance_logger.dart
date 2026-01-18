import 'dart:developer' as developer;
import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';

/// A utility class for logging performance metrics in debug mode.
class PerformanceLogger {
  static final List<String> _logs = [];
  static bool _frameMonitoringEnabled = false;

  // Private constructor to prevent instantiation.
  PerformanceLogger._();

  /// Initializes the performance logger.
  static void initialize() {
    if (kDebugMode) {
      log('PerformanceLogger Initialized', name: 'Performance');
    }
  }

  /// Executes a synchronous block of code and logs its execution time.
  static T time<T>(String name, T Function() operation) {
    if (kDebugMode) {
      final stopwatch = Stopwatch()..start();
      try {
        return operation();
      } finally {
        stopwatch.stop();
        logMethodDuration(name, stopwatch.elapsed);
      }
    } else {
      return operation();
    }
  }

  /// Executes an asynchronous block of code and logs its execution time.
  static Future<T> timeAsync<T>(String name, Future<T> Function() operation) async {
    if (kDebugMode) {
      final stopwatch = Stopwatch()..start();
      try {
        return await operation();
      } finally {
        stopwatch.stop();
        logMethodDuration(name, stopwatch.elapsed);
      }
    } else {
      return operation();
    }
  }

  /// Logs a message with a given name.
  static void log(String message, {String name = 'Performance'}) {
    if (kDebugMode) {
      final timestamp = DateTime.now().toString().substring(11, 19);
      final logMessage = '[$timestamp] $message';
      _logs.add(logMessage);
      developer.log(logMessage, name: name);
    }
  }

  /// Logs the duration of a method.
  static void logMethodDuration(String methodName, Duration duration) {
    if (kDebugMode) {
      final milliseconds = duration.inMilliseconds;

      String logLevel = 'INFO';
      if (milliseconds > 500) {
        logLevel = 'ERROR';
      } else if (milliseconds > 100) {
        logLevel = 'WARNING';
      }

      log('$logLevel: $methodName took ${milliseconds}ms', name: 'Performance.Method');
    }
  }

  /// Logs a frame drop with the screen name and duration.
  static void logFrameDrop(String screenName, Duration frameDuration) {
    if (kDebugMode) {
      log('FRAME_DROP: $screenName - ${frameDuration.inMilliseconds}ms', name: 'Performance.Frames');
    }
  }

  /// The callback for `SchedulerBinding.addTimingsCallback`.
  static void _onFrameTimings(List<FrameTiming> timings) {
    for (final timing in timings) {
      // 60 FPS budget is ~16.67ms. We use 17ms as a threshold.
      if (timing.totalSpan.inMilliseconds > 17) {
        logFrameDrop('Frame', timing.totalSpan);
      }
    }
  }

  /// Starts monitoring frame timings.
  static void startFrameMonitoring() {
    if (kDebugMode && !_frameMonitoringEnabled) {
      SchedulerBinding.instance.addTimingsCallback(_onFrameTimings);
      _frameMonitoringEnabled = true;
      log('Frame monitoring started');
    }
  }

  /// Stops monitoring frame timings.
  static void stopFrameMonitoring() {
    if (kDebugMode && _frameMonitoringEnabled) {
      SchedulerBinding.instance.removeTimingsCallback(_onFrameTimings);
      _frameMonitoringEnabled = false;
      log('Frame monitoring stopped');
    }
  }

  /// Toggles frame monitoring.
  static void setFrameMonitoringEnabled(bool enabled) {
    if (enabled) {
      startFrameMonitoring();
    } else {
      stopFrameMonitoring();
    }
  }

  /// Returns a copy of all logs.
  static List<String> getAllLogs() {
    return List.from(_logs);
  }

  /// Clears all stored logs.
  static void clearLogs() {
    _logs.clear();
    log('Logs cleared');
  }

  /// Logs a widget build duration.
  static void logWidgetBuild(String widgetName, Duration duration) {
    logMethodDuration('Widget.$widgetName.build', duration);
  }

  /// Logs a navigation event.
  static void logNavigation(String from, String to) {
    log('NAVIGATION: $from -> $to', name: 'Performance.Navigation');
  }

  /// Logs an API call duration.
  static void logApiCall(String endpoint, Duration duration) {
    logMethodDuration('API.$endpoint', duration);
  }

  /// Logs a database operation duration.
  static void logDatabaseOperation(String operation, Duration duration) {
    logMethodDuration('DB.$operation', duration);
  }

  /// Returns a summary of performance metrics.
  static Map<String, dynamic> getPerformanceSummary() {
    return {
      'totalLogs': _logs.length,
      'frameMonitoringEnabled': _frameMonitoringEnabled,
      'errorLogsCount': _logs.where((log) => log.contains('ERROR')).length,
      'warningLogsCount': _logs.where((log) => log.contains('WARNING')).length,
    };
  }
}
