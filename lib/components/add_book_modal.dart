import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import '../models/book_model.dart';
import '../components/app_theme.dart';
import '../components/app_elevated_button.dart';
import '../components/app_text_field.dart';
import '../components/image_picker_field.dart'; // Thêm dòng này
import '../utils/shared_prefs.dart';

class AddBookModal extends StatefulWidget {
  final Future<void> Function(BookModel) onAdd;
  final BookModel? book;
  final bool isEdit;

  const AddBookModal({
    super.key,
    required this.onAdd,
    this.book,
    this.isEdit = false,
  });

  @override
  State<AddBookModal> createState() => _AddBookModalState();
}

class _AddBookModalState extends State<AddBookModal> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _authorController = TextEditingController();
  final _publisherController = TextEditingController();
  final _publishYearController = TextEditingController();
  final _coverImageController = TextEditingController();
  final _descriptionController = TextEditingController();
  final List<TextEditingController> _previewImageControllers =
      List.generate(3, (_) => TextEditingController());

  final ImagePicker _picker = ImagePicker();

  final List<String> _categories = [
    'Fantasy',
    'Children',
    'Fiction',
    'Science',
    'Biography',
  ];
  String? _selectedCategory;

  bool get isOriginalBook =>
      widget.book != null &&
      defaultBooks.any((b) => b.id == widget.book!.id);

  @override
  void initState() {
    super.initState();
    if (widget.book != null) {
      _titleController.text = widget.book!.title;
      _authorController.text = widget.book!.author;
      _publisherController.text = widget.book!.publisher;
      _publishYearController.text = widget.book!.publishYear.toString();
      _coverImageController.text = widget.book!.coverImage;
      _descriptionController.text = widget.book!.description ?? '';
      _selectedCategory = widget.book!.category;
      for (int i = 0; i < _previewImageControllers.length; i++) {
        _previewImageControllers[i].text =
            (widget.book!.previewImages.length > i)
                ? widget.book!.previewImages[i]
                : '';
      }
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _authorController.dispose();
    _publisherController.dispose();
    _publishYearController.dispose();
    _coverImageController.dispose();
    _descriptionController.dispose();
    for (var c in _previewImageControllers) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pickImage(TextEditingController controller) async {
    if (isOriginalBook) return;
    final pickedFile = await _picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      controller.text = pickedFile.path;
      setState(() {});
    }
  }

  void _clearImage(TextEditingController controller) {
    controller.clear();
    setState(() {});
  }

 void _submit() async {
    if (_formKey.currentState!.validate()) {
      String newId = widget.isEdit && widget.book != null
          ? widget.book!.id
          : ((await SharedPrefs.getBooks()).length + 1).toString();

      final book = BookModel(
        id: newId,
        title: _titleController.text,
        author: _authorController.text,
        publisher: _publisherController.text,
        publishYear: int.tryParse(_publishYearController.text) ?? 0,
        coverImage: _coverImageController.text,
        category: _selectedCategory ?? '',
        description: _descriptionController.text,
        previewImages: _previewImageControllers.map((c) => c.text).toList(),
      );
      await widget.onAdd(book);
      if (!mounted) return;
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: LayoutBuilder(
        builder: (context, constraints) {
          return Container(
            width: double.infinity,
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.95,
              maxWidth: 500,
            ),
            decoration: BoxDecoration(
              gradient: AppColors.backgroundGradient,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white.withAlpha(51)),
            ),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.close, color: AppColors.textPrimary),
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                      ],
                    ),
                    Text(
                      widget.isEdit ? 'Edit Book' : 'Add New Book',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 20),
                    AppTextField(
                      controller: _titleController,
                      labelText: 'Book Title',
                      validator: (v) => v == null || v.isEmpty ? 'Enter book title' : null,
                      enabled: !isOriginalBook,
                    ),
                    const SizedBox(height: 12),
                    AppTextField(
                      controller: _authorController,
                      labelText: 'Author',
                      validator: (v) => v == null || v.isEmpty ? 'Enter author name' : null,
                      enabled: !isOriginalBook,
                    ),
                    const SizedBox(height: 12),
                    AppTextField(
                      controller: _publisherController,
                      labelText: 'Publisher',
                      validator: (v) => v == null || v.isEmpty ? 'Enter publisher name' : null,
                      enabled: !isOriginalBook,
                    ),
                    const SizedBox(height: 12),
                    AppTextField(
                      controller: _publishYearController,
                      labelText: 'Publish Year',
                      keyboardType: TextInputType.number,
                      validator: (v) => v == null || v.isEmpty ? 'Enter publish year' : null,
                      enabled: !isOriginalBook,
                    ),
                    const SizedBox(height: 12),
                    ImagePickerField(
                      controller: _coverImageController,
                      label: 'Cover Image',
                      enabled: !isOriginalBook,
                      onPick: () => _pickImage(_coverImageController),
                      onClear: () => _clearImage(_coverImageController),
                    ),
                    const SizedBox(height: 12),
                    ...List.generate(
                      3,
                      (i) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: ImagePickerField(
                          controller: _previewImageControllers[i],
                          label: 'Preview Image ${i + 1}',
                          enabled: !isOriginalBook,
                          onPick: () => _pickImage(_previewImageControllers[i]),
                          onClear: () => _clearImage(_previewImageControllers[i]),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField2<String>(
                      value: _selectedCategory,
                      decoration: InputDecoration(
                        labelText: 'Category',
                        labelStyle: const TextStyle(color: AppColors.textSecondary),
                        filled: true,
                        fillColor: Colors.transparent,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: Color.fromARGB(255, 255, 255, 255)),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: Color.fromARGB(255, 255, 255, 255)),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: AppColors.primary),
                        ),
                        hintStyle: const TextStyle(color: Color.fromARGB(255, 255, 255, 255)),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      ),
                      items: _categories
                          .map((cat) => DropdownMenuItem(
                                value: cat,
                                child: Text(
                                  cat,
                                  style: const TextStyle(color: Colors.black), // Dropdown menu: màu đen
                                ),
                              ))
                          .toList(),
                      onChanged: isOriginalBook
                          ? null
                          : (value) {
                              setState(() {
                                _selectedCategory = value;
                              });
                            },
                      validator: (v) => v == null || v.isEmpty ? 'Please select category' : null,
                      style: const TextStyle(color: Colors.white), // Text trên field là trắng
                      iconStyleData: const IconStyleData(
                        icon: Icon(Icons.arrow_drop_down, color: Colors.white),
                      ),
                      dropdownStyleData: DropdownStyleData(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        elevation: 4,
                        offset: const Offset(0, 0),
                        useSafeArea: true,
                        maxHeight: 200,
                      ),
                      menuItemStyleData: const MenuItemStyleData(
                        height: 44,
                      ),
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      controller: _descriptionController,
                      labelText: 'Description',
                      maxLines: 3,
                      validator: null,
                      enabled: !isOriginalBook,
                    ),
                    const SizedBox(height: 20),
                    Align(
                      alignment: Alignment.center,
                      child: SizedBox(
                        width: 200,
                        child: AppElevatedButton(
                          text: widget.isEdit ? 'Update Book' : 'Add Book',
                          onPressed: isOriginalBook ? null : _submit,
                          borderRadius: const BorderRadius.all(Radius.circular(20)),
                          height: 38,
                          gradient: LinearGradient(
                            colors: [
                              const Color(0xFF6EE7B7),
                              const Color(0xFF3B82F6),
                            ],
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                          ),
                          borderColor: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}