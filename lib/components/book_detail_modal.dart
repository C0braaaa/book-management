import 'dart:io';
import 'package:flutter/material.dart';
import '../models/book_model.dart';
import '../models/read_book_model.dart';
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

class BookDetailModal extends StatelessWidget {
  final BookModel book;
  final ReadBookModel? readBook;
  final VoidCallback? onReadPressed;

  const BookDetailModal({
    super.key,
    required this.book,
    this.readBook,
    this.onReadPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        width: double.infinity,
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.8,
          maxWidth: 500,
        ),
        decoration: BoxDecoration(
          gradient: AppColors.backgroundGradient,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withAlpha(51)), // 0.2 opacity = 51 in alpha
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header với nút đóng
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  IconButton(
                    icon: const Icon(Icons.close, color: AppColors.textPrimary),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
            // Nội dung cuộn được
            Flexible(
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Ảnh bìa và preview
                      SizedBox(
                        height: 200,
                        child: Row(
                          children: [
                            // Ảnh bìa chính
                            Expanded(
                              flex: 2,
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: buildBookImage(book.coverImage, fit: BoxFit.cover),
                              ),
                            ),
                            const SizedBox(width: 16),
                            // Các ảnh preview
                            Expanded(
                              flex: 3,
                              child: ListView.separated(
                                scrollDirection: Axis.horizontal,
                                itemCount: book.previewImages.length,
                                separatorBuilder: (context, index) => 
                                    const SizedBox(width: 8),
                                itemBuilder: (context, index) => ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: buildBookImage(book.previewImages[index], fit: BoxFit.cover),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      // Thông tin sách
                      Text(
                        book.title,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      _buildInfoRow('Author', book.author),
                      _buildInfoRow('Publisher', book.publisher),
                      _buildInfoRow('Year', book.publishYear.toString()),
                      _buildInfoRow('Category', book.category),
                      if (book.description != null) ...[
                        const SizedBox(height: 16),
                        const Text(
                          'Description',
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          book.description!,
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 14,
                          ),
                        ),
                      ],
                      if (readBook != null && readBook!.txtFileAssets.isNotEmpty) ...[
                        const SizedBox(height: 24),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: () {
                              Navigator.of(context).pop();
                              onReadPressed?.call();
                            },
                            icon: const Icon(Icons.book, color: AppColors.textPrimary),
                            label: const Text('Read Book'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              label,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 14,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Helper function để hiển thị modal
void showBookDetail(
  BuildContext context,
  BookModel book, {
  ReadBookModel? readBook,
  VoidCallback? onReadPressed,
}) {
  showDialog(
    context: context,
    builder: (context) => BookDetailModal(
      book: book,
      readBook: readBook,
      onReadPressed: onReadPressed,
    ),
  );
}