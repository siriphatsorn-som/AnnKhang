import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/book.dart';

class SearchService {
  static final _db = FirebaseFirestore.instance;

  static Future<List<Book>> search(String query) async {
    if (query.trim().isEmpty) return [];

    final q = query.toLowerCase().trim();

    try {
      final results = await Future.wait([
        _searchByTitle(q),
        _searchByAuthor(q),
        _searchByCategory(q),
        _searchByKeywords(q),
      ]);

      final Map<String, QueryDocumentSnapshot> uniqueDocs = {};

      for (var snap in results) {
        for (var doc in snap.docs) {
          uniqueDocs[doc.id] = doc;
        }
      }

      return uniqueDocs.values.map(_mapToBook).toList();
    } catch (e) {
      print("Search error: $e");
      return [];
    }
  }

  static Future<QuerySnapshot> _searchByTitle(String q) {
    return _db
        .collection('books')
        .where('title_lower', isGreaterThanOrEqualTo: q)
        .where('title_lower', isLessThanOrEqualTo: q + '\uf8ff')
        .limit(20)
        .get();
  }

  static Future<QuerySnapshot> _searchByAuthor(String q) {
    return _db
        .collection('books')
        .where('authors_lower', arrayContains: q)
        .limit(20)
        .get();
  }

  static Future<QuerySnapshot> _searchByCategory(String q) {
    return _db
        .collection('books')
        .where('category_lower', arrayContains: q)
        .limit(20)
        .get();
  }

  static Future<QuerySnapshot> _searchByKeywords(String q) {
    return _db
        .collection('books')
        .where('keywords', arrayContains: q)
        .limit(20)
        .get();
  }

  static Book _mapToBook(QueryDocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    return Book(
      id: doc.id,
      title: data['title'] ?? '',
      isbn: data['isbn'] ?? '',
      totalPage: data['total_page'] ?? 0,
      language: data['language'] ?? '',
      image: data['image'] ?? '',
      publisher: data['publisher'] ?? '',
      category: List<String>.from(data['category'] ?? []),
      publishDate: data['publish_date'] ?? '',
      description: data['description'] ?? '',
      authors: List<String>.from(data['authors'] ?? []),
    );
  }
}
