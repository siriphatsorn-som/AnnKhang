import 'package:ann_khang/component/custom_app_bar.dart';
import 'package:ann_khang/models/book.dart';
import 'package:ann_khang/models/reading_log.dart';
import 'package:ann_khang/models/reading_progress.dart';
import 'package:ann_khang/services/reading_log_service.dart';
import 'package:ann_khang/services/reading_progress_service.dart';
import 'package:ann_khang/theme/app_color.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AddProgress extends StatefulWidget {
  final Book book;
  final ReadingProgress progress;

  const AddProgress({super.key, required this.book, required this.progress});

  @override
  State<AddProgress> createState() => _AddProgressState();
}

class _AddProgressState extends State<AddProgress> {
  final pageController = TextEditingController();
  DateTime? startTime;
  DateTime? endTime;
  DateTime selectedDate = DateTime.now();
  TimeOfDay selectedTime = TimeOfDay.now();
  ReadingStatus status = ReadingStatus.reading;
  double rating = 0;
  final noteController = TextEditingController();

  bool isLoading = false;

  @override
  void initState() {
    super.initState();

    pageController.addListener(() {
      final text = pageController.text;
      final page = int.tryParse(text);

      if (page == null) return;

      if (page == widget.book.totalPage && status != ReadingStatus.complete) {
        setState(() {
          status = ReadingStatus.complete;
        });
      } else if (page < widget.book.totalPage &&
          status == ReadingStatus.complete) {
        setState(() {
          status = ReadingStatus.reading;
        });
      }
    });
  }

