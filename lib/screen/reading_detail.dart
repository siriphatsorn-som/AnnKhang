import 'package:ann_khang/component/custom_app_bar.dart';
import 'package:ann_khang/models/reading_log.dart';
import 'package:ann_khang/models/reading_progress.dart';
import 'package:ann_khang/screen/add_progress.dart';
import 'package:ann_khang/screen/book_detail.dart';
import 'package:ann_khang/screen/reading_log.dart';
import 'package:ann_khang/services/auth_service.dart';
import 'package:ann_khang/services/book_service.dart';
import 'package:ann_khang/services/reading_log_service.dart';
import 'package:ann_khang/services/reading_progress_service.dart';
import 'package:ann_khang/theme/app_color.dart';
import 'package:flutter/material.dart';
import 'package:ann_khang/models/book.dart';
import 'package:provider/provider.dart';

class BookReadingDetail extends StatefulWidget {
  final String bookId;

  const BookReadingDetail({super.key, required this.bookId});

  @override
  State<BookReadingDetail> createState() => _BookReadingDetailState();
}

class _BookReadingDetailState extends State<BookReadingDetail> {
  late Book bookInfo;
  List<ReadingLog> logs = [];
  late ReadingProgress progress;
  bool isLoading = true;

  void initState() {
    super.initState();
    _initData();
  }

  Future<void> _initData() async {
    setState(() => isLoading = true);

    final results = await Future.wait([loadBook(), loadLog(), loadProgress()]);

    final bookData = results[0] as Book?;
    final logData = results[1] as List<ReadingLog>;
    final progressData = results[2] as ReadingProgress?;

    if (progressData == null) {
      if (!mounted) return;
      setState(() => isLoading = false);
      return;
    }

    if (!mounted) return;

    setState(() {
      bookInfo = bookData!;
      logs = logData;
      progress = progressData;
      isLoading = false;
    });
  }

  Future<Book?> loadBook() async {
    return await BookService().getById(widget.bookId);
  }

  Future<List<ReadingLog>> loadLog() async {
    final user = context.read<AuthService>().currentUser;
    final uid = user?.id;
    return await ReadingLogService().getLogsByBook(uid!, widget.bookId);
  }

  Future<ReadingProgress?> loadProgress() async {
    final user = context.read<AuthService>().currentUser;
    final uid = user?.id;
    return await ReadingProgressService().getByUserAndBook(uid!, widget.bookId);
  }

  String _formatDate(DateTime date) {
    return "${date.day}/${date.month}/${date.year}";
  }

  String _formatDuration(DateTime start, DateTime end) {
    final diff = end.difference(start);
    final h = diff.inHours;
    final m = diff.inMinutes % 60;
    return "${h}h ${m}m";
  }

