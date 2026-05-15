import 'package:cloud_firestore/cloud_firestore.dart';

enum ReadingStatus { wishlist, reading, complete }

class ReadingProgress {
  String id;
  String userId;
  String bookId;
  String bookTitle;
  String bookImage;
  int totalPage;
  ReadingStatus status;
  int currentPage;
  DateTime startDate;
  DateTime? endDate;
  int? rating;
  String? notes;

  ReadingProgress({
    required this.id,
    required this.userId,
    required this.bookId,
    required this.bookTitle,
    required this.bookImage,
    required this.totalPage,
    required this.status,
    this.currentPage = 0,
    required this.startDate,
    this.endDate,
    this.rating,
    this.notes,
  });

  factory ReadingProgress.fromDoc(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    return ReadingProgress(
      id: doc.id,
      userId: data['userId'],
      bookId: data['bookId'],
      bookTitle: data['bookTitle'] ?? '',
      bookImage: data['bookImage'] ?? '',
      totalPage: data['totalPage'] ?? 0,
      status: ReadingStatus.values.firstWhere((e) => e.name == data['status']),
      currentPage: data['currentPage'] ?? 0,
      startDate: (data['startDate'] as Timestamp).toDate(),
      endDate: data['endDate'] != null
          ? (data['endDate'] as Timestamp).toDate()
          : null,
      rating: data['rating'] != null
          ? (data['rating'] as num).toInt()
          : null,
      notes: data['notes'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'bookId': bookId,
      'bookTitle': bookTitle,
      'bookImage': bookImage,
      'totalPage': totalPage,
      'status': status.name,
      'currentPage': currentPage,
      'startDate': startDate,
      'endDate': endDate,
      'rating': rating,
      'notes': notes,
    };
  }
}
