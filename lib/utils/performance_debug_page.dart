import 'package:quanlychungcu/utils/listview_optimizer.dart';
import 'package:quanlychungcu/utils/performance_logger.dart';
import 'package:flutter/material.dart';

class PerformanceDebugPage extends StatefulWidget {
  const PerformanceDebugPage({super.key});

  @override
  State<PerformanceDebugPage> createState() => _PerformanceDebugPageState();
}

class _PerformanceDebugPageState extends State<PerformanceDebugPage> {
  late List<String> _logs;
  late bool _frameMonitoringEnabled;

  @override
  void initState() {
    super.initState();
    _logs = PerformanceLogger.getAllLogs();
    // Sync the UI state with the actual logger state on init
    _frameMonitoringEnabled = PerformanceLogger.getPerformanceSummary()['frameMonitoringEnabled'] ?? false;
  }

  void _refreshLogs() {
    setState(() {
      _logs = PerformanceLogger.getAllLogs();
    });
  }

  void _clearLogs() {
    PerformanceLogger.clearLogs();
    _refreshLogs();
  }

  void _toggleFrameMonitoring() {
    setState(() {
      _frameMonitoringEnabled = !_frameMonitoringEnabled;
      PerformanceLogger.setFrameMonitoringEnabled(_frameMonitoringEnabled);
    });
  }

  void _generateTestLogs() {
    PerformanceLogger.time('Test Method', () => {});
    PerformanceLogger.logFrameDrop('Test Screen', const Duration(milliseconds: 25));
    PerformanceLogger.log('Test Context', name: 'Performance.Memory');
    _refreshLogs();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Test logs generated!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Performance Debug'),
        backgroundColor: Colors.blueGrey,
        foregroundColor: Colors.white,
        actions: _buildAppBarActions(),
      ),
      body: _logs.isEmpty
          ? const Center(
              child: Text(
                'No performance logs available.\nUse the app to generate logs.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16),
              ),
            )
          : _LogListView(logs: _logs),
      floatingActionButton: FloatingActionButton(
        onPressed: _generateTestLogs,
        tooltip: 'Generate test logs',
        child: const Icon(Icons.science),
      ),
    );
  }

  List<Widget> _buildAppBarActions() {
    return [
      IconButton(
        icon: Icon(_frameMonitoringEnabled ? Icons.speed : Icons.speed_outlined),
        onPressed: _toggleFrameMonitoring,
        tooltip: _frameMonitoringEnabled ? 'Disable frame monitoring' : 'Enable frame monitoring',
      ),
      IconButton(
        icon: const Icon(Icons.refresh),
        onPressed: _refreshLogs,
        tooltip: 'Refresh logs',
      ),
      IconButton(
        icon: const Icon(Icons.clear_all),
        onPressed: _clearLogs,
        tooltip: 'Clear logs',
      ),
    ];
  }
}

class _LogListView extends StatelessWidget {
  final List<String> logs;

  const _LogListView({required this.logs});

  @override
  Widget build(BuildContext context) {
    return ListViewOptimizer.buildOptimizedListView(
      itemType: 'debug_log',
      itemCount: logs.length,
      itemBuilder: (context, index) {
        final log = logs[index];
        return _LogListItem(log: log);
      },
    );
  }
}

class _LogListItem extends StatelessWidget {
  final String log;

  const _LogListItem({required this.log});

  @override
  Widget build(BuildContext context) {
    final logData = _parseLog(log);
    return Card(
      key: ValueKey(log), // Unique key for performance
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      color: logData.backgroundColor,
      child: ListTile(
        dense: true,
        leading: Icon(logData.icon, color: logData.iconColor, size: 20),
        title: Text(
          log,
          style: TextStyle(
            fontSize: 12,
            fontFamily: 'Courier', // Monospace font for logs
            color: logData.textColor,
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        onTap: () => _showLogDetailsDialog(context, log),
      ),
    );
  }

  _LogData _parseLog(String log) {
    if (log.contains('ERROR')) {
      return _LogData(Icons.error, Colors.red, Colors.red.shade700, Colors.red.shade50);
    } else if (log.contains('WARNING') || log.contains('FRAME_DROP')) {
      return _LogData(Icons.warning, Colors.orange, Colors.orange.shade700, Colors.orange.shade50);
    } else {
      return _LogData(Icons.info, Colors.blue, Colors.black87, Colors.white);
    }
  }

  void _showLogDetailsDialog(BuildContext context, String log) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Log Details'),
        content: SelectableText(
          log,
          style: const TextStyle(fontFamily: 'Courier', fontSize: 12),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}

class _LogData {
  final IconData icon;
  final Color iconColor;
  final Color textColor;
  final Color backgroundColor;

  _LogData(this.icon, this.iconColor, this.textColor, this.backgroundColor);
}
