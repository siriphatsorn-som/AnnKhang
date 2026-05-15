import 'package:cloud_firestore/cloud_firestore.dart';

class ReadingLog {
  String id;
  String userId;
  String bookId;
  DateTime date;
  int pagesRead;
  DateTime startTime;
  DateTime endTime;
  DateTime createdAt;

  ReadingLog({
    required this.id,
    required this.userId,
    required this.bookId,
    required this.date,
    required this.pagesRead,
    required this.startTime,
    required this.endTime,
    required this.createdAt,
  });

  factory ReadingLog.fromDoc(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    return ReadingLog(
      id: doc.id,
      userId: data['userId'],
      bookId: data['bookId'],
      date: (data['date'] as Timestamp).toDate(),
      pagesRead: data['pagesRead'],
      startTime: (data['startTime'] as Timestamp).toDate(),
      endTime: (data['endTime'] as Timestamp).toDate(),
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'bookId': bookId,
      'date': date,
      'pagesRead': pagesRead,
      'startTime': startTime,
      'endTime': endTime,
      'createdAt': createdAt,
    };
  }
}
