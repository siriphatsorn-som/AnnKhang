import 'package:ann_khang/component/custom_app_bar.dart';
import 'package:ann_khang/models/book.dart';
import 'package:ann_khang/services/auth_service.dart';
import 'package:provider/provider.dart';
import '../models/reading_progress.dart';
import 'package:ann_khang/services/book_service.dart';
import '../services/reading_progress_service.dart';
import 'package:ann_khang/services/image_service.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../theme/app_color.dart';
import 'dart:io';

class BookDetail extends StatefulWidget {
  final Book book;

  const BookDetail({super.key, required this.book});

  @override
  State<BookDetail> createState() => _BookDetailState();
}

class _BookDetailState extends State<BookDetail> {
  final _formKey = GlobalKey<FormState>();

  final titleController = TextEditingController();
  final isbnController = TextEditingController();
  final pageController = TextEditingController();
  final languageController = TextEditingController();
  final descriptionController = TextEditingController();
  final publisherController = TextEditingController();
  final publishDateController = TextEditingController();
  List<TextEditingController> authorControllers = [TextEditingController()];
  List<TextEditingController> catacoriesControllers = [TextEditingController()];
  File? selectedImage;

  ReadingStatus selectedStatus = ReadingStatus.wishlist;

  bool isLoading = false;

  @override
  void initState() {
    super.initState();

    final book = widget.book;

    titleController.text = book.title;
    isbnController.text = book.isbn;
    pageController.text = book.totalPage.toString();
    languageController.text = book.language;
    descriptionController.text = book.description;
    publisherController.text = book.publisher;
    publishDateController.text = book.publishDate;

    authorControllers = book.authors
        .map((a) => TextEditingController(text: a))
        .toList();

    catacoriesControllers = book.category
        .map((c) => TextEditingController(text: c))
        .toList();

    if (authorControllers.isEmpty) {
      authorControllers = [TextEditingController()];
    }

    if (catacoriesControllers.isEmpty) {
      catacoriesControllers = [TextEditingController()];
    }
  }

  @override
  void dispose() {
    titleController.dispose();
    isbnController.dispose();
    pageController.dispose();
    languageController.dispose();
    descriptionController.dispose();
    publisherController.dispose();
    publishDateController.dispose();

    for (var c in authorControllers) {
      c.dispose();
    }

    for (var c in catacoriesControllers) {
      c.dispose();
    }

    super.dispose();
  }

