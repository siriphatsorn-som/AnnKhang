import 'package:ann_khang/services/reading_log_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/reading_progress.dart';

class ReadingProgressService {
  final CollectionReference _collection = FirebaseFirestore.instance.collection(
    'reading_progress',
  );

  Future<void> addProgress(ReadingProgress progress) async {
    await _collection.add(progress.toMap());
  }

  Future<List<ReadingProgress>> getUserProgress(String userId) async {
    final snapshot = await _collection.where('userId', isEqualTo: userId).get();

    return snapshot.docs.map((doc) => ReadingProgress.fromDoc(doc)).toList();
  }

  Stream<List<ReadingProgress>> streamUserProgress(String userId) {
    return _collection
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs.map((doc) => ReadingProgress.fromDoc(doc)).toList(),
        );
  }

  Future<List<ReadingProgress>> getByStatus(
    String userId,
    ReadingStatus status,
  ) async {
    final snapshot = await _collection
        .where('userId', isEqualTo: userId)
        .where('status', isEqualTo: status.name)
        .get();

    return snapshot.docs.map((doc) => ReadingProgress.fromDoc(doc)).toList();
  }

  Stream<List<ReadingProgress>> streamByStatus(
    String userId,
    ReadingStatus status,
  ) {
    return _collection
        .where('userId', isEqualTo: userId)
        .where('status', isEqualTo: status.name)
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs.map((doc) => ReadingProgress.fromDoc(doc)).toList(),
        );
  }

  Future<ReadingProgress?> getByUserAndBook(
    String userId,
    String bookId,
  ) async {
    final snapshot = await _collection
        .where('userId', isEqualTo: userId)
        .where('bookId', isEqualTo: bookId)
        .limit(1)
        .get();

    if (snapshot.docs.isNotEmpty) {
      return ReadingProgress.fromDoc(snapshot.docs.first);
    }
    return null;
  }

  Future<void> recalculateProgress(String uid, String bookId) async {
    final logs = await ReadingLogService().getLogsByBook(uid, bookId);

    int currentPage = 0;
    for (var log in logs) {
      if (log.pagesRead > currentPage) {
        currentPage = log.pagesRead;
      }
    }

    final snapshot = await _collection
        .where('userId', isEqualTo: uid)
        .where('bookId', isEqualTo: bookId)
        .limit(1)
        .get();

    if (snapshot.docs.isEmpty) return;

    final doc = snapshot.docs.first;

    final totalPage = doc['totalPage'] ?? 0;
    print("recalulate : ${currentPage}");

    ReadingStatus status;
    if (currentPage == 0) {
      status = ReadingStatus.wishlist;
    } else if (currentPage >= totalPage) {
      status = ReadingStatus.complete;
    } else {
      status = ReadingStatus.reading;
    }

    await doc.reference.update({
      'currentPage': currentPage,
      'status': status.name,
    });
  }

  Future<void> updateProgress(String docId, Map<String, dynamic> data) async {
    await _collection.doc(docId).update(data);
  }

  Future<void> deleteProgress(String docId) async {
    await _collection.doc(docId).delete();
  }
}
