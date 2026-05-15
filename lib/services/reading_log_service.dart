import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/reading_log.dart';

class ReadingLogService {
  final _collection = FirebaseFirestore.instance.collection('reading_logs');

  Future<void> addLog(ReadingLog log) async {
    await _collection.add(log.toMap());
  }

  Future<List<ReadingLog>> getLogs(String userId) async {
    final snapshot = await _collection.where('userId', isEqualTo: userId).get();

    return snapshot.docs.map((d) => ReadingLog.fromDoc(d)).toList();
  }

  Future<List<ReadingLog>> getLogsByBook(String userId, String bookId) async {
    final snapshot = await _collection
        .where('userId', isEqualTo: userId)
        .where('bookId', isEqualTo: bookId)
        .get();

    return snapshot.docs.map((d) => ReadingLog.fromDoc(d)).toList();
  }

  Future<void> deleteLog(String id) async {
    await _collection.doc(id).delete();
  }

  Future<void> deleteLogsByBook(String userId, String bookId) async {
    final snapshot = await _collection
        .where('userId', isEqualTo: userId)
        .where('bookId', isEqualTo: bookId)
        .get();

    for (var doc in snapshot.docs) {
      await doc.reference.delete();
    }
  }
}
