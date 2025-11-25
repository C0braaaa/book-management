import 'dart:io';
import 'package:flutter/material.dart';
import '../models/book_model.dart';
import 'book_detail_modal.dart';
import 'app_theme.dart';

Widget buildBookImage(String path, {BoxFit fit = BoxFit.cover}) {
  if (path.isEmpty) {
    return const Icon(Icons.image, size: 48, color: Colors.grey);
  }
  if (path.startsWith('/')) {
    return Image.file(File(path), fit: fit);
  } else if (path.startsWith('http')) {
    return Image.network(path, fit: fit);
  } else {
    return Image.asset(path, fit: fit);
  }
}

class BookGrid extends StatelessWidget {
  final List<BookModel> books;
  final String title;
  final VoidCallback? onSeeAllPressed;
  final Function(BookModel)? onBookTap;
  
  const BookGrid({
    super.key,
    required this.books,
    required this.title,
    this.onSeeAllPressed,
    this.onBookTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Header với tiêu đề và nút See All
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        // Grid sách
        SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2, // 2 sách trên một hàng
                childAspectRatio: 0.65, // Tỷ lệ khung hình của mỗi sách
                crossAxisSpacing: 16, // Khoảng cách giữa các sách theo chiều ngang
                mainAxisSpacing: 16, // Khoảng cách giữa các hàng
              ),
              itemCount: books.length,
              itemBuilder: (context, index) {
                final book = books[index];
                return GestureDetector(
                  onTap: () {
                    if (onBookTap != null) {
                      onBookTap!(book);
                    } else {
                      showBookDetail(context, book);
                    }
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withAlpha(51), // 0.2 opacity = 51 in alpha
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: buildBookImage(book.coverImage, fit: BoxFit.cover),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}