  Future<void> pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );

    if (date != null) {
      setState(() => selectedDate = date);
    }
  }

  Future<void> pickTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: selectedTime,
    );

    if (time != null) {
      setState(() => selectedTime = time);
    }
  }

  String _formatTime(DateTime t) {
    return "${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}";
  }

  String _calcDuration() {
    final diff = endTime!.difference(startTime!);

    final h = diff.inHours;
    final m = diff.inMinutes % 60;

    return "${h}h ${m}m";
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  void _showCongratsModal() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.emoji_events, size: 64, color: Colors.amber),

                const SizedBox(height: 16),

                const Text(
                  "Congratulations 🎉",
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 12),

                Text(
                  "You finished \"${widget.book.title}\"",
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 16),
                ),

                const SizedBox(height: 24),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                      Navigator.of(context).popUntil((route) => route.isFirst);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      "Back to Home",
                      style: TextStyle(fontSize: 16, color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> submit() async {
    if (isLoading) return;
    final page = int.tryParse(pageController.text);

    if (page == null) {
      _showError("Please enter a valid number");
      return;
    }

    if (page < 0 || page > widget.book.totalPage) {
      _showError("Page must be between 0 and ${widget.book.totalPage}");
      return;
    }

    if (startTime != null && endTime != null) {
      if (endTime!.isBefore(startTime!)) {
        _showError("End time must be after start time");
        return;
      }
    }

    if (status == ReadingStatus.complete && rating == 0) {
      _showError("Please give a rating");
      return;
    }

    setState(() => isLoading = true);

    try {
      final uid = widget.progress.userId;

      DateTime? startDateTime;
      DateTime? endDateTime;

      if (startTime != null) {
        startDateTime = DateTime(
          selectedDate.year,
          selectedDate.month,
          selectedDate.day,
          startTime!.hour,
          startTime!.minute,
        );
      }

      if (endTime != null) {
        endDateTime = DateTime(
          selectedDate.year,
          selectedDate.month,
          selectedDate.day,
          endTime!.hour,
          endTime!.minute,
        );
      }

      await ReadingLogService().addLog(
        ReadingLog(
          id: '',
          userId: uid,
          bookId: widget.book.id,
          date: selectedDate,
          pagesRead: page,
          startTime: startDateTime ?? DateTime.now(),
          endTime: endDateTime ?? DateTime.now(),
          createdAt: DateTime.now(),
        ),
      );

      await ReadingProgressService().updateProgress(widget.progress.id, {
        "currentPage": page,
        "status": status.name,
        "endDate": status == ReadingStatus.complete ? endDateTime ?? DateTime.now() : null,
        "rating": status == ReadingStatus.complete ? rating : null,
        "notes": status == ReadingStatus.complete
            ? noteController.text.trim()
            : null,
      });

      if (!mounted) return;

      if (status == ReadingStatus.complete) {
        _showCongratsModal();
      } else {
        Navigator.pop(context);

        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("Progress saved")));
      }
    } catch (e) {
      _showError("Error: $e");
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Scaffold(
          appBar: CustomAppBar(isLoading: isLoading, onSave: submit),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 40, 20, 20),
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Save reading progress",
                    style: TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),

                  const SizedBox(height: 32),

                  Row(
                    children: [
                      InkWell(
                        onTap: pickDate,
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.grey.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            "${selectedDate.day}/${selectedDate.month}/${selectedDate.year}",
                          ),
                        ),
                      ),

                      const SizedBox(width: 8),

                      InkWell(
                        onTap: pickTime,
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.grey.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(selectedTime.format(context)),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  Container(
                    margin: const EdgeInsets.only(top: 16),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              child: const Icon(
                                Icons.access_time,
                                color: AppColors.primary,
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: 4),
                            const Text(
                              "Reading Time",
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 12),

                        Row(
                          children: [
                            Expanded(
                              child: InkWell(
                                onTap: () async {
                                  final time = await showTimePicker(
                                    context: context,
                                    initialTime: TimeOfDay.now(),
                                  );

                                  if (time != null) {
                                    setState(() {
                                      startTime = DateTime(
                                        0,
                                        0,
                                        0,
                                        time.hour,
                                        time.minute,
                                      );
                                    });
                                  }
                                },
                                child: _timeBox(
                                  startTime != null
                                      ? _formatTime(startTime!)
                                      : "Start",
                                ),
                              ),
                            ),

                            const SizedBox(width: 12),

                            Expanded(
                              child: InkWell(
                                onTap: () async {
                                  final time = await showTimePicker(
                                    context: context,
                                    initialTime: TimeOfDay.now(),
                                  );

                                  if (time != null) {
                                    setState(() {
                                      endTime = DateTime(
                                        0,
                                        0,
                                        0,
                                        time.hour,
                                        time.minute,
                                      );
                                    });
                                  }
                                },
                                child: _timeBox(
                                  endTime != null
                                      ? _formatTime(endTime!)
                                      : "End",
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 12),

                        if (startTime != null && endTime != null)
                          Text(
                            "Duration: ${_calcDuration()}",
                            style: const TextStyle(
                              fontSize: 16,
                              color: Colors.grey,
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              child: const Icon(
                                Icons.bookmark,
                                color: AppColors.primary,
                                size: 24,
                              ),
                            ),

                            const SizedBox(width: 4),

                            Text(
                              "Read Page ${widget.progress.currentPage}/${widget.progress.totalPage}",
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                        TextField(
                          controller: pageController,
                          keyboardType: TextInputType.number,

                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],

                          decoration: InputDecoration(
                            hintText: "0 - ${widget.book.totalPage}",

                            filled: true,
                            fillColor: Colors.grey.withValues(alpha: 0.1),

                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 14,
                            ),

                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                          ),

                          onChanged: (value) {
                            final page = int.tryParse(value);

                            if (page == null) return;

                            if (page > widget.book.totalPage) {
                              pageController.text = widget.book.totalPage
                                  .toString();
                              pageController.selection =
                                  TextSelection.fromPosition(
                                    TextPosition(
                                      offset: pageController.text.length,
                                    ),
                                  );
                            }
                          },
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              child: const Icon(
                                Icons.emoji_events,
                                color: AppColors.primary,
                                size: 24,
                              ),
                            ),

                            const SizedBox(width: 4),

                            const Text(
                              "Read status",
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 12),

                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            color: Colors.grey.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<ReadingStatus>(
                              value: status,
                              isExpanded: true,

                              items: const [
                                DropdownMenuItem(
                                  value: ReadingStatus.reading,
                                  child: Text("Reading"),
                                ),
                                DropdownMenuItem(
                                  value: ReadingStatus.complete,
                                  child: Text("Complete"),
                                ),
                                DropdownMenuItem(
                                  value: ReadingStatus.wishlist,
                                  child: Text("Wishlist"),
                                ),
                              ],

                              onChanged: (value) {
                                if (value != null) {
                                  setState(() {
                                    status = value;
                                    if (value == ReadingStatus.complete) {
                                      pageController.text = widget
                                          .book
                                          .totalPage
                                          .toString();
                                    }
                                  });
                                }
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  if (status == ReadingStatus.complete) ...[
                    const SizedBox(height: 20),

                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                child: const Icon(
                                  Icons.star,
                                  color: AppColors.primary,
                                  size: 24,
                                ),
                              ),
                              const SizedBox(width: 4),
                              const Text(
                                "Your Rating",
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 12),

                          Row(
                            children: List.generate(5, (index) {
                              return IconButton(
                                onPressed: () {
                                  setState(() {
                                    rating = index + 1.0;
                                  });
                                },
                                icon: Icon(
                                  index < rating
                                      ? Icons.star
                                      : Icons.star_border,
                                  color: Colors.amber,
                                  size: 40,
                                ),
                              );
                            }),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                child: const Icon(
                                  Icons.comment,
                                  color: AppColors.primary,
                                  size: 24,
                                ),
                              ),
                              const SizedBox(width: 4),
                              const Text(
                                "Your Review",
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),

                          TextField(
                            controller: noteController,
                            maxLines: 3,
                            decoration: InputDecoration(
                              hintText: "Write your thoughts...",
                              filled: true,
                              fillColor: Colors.grey.withValues(alpha: 0.1),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ],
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

  Widget _timeBox(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.grey.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(text),
    );
  }
}
