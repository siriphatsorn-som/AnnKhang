import 'package:cloud_firestore/cloud_firestore.dart';

class Book {
  String id;
  String title;
  String isbn;
  int totalPage;
  String language;
  String image;
  String description;
  List<String> authors;
  List<String> category;
  String publisher;
  String publishDate;

  Book({
    required this.id,
    required this.title,
    required this.isbn,
    required this.totalPage,
    required this.language,
    required this.image,
    required this.description,
    required this.authors,
    required this.category,
    required this.publisher,
    required this.publishDate,
  });

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'title_lower': title.toLowerCase(),
      'isbn': isbn,
      'total_page': totalPage,
      'language': language,
      'image': image,
      'description': description,
      'authors': authors,
      'authors_lower': authors.map((a) => a.toLowerCase()).toList(),
      'category': category,
      'category_lower': category.map((c) => c.toLowerCase()).toList(),
      'publisher': publisher,
      'publisher_lower': publisher.toLowerCase(),
      'publish_date': publishDate,
    };
  }

  factory Book.fromDoc(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    return Book(
      id: doc.id,
      title: data['title'] ?? '',
      isbn: data['isbn'] ?? '',
      totalPage: (data['total_page'] ?? 0) is int
          ? data['total_page']
          : (data['total_page'] ?? 0).toInt(),
      language: data['language'] ?? '',
      image: data['image'] ?? '',
      description: data['description'] ?? '',
      authors: List<String>.from(data['authors'] ?? []),
      category: List<String>.from(data['category'] ?? []),
      publisher: data['publisher'] ?? '',
      publishDate: data['publish_date'] ?? '',
    );
  }

  @override
  String toString() {
    return 'Book(title: $title, isbn: $isbn, totalPage: $totalPage, '
        'language: $language, image: $image,'
        'description: $description, authors: $authors)'
        'category: $category, publisher: $publisher'
        'publishDate: $publishDate';
  }
}