  void showMoreModal() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  "Select Task",
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 4),
                const Divider(color: AppColors.accent, thickness: 1.5),

                ListTile(
                  leading: const Icon(Icons.edit, color: AppColors.primary),
                  title: const Text(
                    "Edit Book Detail",
                    style: TextStyle(fontSize: 20),
                  ),
                  onTap: () async {
                    Navigator.pop(context);

                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => BookDetail(book: bookInfo),
                      ),
                    );

                    await _initData();
                  },
                ),

                ListTile(
                  leading: const Icon(Icons.list, color: AppColors.primary),
                  title: const Text(
                    "Log History",
                    style: TextStyle(fontSize: 20),
                  ),
                  onTap: () async {
                    Navigator.pop(context);

                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => LogHistory(bookId: progress.bookId),
                      ),
                    );

                    await _initData();
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final book = bookInfo;

    return Scaffold(
      extendBodyBehindAppBar: true,

      appBar: CustomAppBar(
        showSave: false,
        iconColor: Colors.white,
        extraActions: [
          IconButton(
            icon: const Icon(Icons.more_vert),
            color: Colors.white,
            iconSize: 36,
            onPressed: showMoreModal,
          ),
        ],
      ),

      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Container(
                              width: double.infinity,
                              padding: EdgeInsets.only(
                                top:
                                    MediaQuery.of(context).padding.top +
                                    kToolbarHeight +
                                    10,
                                bottom: 0,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.primary,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  20,
                                  0,
                                  20,
                                  20,
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      progress.bookTitle,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 40,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),

                                    const SizedBox(height: 12),

                                    Padding(
                                      padding: const EdgeInsets.only(left: 140),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            book.authors.isNotEmpty
                                                ? book.authors.join(', ')
                                                : "-",
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 20,
                                            ),
                                          ),

                                          const SizedBox(height: 8),

                                          Text(
                                            book.publisher.isNotEmpty
                                                ? book.publisher
                                                : "-",
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 20,
                                            ),
                                          ),

                                          const SizedBox(height: 8),

                                          Text(
                                            book.publishDate.isNotEmpty
                                                ? _formatDate(
                                                    DateTime.parse(
                                                      book.publishDate,
                                                    ),
                                                  )
                                                : "-",
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 20,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),

                            Positioned(
                              left: 20,
                              bottom: -40,
                              child: Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(12),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(
                                        alpha: 0.3,
                                      ),
                                      blurRadius: 12,
                                      offset: const Offset(0, 6),
                                    ),
                                  ],
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: SizedBox(
                                    width: 110,
                                    child: AspectRatio(
                                      aspectRatio: 2 / 3,
                                      child: Image.network(
                                        book.image,
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, _, _) => Container(
                                          color: Colors.grey[300],
                                          child: const Icon(Icons.broken_image),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 60),

                        Padding(
                          padding: EdgeInsetsGeometry.all(20),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: _infoCard(
                                      title: "Total Pages",
                                      value: "${progress.totalPage}",
                                      icon: Icons.menu_book,
                                    ),
                                  ),

                                  const SizedBox(width: 12),

                                  Expanded(
                                    child: _infoCard(
                                      title: "Start Date",
                                      value: _formatDate(progress.startDate),
                                      icon: Icons.calendar_today,
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 20),

                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "Description",
                                    style: TextStyle(
                                      color: AppColors.textPrimary,
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),

                                  const SizedBox(height: 12),

                                  Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.all(16),
                                    decoration: BoxDecoration(
                                      color: Colors.grey.withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      book.description.isNotEmpty
                                          ? book.description
                                          : "No description",
                                      style: const TextStyle(
                                        fontSize: 16,
                                        height: 1.5,
                                      ),
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 20),

                              InkWell(
                                onTap: () async {
                                  await Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => AddProgress(
                                        book: book,
                                        progress: progress,
                                      ),
                                    ),
                                  );

                                  await _initData();
                                },

                                borderRadius: BorderRadius.circular(16),
                                child: Container(
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          const Text(
                                            "Reading Progress",
                                            style: TextStyle(
                                              fontSize: 18,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),

                                          Icon(
                                            Icons.edit,
                                            size: 20,
                                            color: AppColors.primary,
                                          ),
                                        ],
                                      ),

                                      const SizedBox(height: 12),

                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(8),
                                        child: LinearProgressIndicator(
                                          value: progress.totalPage == 0
                                              ? 0
                                              : progress.currentPage /
                                                    progress.totalPage,
                                          minHeight: 10,
                                          backgroundColor: Colors.grey
                                              .withValues(alpha: 0.2),
                                        ),
                                      ),

                                      const SizedBox(height: 8),

                                      Text(
                                        "${progress.currentPage} / ${progress.totalPage} pages",
                                        style: TextStyle(
                                          fontSize: 16,
                                          color: Colors.grey[700],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),

                              const SizedBox(height: 12),

                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      const Text(
                                        "Reading Log",
                                        style: TextStyle(
                                          fontSize: 20,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      TextButton(
                                        onPressed: () async {
                                          await Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (_) => LogHistory(
                                                bookId: progress.bookId,
                                              ),
                                            ),
                                          );

                                          await _initData();
                                        },
                                        child: const Text("See all"),
                                      ),
                                    ],
                                  ),

                                  const SizedBox(height: 12),

                                  if (isLoading)
                                    const Center(
                                      child: CircularProgressIndicator(),
                                    )
                                  else if (logs.isEmpty)
                                    const Text("No reading log yet")
                                  else
                                    Column(
                                      children: logs.take(3).map((log) {
                                        return Container(
                                          margin: const EdgeInsets.only(
                                            bottom: 10,
                                          ),
                                          padding: const EdgeInsets.all(12),
                                          decoration: BoxDecoration(
                                            color: Colors.white,
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                          ),
                                          child: Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.start,
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              const Icon(
                                                Icons.menu_book,
                                                size: 20,
                                                color: AppColors.primary,
                                              ),

                                              const SizedBox(width: 12),

                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      "Read ${log.pagesRead} pages",
                                                      style: const TextStyle(
                                                        fontWeight:
                                                            FontWeight.w500,
                                                      ),
                                                    ),

                                                    const SizedBox(height: 4),

                                                    Text(
                                                      _formatDate(log.date),
                                                      style: const TextStyle(
                                                        color: Colors.grey,
                                                        fontSize: 12,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),

                                              Text(
                                                _formatDuration(
                                                  log.startTime,
                                                  log.endTime,
                                                ),
                                                style: const TextStyle(
                                                  fontSize: 12,
                                                ),
                                              ),
                                            ],
                                          ),
                                        );
                                      }).toList(),
                                    ),
                                ],
                              ),

                              const SizedBox(height: 12),

                              if (progress.status ==
                                  ReadingStatus.complete) ...[
                                const SizedBox(height: 12),

                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Text(
                                          "Review",
                                          style: TextStyle(
                                            color: AppColors.textPrimary,
                                            fontSize: 20,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Row(
                                          children: List.generate(5, (index) {
                                            final rating = progress.rating ?? 0;

                                            return Icon(
                                              index < rating
                                                  ? Icons.star
                                                  : Icons.star_border,
                                              color: rating == 0
                                                  ? Colors.grey
                                                  : Colors.amber,
                                              size: 20,
                                            );
                                          }),
                                        ),
                                      ],
                                    ),

                                    const SizedBox(height: 12),

                                    Container(
                                      width: double.infinity,
                                      padding: const EdgeInsets.all(16),
                                      decoration: BoxDecoration(
                                        color: Colors.grey.withValues(
                                          alpha: 0.1,
                                        ),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Text(
                                        progress.notes ?? "No review",
                                        style: const TextStyle(
                                          fontSize: 16,
                                          height: 1.5,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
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

  Widget _infoCard({
    required String title,
    required String value,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppColors.primary),

              const SizedBox(width: 8),

              Text(
                title,
                style: TextStyle(color: Colors.grey[600], fontSize: 14),
              ),
            ],
          ),

          const SizedBox(height: 12),

          Text(
            value,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
