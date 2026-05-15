import 'package:ann_khang/component/custom_app_bar.dart';
import 'package:ann_khang/models/reading_log.dart';
import 'package:ann_khang/models/reading_progress.dart';
import 'package:ann_khang/screen/reading_detail.dart';
import 'package:ann_khang/services/reading_log_service.dart';
import 'package:ann_khang/services/reading_progress_service.dart';
import 'package:ann_khang/theme/app_color.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/auth_service.dart';

class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key});

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  final _progressService = ReadingProgressService();
  final _logService = ReadingLogService();

  int _monthlyGoal = 5;
  List<ReadingLog> _logs = [];
  bool _logsLoading = true;

  @override
  void initState() {
    super.initState();
    _loadGoal();
    _loadLogs();
  }

  Future<void> _loadGoal() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() => _monthlyGoal = prefs.getInt('monthly_goal') ?? 5);
  }

  Future<void> _saveGoal(int goal) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('monthly_goal', goal);
    setState(() => _monthlyGoal = goal);
  }

  Future<void> _loadLogs() async {
    final uid = context.read<AuthService>().currentUser?.id;
    if (uid == null) return;
    final logs = await _logService.getLogs(uid);
    setState(() {
      _logs = logs;
      _logsLoading = false;
    });
  }

  int _calculateStreak(List<ReadingLog> logs) {
    if (logs.isEmpty) return 0;
    final dates =
        logs
            .map((l) => DateTime(l.date.year, l.date.month, l.date.day))
            .toSet()
            .toList()
          ..sort((a, b) => b.compareTo(a));

    int streak = 0;
    DateTime expected = DateTime.now();
    expected = DateTime(expected.year, expected.month, expected.day);

    for (final date in dates) {
      final diff = expected.difference(date).inDays;
      if (diff == 0 || diff == 1) {
        streak++;
        expected = date.subtract(const Duration(days: 1));
      } else {
        break;
      }
    }
    return streak;
  }

  int _calculateBestStreak(List<ReadingLog> logs) {
    if (logs.isEmpty) return 0;
    final dates =
        logs
            .map((l) => DateTime(l.date.year, l.date.month, l.date.day))
            .toSet()
            .toList()
          ..sort();

    int best = 1, current = 1;
    for (int i = 1; i < dates.length; i++) {
      if (dates[i].difference(dates[i - 1]).inDays == 1) {
        current++;
        if (current > best) best = current;
      } else {
        current = 1;
      }
    }
    return best;
  }

  Map<DateTime, int> _buildActivityMap() {
    final map = <DateTime, int>{};
    for (final log in _logs) {
      final day = DateTime(log.date.year, log.date.month, log.date.day);
      map[day] = (map[day] ?? 0) + log.pagesRead;
    }
    return map;
  }

  void _showGoalDialog() {
    final ctrl = TextEditingController(text: _monthlyGoal.toString());
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Set Reading Goal',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        content: TextField(
          controller: ctrl,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            hintText: 'Books per month',
            suffixText: 'books',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final val = int.tryParse(ctrl.text);
              if (val != null && val > 0) _saveGoal(val);
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final uid = context.watch<AuthService>().currentUser?.id ?? '';

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomAppBar(showSave: false),
      body: StreamBuilder<List<ReadingProgress>>(
        stream: _progressService.streamUserProgress(uid),
        builder: (context, snapshot) {
          final list = snapshot.data ?? [];
          final total = list.length;
          final completed = list
              .where((e) => e.status == ReadingStatus.complete)
              .length;
          final reading = list
              .where((e) => e.status == ReadingStatus.reading)
              .length;
          final pages = list.fold(0, (sum, e) => sum + e.currentPage);
          final thisMonthCompleted = list
              .where(
                (e) =>
                    e.status == ReadingStatus.complete &&
                    e.endDate != null &&
                    e.endDate!.month == DateTime.now().month &&
                    e.endDate!.year == DateTime.now().year,
              )
              .length;

          final streak = _calculateStreak(_logs);
          final bestStreak = _calculateBestStreak(_logs);
          final activityMap = _buildActivityMap();

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Your Reading Stats",
                  style: TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),

                const SizedBox(height: 20),

                _sectionTitle('Overview'),
                const SizedBox(height: 12),
                GridView.count(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  childAspectRatio: 1.3,
                  children: [
                    _statCard(
                      total.toString(),
                      'Total Books',
                      Icons.library_books_rounded,
                      AppColors.primary,
                    ),
                    _statCard(
                      completed.toString(),
                      'Completed',
                      Icons.check_circle_rounded,
                      Colors.green,
                    ),
                    _statCard(
                      reading.toString(),
                      'Reading',
                      Icons.menu_book_rounded,
                      Colors.orange,
                    ),
                    _statCard(
                      pages.toString(),
                      'Pages Read',
                      Icons.article_rounded,
                      Colors.purple,
                    ),
                  ],
                ),

                const SizedBox(height: 28),

                _sectionTitle('Reading Streak'),
                const SizedBox(height: 12),
                _streakCard(streak, bestStreak),

                const SizedBox(height: 28),

                _sectionTitle('Monthly Goal'),
                const SizedBox(height: 12),
                _goalCard(thisMonthCompleted),

                const SizedBox(height: 28),

                _sectionTitle('Reading Activity'),
                const SizedBox(height: 4),
                const Text(
                  'Pages read per day (last 7 days)',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 12),
                _logsLoading
                    ? const Center(child: CircularProgressIndicator())
                    : _activityChart(activityMap),

                const SizedBox(height: 28),

                _sectionTitle('Reading Progress'),
                const SizedBox(height: 12),
                if (list.isEmpty)
                  _emptyState('No books added yet')
                else
                  ...list
                      .where((e) => e.status == ReadingStatus.reading)
                      .map((e) => _progressCard(e)),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 17,
        fontWeight: FontWeight.w700,
        color: AppColors.textPrimary,
      ),
    );
  }

  Widget _statCard(String value, String label, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  color: color,
                ),
              ),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _streakCard(int streak, int best) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.3),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          const Text('🔥', style: TextStyle(fontSize: 40)),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$streak ${streak == 1 ? 'day' : 'days'}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const Text(
                'Current streak',
                style: TextStyle(color: Colors.white70, fontSize: 13),
              ),
            ],
          ),
          const Spacer(),
          Column(
            children: [
              const Text(
                'Best',
                style: TextStyle(color: Colors.white60, fontSize: 11),
              ),
              Text(
                '$best ${best == 1 ? 'day' : 'days'}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _goalCard(int completed) {
    final progress = _monthlyGoal == 0
        ? 0.0
        : (completed / _monthlyGoal).clamp(0.0, 1.0);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Goal: $_monthlyGoal books/month',
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 15,
                  color: AppColors.textPrimary,
                ),
              ),
              GestureDetector(
                onTap: _showGoalDialog,
                child: const Text(
                  'Edit',
                  style: TextStyle(color: AppColors.primary, fontSize: 13),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: AppColors.primary.withOpacity(0.1),
              valueColor: const AlwaysStoppedAnimation<Color>(
                AppColors.primary,
              ),
              minHeight: 10,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Read $completed / $_monthlyGoal books this month',
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _activityChart(Map<DateTime, int> activityMap) {
    final today = DateTime.now();
    final days = List.generate(7, (i) {
      final d = today.subtract(Duration(days: 6 - i));
      return DateTime(d.year, d.month, d.day);
    });

    final maxPages = days
        .map((d) => activityMap[d] ?? 0)
        .fold(0, (a, b) => a > b ? a : b);

    final hasData = maxPages > 0;

    return Container(
      width: double.infinity,
      height: 180,
      padding: const EdgeInsets.fromLTRB(8, 16, 16, 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: hasData
          ? BarChart(
              BarChartData(
                maxY: (maxPages * 1.3).toDouble(),
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: maxPages / 2,
                  getDrawingHorizontalLine: (value) =>
                      FlLine(color: Colors.grey.shade100, strokeWidth: 1),
                ),
                borderData: FlBorderData(show: false),
                titlesData: FlTitlesData(
                  leftTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        final day = days[value.toInt()];
                        const labels = [
                          'Mon',
                          'Tue',
                          'Wed',
                          'Thu',
                          'Fri',
                          'Sat',
                          'Sun',
                        ];
                        return Text(
                          labels[day.weekday - 1],
                          style: const TextStyle(
                            fontSize: 10,
                            color: AppColors.textSecondary,
                          ),
                        );
                      },
                    ),
                  ),
                ),
                barGroups: List.generate(days.length, (i) {
                  final pages = (activityMap[days[i]] ?? 0).toDouble();
                  final isToday =
                      days[i] == DateTime(today.year, today.month, today.day);
                  return BarChartGroupData(
                    x: i,
                    barRods: [
                      BarChartRodData(
                        toY: pages,
                        color: isToday
                            ? AppColors.primary
                            : AppColors.primary.withOpacity(0.4),
                        width: 20,
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ],
                  );
                }),
              ),
            )
          : Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.bar_chart_rounded,
                  size: 48,
                  color: AppColors.textHint,
                ),
                const SizedBox(height: 12),
                const Text(
                  'Start reading to see your activity',
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
    );
  }

  Widget _progressCard(ReadingProgress e) {
    final percent = e.totalPage == 0 ? 0.0 : e.currentPage / e.totalPage;
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => BookReadingDetail(bookId: e.bookId),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.network(
                e.bookImage,
                width: 48,
                height: 64,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  width: 48,
                  height: 64,
                  color: AppColors.primary.withOpacity(0.1),
                  child: const Icon(
                    Icons.book_rounded,
                    color: AppColors.primary,
                    size: 24,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    e.bookTitle,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                      color: AppColors.textPrimary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: percent,
                      backgroundColor: AppColors.primary.withOpacity(0.1),
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        AppColors.primary,
                      ),
                      minHeight: 6,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${e.currentPage} / ${e.totalPage} pages · ${(percent * 100).toStringAsFixed(0)}%',
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _emptyState(String msg) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Text(
          msg,
          style: const TextStyle(fontSize: 14, color: AppColors.textSecondary),
        ),
      ),
    );
  }
}