  Future<void> pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);

    if (picked != null) {
      setState(() {
        selectedImage = File(picked.path);
      });
    }
  }

  void addAuthor() {
    setState(() {
      authorControllers.add(TextEditingController());
    });
  }

  void removeAuthor(int index) {
    setState(() {
      authorControllers.removeAt(index);
    });
  }

  void addCatagory() {
    setState(() {
      catacoriesControllers.add(TextEditingController());
    });
  }

  void removeCatagory(int index) {
    setState(() {
      catacoriesControllers.removeAt(index);
    });
  }

  bool isBookChanged(Book oldBook, Book newBook) {
    return oldBook.title != newBook.title ||
        oldBook.isbn != newBook.isbn ||
        oldBook.totalPage != newBook.totalPage ||
        oldBook.language != newBook.language ||
        oldBook.image != newBook.image ||
        oldBook.publisher != newBook.publisher ||
        oldBook.publishDate != newBook.publishDate ||
        oldBook.description != newBook.description ||
        oldBook.category.toString() != newBook.category.toString() ||
        oldBook.authors.toString() != newBook.authors.toString();
  }

  void submit() async {
    if (isLoading) return;

    if (!_formKey.currentState!.validate()) return;

    setState(() => isLoading = true);

    try {
      String imageUrl = "";

      if (selectedImage != null) {
        final url = await ImageService.upload(selectedImage!);

        if (url != null) {
          imageUrl = url;
        } else {
          print("Upload failed");
          return;
        }
      }

      final updatedBook = Book(
        id: widget.book.id,
        title: titleController.text,
        isbn: isbnController.text,
        totalPage: int.tryParse(pageController.text) ?? 0,
        language: languageController.text,
        image: imageUrl.isNotEmpty ? imageUrl : widget.book.image,
        publisher: publisherController.text,
        category: catacoriesControllers.map((c) => c.text).toList(),
        publishDate: publishDateController.text,
        description: descriptionController.text,
        authors: authorControllers.map((c) => c.text).toList(),
      );

      final user = context.read<AuthService>().currentUser;
      final uid = user?.id;

      if (uid == null) {
        print("No UID");
        return;
      }

      final changed = isBookChanged(widget.book, updatedBook);

      if (changed) {
        await BookService().update(widget.book.id, updatedBook);

        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("Book updated")));
      } else {
        print("No book changes");
      }

      final progressService = ReadingProgressService();

      final existing = await progressService.getByUserAndBook(
        uid,
        widget.book.id,
      );

      if (existing != null) {
        await progressService.updateProgress(existing.id, {
          'status': selectedStatus.name,
          'currentPage': selectedStatus == ReadingStatus.complete
              ? int.tryParse(pageController.text)
              : 0,
          'endDate': selectedStatus == ReadingStatus.complete
              ? DateTime.now()
              : null,
        });
      } else {
        await progressService.addProgress(
          ReadingProgress(
            id: '',
            userId: uid,
            bookId: widget.book.id,
            bookTitle: changed ? updatedBook.title : widget.book.title,
            bookImage: changed ? updatedBook.image : widget.book.image,
            totalPage: changed ? updatedBook.totalPage : widget.book.totalPage,
            status: selectedStatus,
            currentPage: selectedStatus == ReadingStatus.complete
                ? int.tryParse(pageController.text) ?? 0
                : 0,
            startDate: DateTime.now(),
            endDate: selectedStatus == ReadingStatus.complete
                ? DateTime.now()
                : null,
          ),
        );
      }

      if (mounted) {
        Navigator.of(context).popUntil((route) => route.isFirst);
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error: $e")));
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
          body: AbsorbPointer(
            absorbing: isLoading,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Add a book",
                    textAlign: TextAlign.left,
                    style: TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),

                  const SizedBox(height: 38),

                  Center(
                    child: Stack(
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.white, width: 4),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: selectedImage != null
                                ? Image.file(
                                    selectedImage!,
                                    width: 120,
                                    height: 180,
                                    fit: BoxFit.cover,
                                  )
                                : (widget.book.image.isNotEmpty
                                      ? Image.network(
                                          widget.book.image,
                                          width: 120,
                                          height: 180,
                                          fit: BoxFit.cover,
                                          errorBuilder:
                                              (context, error, stackTrace) {
                                                return Container(
                                                  width: 120,
                                                  height: 180,
                                                  color: Colors.grey[200],
                                                  child: const Icon(
                                                    Icons.broken_image,
                                                  ),
                                                );
                                              },
                                        )
                                      : Container(
                                          width: 120,
                                          height: 180,
                                          color: Colors.grey[200],
                                          child: const Icon(
                                            Icons.book,
                                            size: 40,
                                          ),
                                        )),
                          ),
                        ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: GestureDetector(
                            onTap: () {
                              pickImage();
                            },
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.only(
                                  topLeft: Radius.circular(12),
                                  bottomRight: Radius.circular(12),
                                ),
                              ),
                              child: const Icon(
                                Icons.camera_alt,
                                size: 20,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 38),

                  Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Basic Info",
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 12),

                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: const [
                              BoxShadow(
                                color: Colors.black12,
                                blurRadius: 4,
                                offset: Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Column(
                            children: [
                              TextFormField(
                                controller: titleController,
                                decoration: const InputDecoration(
                                  labelText: "Title *",
                                  labelStyle: TextStyle(
                                    fontSize: 22, //
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.textPrimary,
                                ),
                                validator: (value) {
                                  if (value == null || value.trim().isEmpty) {
                                    return "Title is required";
                                  }
                                  return null;
                                },
                              ),

                              const SizedBox(height: 12),

                              TextFormField(
                                controller: isbnController,
                                decoration: const InputDecoration(
                                  labelText: "ISBN",
                                  labelStyle: TextStyle(
                                    fontSize: 22, //
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.textPrimary,
                                ),
                              ),

                              const SizedBox(height: 12),

                              TextFormField(
                                controller: pageController,
                                keyboardType: TextInputType.number,
                                decoration: const InputDecoration(
                                  labelText: "Total Pages *",
                                  labelStyle: TextStyle(
                                    fontSize: 22, //
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.textPrimary,
                                ),
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return "Pages required";
                                  }
                                  if (int.tryParse(value) == null) {
                                    return "Enter valid number";
                                  }
                                  return null;
                                },
                              ),

                              const SizedBox(height: 12),

                              TextFormField(
                                controller: languageController,
                                decoration: const InputDecoration(
                                  labelText: "Language",
                                  labelStyle: TextStyle(
                                    fontSize: 16, //
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 32),

                        const Text(
                          "Creators Info",
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 12),

                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: const [
                              BoxShadow(
                                color: Colors.black12,
                                blurRadius: 4,
                                offset: Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                "Authors",
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.normal,
                                ),
                              ),

                              const SizedBox(height: 12),

                              ...List.generate(authorControllers.length, (
                                index,
                              ) {
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 12),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: TextFormField(
                                          controller: authorControllers[index],
                                          decoration: InputDecoration(
                                            border: const OutlineInputBorder(),
                                          ),
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w500,
                                            color: AppColors.textPrimary,
                                          ),
                                        ),
                                      ),

                                      const SizedBox(width: 8),

                                      if (authorControllers.length > 1)
                                        IconButton(
                                          icon: const Icon(
                                            Icons.remove_circle,
                                            color: Colors.red,
                                          ),
                                          onPressed: () => removeAuthor(index),
                                        ),
                                    ],
                                  ),
                                );
                              }),

                              Align(
                                alignment: Alignment.centerLeft,
                                child: TextButton.icon(
                                  onPressed: addAuthor,
                                  icon: const Icon(Icons.add),
                                  label: const Text("Add Author"),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 32),

                        const Text(
                          "Description",
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 12),

                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: const [
                              BoxShadow(
                                color: Colors.black12,
                                blurRadius: 4,
                                offset: Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Column(
                            children: [
                              TextFormField(
                                controller: descriptionController,
                                minLines: 5,
                                maxLines: null,
                                keyboardType: TextInputType.multiline,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.textPrimary,
                                ),
                                decoration: const InputDecoration(
                                  border: InputBorder.none,
                                  enabledBorder: InputBorder.none,
                                  focusedBorder: InputBorder.none,
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 32),

                        const Text(
                          "Publish Info",
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 12),

                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: const [
                              BoxShadow(
                                color: Colors.black12,
                                blurRadius: 4,
                                offset: Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Column(
                            children: [
                              TextFormField(
                                controller: publisherController,
                                decoration: const InputDecoration(
                                  labelText: "Publisher",
                                  labelStyle: TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.textPrimary,
                                ),
                              ),

                              const SizedBox(height: 12),

                              TextFormField(
                                controller: publishDateController,
                                readOnly: true,
                                decoration: const InputDecoration(
                                  labelText: "Publish Date",
                                  labelStyle: TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.textPrimary,
                                ),
                                onTap: () async {
                                  final date = await showDatePicker(
                                    context: context,
                                    initialDate: DateTime.now(),
                                    firstDate: DateTime(1900),
                                    lastDate: DateTime.now(),
                                  );

                                  if (date != null) {
                                    publishDateController.text =
                                        "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
                                  }
                                },
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 32),

                        const Text(
                          "Catagory",
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 12),

                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: const [
                              BoxShadow(
                                color: Colors.black12,
                                blurRadius: 4,
                                offset: Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                "Catagory",
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.normal,
                                ),
                              ),

                              const SizedBox(height: 12),

                              ...List.generate(catacoriesControllers.length, (
                                index,
                              ) {
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 12),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: TextFormField(
                                          controller:
                                              catacoriesControllers[index],
                                          decoration: InputDecoration(
                                            border: const OutlineInputBorder(),
                                          ),
                                        ),
                                      ),

                                      const SizedBox(width: 8),

                                      if (catacoriesControllers.length > 1)
                                        IconButton(
                                          icon: const Icon(
                                            Icons.remove_circle,
                                            color: Colors.red,
                                          ),
                                          onPressed: () =>
                                              removeCatagory(index),
                                        ),
                                    ],
                                  ),
                                );
                              }),

                              Align(
                                alignment: Alignment.centerLeft,
                                child: TextButton.icon(
                                  onPressed: addCatagory,
                                  icon: const Icon(Icons.add),
                                  label: const Text("Add Catagory"),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 32),

                        // status
                        const Text(
                          "Status reading",
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 12),

                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: const [
                              BoxShadow(
                                color: Colors.black12,
                                blurRadius: 4,
                                offset: Offset(0, 2),
                              ),
                            ],
                          ),
                          child: DropdownButtonFormField<ReadingStatus>(
                            value: selectedStatus,
                            decoration: const InputDecoration(
                              labelText: "Reading Status",
                              labelStyle: TextStyle(
                                fontSize: 24,
                                color: Colors.grey,
                              ),
                              border: InputBorder.none,
                            ),
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                              color: AppColors.textPrimary,
                            ),
                            items: ReadingStatus.values.map((status) {
                              return DropdownMenuItem(
                                value: status,
                                child: Text(status.name),
                              );
                            }).toList(),
                            onChanged: (value) {
                              if (value != null) {
                                setState(() {
                                  selectedStatus = value;
                                });
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 30),
                ],
              ),
            ),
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
}
