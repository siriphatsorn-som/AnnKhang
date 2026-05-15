import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/book.dart';

class BookService {
  final _db = FirebaseFirestore.instance;
  final String collection = 'books';

  Future<Book?> getById(String id) async {
    try {
      final doc = await _db.collection(collection).doc(id).get();

      if (!doc.exists) return null;

      return _mapToBook(doc);
    } catch (e) {
      print("GetById error: $e");
      return null;
    }
  }

  Future<String> add(Book book) async {
    try {
      final doc = await _db.collection(collection).add({
        'title': book.title,
        'title_lower': book.title.toLowerCase(),
        'isbn': book.isbn,
        'total_page': book.totalPage,
        'language': book.language,
        'image': book.image,
        'publisher': book.publisher,
        'publisher_lower': book.publisher.toLowerCase(),
        'category': book.category,
        'category_lower': book.category.map((c) => c.toLowerCase()).toList(),
        'publish_date': book.publishDate,
        'description': book.description,
        'authors': book.authors,
        'authors_lower': book.authors.map((a) => a.toLowerCase()).toList(),
        'keywords': _buildKeywords(book),
      });

      return doc.id;
    } catch (e) {
      print("Add error: $e");
      throw Exception("Failed to add book"); // 🔥 สำคัญ
    }
  }

  Future<void> update(String id, Book book) async {
    try {
      await _db.collection(collection).doc(id).update({
        'title': book.title,
        'title_lower': book.title.toLowerCase(),
        'isbn': book.isbn,
        'total_page': book.totalPage,
        'language': book.language,
        'image': book.image,
        'publisher': book.publisher,
        'publisher_lower': book.publisher.toLowerCase(),
        'category': book.category,
        'category_lower': book.category.map((c) => c.toLowerCase()).toList(),
        'publish_date': book.publishDate,
        'description': book.description,
        'authors': book.authors,
        'authors_lower': book.authors.map((a) => a.toLowerCase()).toList(),
        'keywords': _buildKeywords(book),
      });
    } catch (e) {
      print("Update error: $e");
    }
  }

  Future<void> delete(String id) async {
    try {
      await _db.collection(collection).doc(id).delete();
    } catch (e) {
      print("Delete error: $e");
    }
  }

  Book _mapToBook(DocumentSnapshot doc) {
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

  List<String> _buildKeywords(Book book) {
    final Set<String> keywords = {};

    void addWords(String text) {
      final words = text.toLowerCase().split(RegExp(r'\s+'));

      for (var word in words) {
        for (int i = 1; i <= word.length; i++) {
          keywords.add(word.substring(0, i));
        }
      }
    }

    addWords(book.title);
    addWords(book.description);

    for (var author in book.authors) {
      addWords(author);
    }

    for (var cat in book.category) {
      addWords(cat);
    }

    addWords(book.publisher);

    return keywords.toList();
  }
}
