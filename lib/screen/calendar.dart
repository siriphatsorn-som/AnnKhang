import 'package:ann_khang/component/custom_app_bar.dart';
import 'package:ann_khang/models/reading_log.dart';
import 'package:ann_khang/models/reading_progress.dart';
import 'package:ann_khang/services/reading_log_service.dart';
import 'package:ann_khang/services/reading_progress_service.dart';
import 'package:ann_khang/theme/app_color.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';
import '../services/auth_service.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime _selectedDay = DateTime.now();
  DateTime _focusedDay = DateTime.now();

  Map<DateTime, List<ReadingLog>> _logsMap = {};
  Map<String, ReadingProgress> _progressMap = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final uid = context.read<AuthService>().currentUser?.id;
    if (uid == null) return;

    final logs = await ReadingLogService().getLogs(uid);
    final progresses = await ReadingProgressService().getUserProgress(uid);

    final progressMap = <String, ReadingProgress>{};
    for (final p in progresses) {
      progressMap[p.bookId] = p;
    }

    final logsMap = <DateTime, List<ReadingLog>>{};
    for (final log in logs) {
      final key = DateTime(log.date.year, log.date.month, log.date.day);
      logsMap.putIfAbsent(key, () => []).add(log);
    }

    setState(() {
      _logsMap = logsMap;
      _progressMap = progressMap;
      _isLoading = false;
    });
  }

  List<ReadingLog> _getLogsForDay(DateTime day) {
    return _logsMap[DateTime(day.year, day.month, day.day)] ?? [];
  }

  @override
  Widget build(BuildContext context) {
    final logs = _getLogsForDay(_selectedDay);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomAppBar(showSave: false),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 32, 16, 32),
                    child: const Text(
                      "Reading Calendar",
                      style: TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ),
                // ── Calendar ──────────────────────────
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.06),
                            blurRadius: 16,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: TableCalendar(
                        firstDay: DateTime.utc(2020, 1, 1),
                        lastDay: DateTime.utc(2030, 12, 31),
                        focusedDay: _focusedDay,
                        selectedDayPredicate: (day) =>
                            isSameDay(_selectedDay, day),
                        onDaySelected: (selectedDay, focusedDay) {
                          setState(() {
                            _selectedDay = selectedDay;
                            _focusedDay = focusedDay;
                          });
                        },
                        rowHeight: 80,
                        daysOfWeekHeight: 28,
                        calendarStyle: const CalendarStyle(
                          outsideDaysVisible: true,
                          cellMargin: EdgeInsets.all(2),
                        ),
                        headerStyle: HeaderStyle(
                          formatButtonVisible: false,
                          titleCentered: true,
                          headerPadding: const EdgeInsets.symmetric(
                            vertical: 12,
                          ),
                          leftChevronIcon: Icon(
                            Icons.chevron_left_rounded,
                            color: AppColors.primary,
                            size: 26,
                          ),
                          rightChevronIcon: Icon(
                            Icons.chevron_right_rounded,
                            color: AppColors.primary,
                            size: 26,
                          ),
                          titleTextStyle: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        daysOfWeekStyle: DaysOfWeekStyle(
                          weekdayStyle: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textSecondary,
                          ),
                          weekendStyle: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: Colors.red.shade300,
                          ),
                        ),
                        calendarBuilders: CalendarBuilders(
                          defaultBuilder: (context, day, _) =>
                              _buildDayCell(day),
                          selectedBuilder: (context, day, _) =>
                              _buildDayCell(day, isSelected: true),
                          todayBuilder: (context, day, _) =>
                              _buildDayCell(day, isToday: true),
                          outsideBuilder: (context, day, _) =>
                              _buildDayCell(day, isOutside: true),
                        ),
                      ),
                    ),
                  ),
                ),

                // ── Section header ─────────────────────
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                    child: Row(
                      children: [
                        Text(
                          _formatDate(_selectedDay),
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const Spacer(),
                        if (logs.isNotEmpty)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              '${logs.length} session${logs.length > 1 ? 's' : ''}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),

                // ── Log list or empty state ────────────
                if (logs.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: _emptyState(),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) => _logCard(logs[index]),
                        childCount: logs.length,
                      ),
                    ),
                  ),
              ],
            ),
    );
  }

  // ── Day cell ───────────────────────────────────────────────────
  Widget _buildDayCell(
    DateTime day, {
    bool isSelected = false,
    bool isToday = false,
    bool isOutside = false,
  }) {
    final key = DateTime(day.year, day.month, day.day);
    final logs = _logsMap[key] ?? [];
    final hasLog = logs.isNotEmpty;

    ReadingProgress? progress;
    if (hasLog) {
      progress = _progressMap[logs.first.bookId];
    }

    final isWeekend =
        day.weekday == DateTime.saturday || day.weekday == DateTime.sunday;

    return Container(
      margin: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: isSelected
            ? Border.all(color: AppColors.primary, width: 2)
            : isToday
            ? Border.all(color: AppColors.primary.withOpacity(0.4), width: 1.5)
            : null,
        color: isSelected
            ? AppColors.primary.withOpacity(0.08)
            : Colors.transparent,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: Stack(
          children: [
            if (hasLog && progress != null && progress.bookImage.isNotEmpty)
              Positioned.fill(
                child: Image.network(
                  progress.bookImage,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => _placeholderCover(),
                ),
              ),
            if (hasLog)
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        Colors.black.withOpacity(0.55),
                      ],
                      stops: const [0.4, 1.0],
                    ),
                  ),
                ),
              ),
            Positioned(
              top: 4,
              left: 0,
              right: 0,
              child: Text(
                '${day.day}',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: isToday || isSelected
                      ? FontWeight.w800
                      : FontWeight.w500,
                  color: isOutside
                      ? Colors.grey.shade300
                      : hasLog
                      ? Colors.white
                      : isWeekend
                      ? Colors.red.shade300
                      : AppColors.textPrimary,
                  shadows: hasLog
                      ? [const Shadow(color: Colors.black54, blurRadius: 4)]
                      : null,
                ),
              ),
            ),
            if (hasLog && progress?.rating != null)
              Positioned(
                bottom: 3,
                left: 0,
                right: 0,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    progress!.rating!.clamp(1, 5),
                    (_) => const Icon(
                      Icons.star_rounded,
                      size: 8,
                      color: Color(0xFFFFD700),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  // ── Log card (redesigned) ──────────────────────────────────────
  Widget _logCard(ReadingLog log) {
    final progress = _progressMap[log.bookId];
    final duration = log.endTime.difference(log.startTime);
    final minutes = duration.inMinutes;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(12), // ปรับค่าได้ตามต้องการ
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // ── Book cover ──
            ClipRRect(
              borderRadius: const BorderRadius.all(Radius.circular(12)),
              child:
                  progress?.bookImage != null && progress!.bookImage.isNotEmpty
                  ? Image.network(
                      progress.bookImage,
                      width: 72,
                      height: 100,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => _placeholderCover(),
                    )
                  : _placeholderCover(),
            ),

            // ── Content ──
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title
                    Text(
                      progress?.bookTitle ?? 'Unknown Book',
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                        color: AppColors.textPrimary,
                        height: 1.3,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),

                    const SizedBox(height: 10),

                    // Stats row
                    Row(
                      children: [
                        _statChip(
                          Icons.menu_book_rounded,
                          '${log.pagesRead} pages',
                        ),
                        const SizedBox(width: 6),
                        _statChip(Icons.timer_outlined, '$minutes min'),
                      ],
                    ),

                    const SizedBox(height: 8),

                    // Time range
                    Row(
                      children: [
                        Icon(
                          Icons.access_time_rounded,
                          size: 12,
                          color: AppColors.textSecondary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${_formatTime(log.startTime)} – ${_formatTime(log.endTime)}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),

                    // Star rating
                    if (progress?.rating != null) ...[
                      const SizedBox(height: 8),
                      Row(
                        children: List.generate(5, (i) {
                          final filled = i < progress!.rating!;
                          return Icon(
                            filled
                                ? Icons.star_rounded
                                : Icons.star_outline_rounded,
                            size: 15,
                            color: filled
                                ? const Color(0xFFFFD700)
                                : Colors.grey.shade300,
                          );
                        }),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.08),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: AppColors.primary),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _placeholderCover() {
    return Container(
      width: 72,
      height: 100,
      color: AppColors.primary.withOpacity(0.08),
      child: const Icon(Icons.book_rounded, color: AppColors.primary, size: 28),
    );
  }

  Widget _emptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.08),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.menu_book_rounded,
              size: 36,
              color: AppColors.primary.withOpacity(0.5),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'No reading recorded',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Log a session to see it here',
            style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime d) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return '${months[d.month - 1]} ${d.day}, ${d.year}';
  }

  String _formatTime(DateTime t) {
    final h = t.hour.toString().padLeft(2, '0');
    final m = t.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }
}
