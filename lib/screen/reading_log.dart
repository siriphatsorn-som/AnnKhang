import 'package:ann_khang/component/custom_app_bar.dart';
import 'package:ann_khang/models/reading_log.dart';
import 'package:ann_khang/services/auth_service.dart';
import 'package:ann_khang/services/reading_log_service.dart';
import 'package:ann_khang/services/reading_progress_service.dart';
import 'package:ann_khang/theme/app_color.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class LogHistory extends StatefulWidget {
  final String bookId;
  const LogHistory({super.key, required this.bookId});

  @override
  State<LogHistory> createState() => _LogHistoryState();
}

class _LogHistoryState extends State<LogHistory> {
  List<ReadingLog> logs = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadLogs();
  }

  Future<void> loadLogs() async {
    final user = context.read<AuthService>().currentUser;
    final uid = user?.id;
    if (uid == null) return;

    setState(() => isLoading = true);

    final data = await ReadingLogService().getLogsByBook(uid, widget.bookId);

    setState(() {
      logs = data;
      isLoading = false;
    });
  }

  String formatDate(DateTime date) => "${date.day}/${date.month}/${date.year}";

  String formatDuration(DateTime start, DateTime end) {
    final diff = end.difference(start);
    return "${diff.inHours}h ${diff.inMinutes % 60}m";
  }

  void showBottomSheet(List<Widget> actions) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 20),
            const Text(
              "Select Task",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            const Divider(color: AppColors.primary, thickness: 1.5),
            ...actions,
          ],
        ),
      ),
    );
  }

  void deleteSingleLog(String id) async {
    final user = context.read<AuthService>().currentUser;
    final uid = user?.id;
    Navigator.pop(context);

    setState(() => isLoading = true);

    try {
      await ReadingLogService().deleteLog(id);

      await Future.delayed(const Duration(milliseconds: 100));

      await ReadingProgressService().recalculateProgress(uid!, widget.bookId);

      await loadLogs();
    } catch (e) {
      debugPrint("Delete error: $e");
    } finally {
      setState(() => isLoading = false);
    }
  }

  void deleteAllLogs() async {
    final user = context.read<AuthService>().currentUser;
    final uid = user?.id;

    Navigator.pop(context);

    setState(() => isLoading = true);

    try {
      await ReadingLogService().deleteLogsByBook(uid!, widget.bookId);

      await Future.delayed(const Duration(milliseconds: 100));

      await ReadingProgressService().recalculateProgress(uid, widget.bookId);

      await loadLogs();
    } catch (e) {
      debugPrint("Delete all error: $e");
    } finally {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Scaffold(
          appBar: CustomAppBar(
            showSave: false,
            extraActions: [
              IconButton(
                icon: const Icon(Icons.more_vert),
                iconSize: 28,
                onPressed: () {
                  showBottomSheet([
                    ListTile(
                      leading: const Icon(Icons.delete, color: Colors.red),
                      title: const Text("Delete All Log"),
                      onTap: deleteAllLogs,
                    ),
                  ]);
                },
              ),
            ],
          ),
          body: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Log History",
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 20),

                Expanded(
                  child: logs.isEmpty
                      ? const Center(child: Text("No logs yet"))
                      : ListView.builder(
                          itemCount: logs.length,
                          itemBuilder: (_, i) {
                            final log = logs[i];
                            return LogItem(
                              log: log,
                              onDelete: () => showBottomSheet([
                                ListTile(
                                  leading: const Icon(
                                    Icons.delete,
                                    color: Colors.red,
                                  ),
                                  title: const Text("Delete this log"),
                                  onTap: () => deleteSingleLog(log.id),
                                ),
                              ]),
                              formatDate: formatDate,
                              formatDuration: formatDuration,
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        ),

        if (isLoading)
          Container(
            color: Colors.black.withValues(alpha: 0.3),
            child: const Center(child: CircularProgressIndicator()),
          ),
      ],
    );
  }
}

class LogItem extends StatelessWidget {
  final ReadingLog log;
  final VoidCallback onDelete;
  final String Function(DateTime) formatDate;
  final String Function(DateTime, DateTime) formatDuration;

  const LogItem({
    super.key,
    required this.log,
    required this.onDelete,
    required this.formatDate,
    required this.formatDuration,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(Icons.menu_book, color: AppColors.primary),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Read ${log.pagesRead} pages"),
                const SizedBox(height: 4),
                Text(
                  formatDate(log.date),
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ),

          if (log.startTime != null && log.endTime != null)
            Text(
              formatDuration(log.startTime, log.endTime),
              style: const TextStyle(fontSize: 12),
            ),

          IconButton(
            icon: const Icon(Icons.more_vert, size: 20),
            onPressed: onDelete,
          ),
        ],
      ),
    );
  }
}
