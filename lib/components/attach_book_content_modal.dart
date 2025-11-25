import 'package:flutter/material.dart';
import 'package:file_selector/file_selector.dart';
import '../models/book_model.dart';
import '../models/read_book_model.dart';
import 'app_theme.dart';
import 'custom_toast.dart';

class AttachBookContentModal extends StatefulWidget {
  final BookModel book;
  final Function(ReadBookModel) onAttach;

  const AttachBookContentModal({
    super.key,
    required this.book,
    required this.onAttach,
  });

  @override
  State<AttachBookContentModal> createState() => _AttachBookContentModalState();
}

class _AttachBookContentModalState extends State<AttachBookContentModal> {
  String? selectedFilePath;
  bool isLoading = false;

  Future<void> _pickFile() async {
    try {
      final typeGroup = XTypeGroup(
        label: 'Text files',
        extensions: ['txt'],
      );
      
      final file = await openFile(
        acceptedTypeGroups: [typeGroup],
      );

      if (file != null) {
        setState(() {
          selectedFilePath = file.path;
        });
      }
    } catch (e) {
      if (mounted) {
        CustomToast.showError(context, 'Error picking file: $e');
      }
    }
  }

  Future<void> _attachFile() async {
    if (selectedFilePath == null) {
      CustomToast.showError(context, 'Please select a file first');
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      // Create a ReadBookModel with the selected file
      final readBook = ReadBookModel(
        bookId: widget.book.id,
        txtFileAssets: selectedFilePath!,
      );

      // Call the onAttach callback
      await widget.onAttach(readBook);

      if (!mounted) return;
      Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      CustomToast.showError(context, 'Error attaching file: $e');
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        width: double.infinity,
        constraints: const BoxConstraints(maxWidth: 400),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: AppColors.backgroundGradient,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withAlpha(51)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Attach Book Content',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: Colors.white),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withAlpha(26),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.white.withAlpha(51)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      selectedFilePath?.split(RegExp(r'[/\\]')).last ?? 'No file selected',
                      style: const TextStyle(color: Colors.white),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton.icon(
                    onPressed: _pickFile,
                    icon: const Icon(Icons.upload_file),
                    label: const Text('Choose File'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: isLoading ? null : _attachFile,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : const Text('Attach Content'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Helper function to show the modal
void showAttachBookContentModal(
  BuildContext context,
  BookModel book,
  Function(ReadBookModel) onAttach,
) {
  showDialog(
    context: context,
    builder: (context) => AttachBookContentModal(
      book: book,
      onAttach: onAttach,
    ),
  );
} 