import 'package:flutter/material.dart';
import 'dart:convert';
import '../utils/shared_prefs.dart';
import '../components/custom_app_bar.dart';
import '../components/app_theme.dart';
import '../components/custom_drawer.dart';
import '../components/post_header.dart';
import '../components/book_grid.dart';
import '../components/admin_book_detail_modal.dart';
import '../components/add_book_modal.dart';
import '../components/attach_book_content_modal.dart';
import '../models/book_model.dart';
import '../models/user_model.dart';
import '../models/read_book_model.dart';
import '../components/user_table.dart';
import '../components/custom_toast.dart';

class AdminPage extends StatefulWidget {
  final String email;

  const AdminPage({super.key, required this.email});

  @override
  State<AdminPage> createState() => _AdminPageState();
}

class _AdminPageState extends State<AdminPage> {
  String username = '';
  bool _showManageBooks = false;
  bool _showManageUsers = false;
  bool _showManageBookContent = false;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  List<BookModel> books = [];
  List<UserModel> users = [];
  List<ReadBookModel> readBooks = [];

  @override
  void initState() {
    super.initState();
    _loadUsername();
    _loadBooks();
    _loadUsers();
    _loadReadBooks();
  }

  Future<void> _loadUsername() async {
    final user = await SharedPrefs.findUserByEmail(widget.email);
    if (user != null && mounted) {
      setState(() {
        username = user.username;
      });
    }
  }

  Future<void> _loadBooks() async {
    final booksString = await SharedPrefs.getBooksString();
    if (booksString != null) {
      final List<dynamic> booksList = jsonDecode(booksString);
      setState(() {
        books = booksList.map((e) => BookModel.fromJson(e)).toList();
      });
    } else {
      await SharedPrefs.saveBooks(defaultBooks);
      setState(() {
        books = List<BookModel>.from(defaultBooks);
      });
    }
  }

  Future<void> _loadReadBooks() async {
    final loadedReadBooks = await SharedPrefs.getReadBooks();
    if (mounted) {
      setState(() {
        readBooks = loadedReadBooks;
      });
    }
  }

  Future<void> _saveBooksToPrefs() async {
    await SharedPrefs.saveBooks(books);
  }

  Future<void> _loadUsers() async {
    final usersString = await SharedPrefs.getUsersString();
    if (usersString != null) {
      final List<dynamic> usersList = jsonDecode(usersString);
      setState(() {
        users = usersList.map((e) => UserModel.fromJson(e)).toList();
      });
    } else {
      setState(() {
        users = List<UserModel>.from(defaultUsers);
      });
    }
  }

  Future<void> _handleManageBookSelection(bool selected) async {
    setState(() {
      _showManageBooks = selected;
      _showManageUsers = false;
      _showManageBookContent = false;
    });
  }

  Future<void> _handleManageUserSelection(bool selected) async {
    setState(() {
      _showManageUsers = selected;
      _showManageBooks = false;
      _showManageBookContent = false;
    });
    if (selected) {
      await _loadUsers();
    }
  }

  Future<void> _handleManageBookContentSelection(bool selected) async {
    setState(() {
      _showManageBookContent = selected;
      _showManageBooks = false;
      _showManageUsers = false;
    });
    if (selected) {
      await _loadBooks();
      await _loadReadBooks();
    }
  }

  void _handleEditBook(BookModel book) {
    final defaultBookIds = defaultBooks.map((b) => b.id).toSet();
    if (defaultBookIds.contains(book.id)) {
      CustomToast.showError(context, 'Cannot edit original book');
      return;
    }
    showDialog(
      context: context,
      builder: (context) => AddBookModal(
        book: book,
        isEdit: true,
        onAdd: (updatedBook) async {
          setState(() {
            books = books.map((b) => b.id == book.id ? updatedBook : b).toList();
          });
          await _saveBooksToPrefs();
          await _loadBooks();
          if (!mounted) return;
          CustomToast.showSuccess(context, 'Update book successfully');
        },
      ),
    );
  }

  void _handleDeleteBook(BookModel book) async {
    final defaultBookIds = defaultBooks.map((b) => b.id).toSet();
    if (defaultBookIds.contains(book.id)) {
      CustomToast.showError(context, 'Cannot delete original book');
      return;
    }

    // Kiểm tra nếu sách đã có content thì không cho xoá
    final hasContent = readBooks.any((rb) => rb.bookId == book.id && rb.txtFileAssets.isNotEmpty);
    if (hasContent) {
      CustomToast.showError(context, 'Cannot delete book that already has content');
      return;
    }

    try {
      await SharedPrefs.deleteBookById(book.id);
      await _loadBooks();
      if (!mounted) return;
      CustomToast.showSuccess(context, 'Book deleted successfully');
    } catch (e) {
      if (!mounted) return;
      CustomToast.showError(context, 'Error deleting book: $e');
    }
  }

  Future<void> _handleAddBook(BookModel book) async {
    try {
      await SharedPrefs.addBook(book);
      if (!mounted) return;
      CustomToast.showSuccess(context, 'Book added successfully');
    } catch (e) {
      if (!mounted) return;
      CustomToast.showError(context, 'Error adding book: $e');
    }
  }

  Future<void> _handleAttachContent(ReadBookModel readBook) async {
    try {
      await SharedPrefs.addReadBook(readBook);
      await _loadReadBooks();
      if (!mounted) return;
      CustomToast.showSuccess(context, 'Content attached successfully');
    } catch (e) {
      if (!mounted) return;
      CustomToast.showError(context, 'Error attaching content: $e');
    }
  }

  // Hàm xoá content của book
  Future<void> _handleDeleteBookContent(BookModel book) async {
    final readBook = readBooks.firstWhere(
      (rb) => rb.bookId == book.id,
      orElse: () => ReadBookModel(bookId: book.id, txtFileAssets: ''),
    );
    if (readBook.txtFileAssets.isEmpty) {
      CustomToast.showError(context, 'This book does not have content to delete');
      return;
    }
    try {
      await SharedPrefs.removeReadBook(book.id);
      await _loadReadBooks();
      if (!mounted) return;
      CustomToast.showSuccess(context, 'Book content deleted successfully');
    } catch (e) {
      if (!mounted) return;
      CustomToast.showError(context, 'Error deleting book content: $e');
    }
  }

  void _handleBookContentTap(BookModel book) {
    final readBook = readBooks.firstWhere(
      (rb) => rb.bookId == book.id,
      orElse: () => ReadBookModel(bookId: book.id, txtFileAssets: ''),
    );

    if (readBook.txtFileAssets.isNotEmpty) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Book Content'),
          content: const Text(
            'This book already has content attached.\nDo you want to replace or delete it?',
          ),
          contentTextStyle: const TextStyle(color: AppColors.textBlack),
          actions: [
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Center(
                  child: TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Cancel'),
                  ),
                ),
                Center(
                  child: TextButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                      showAttachBookContentModal(context, book, _handleAttachContent);
                    },
                   child: const Text(
                      'Replace',
                      style: TextStyle(color: Colors.green),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Center(
                  child: TextButton(
                    onPressed: () async {
                      Navigator.of(context).pop();
                      await _handleDeleteBookContent(book);
                    },
                    child: const Text(
                      'Delete Content',
                      style: TextStyle(color: Colors.red),
                    ),
                  ),
                ),
              ],
            )
          ],
        ),
      );
    } else {
      showAttachBookContentModal(context, book, _handleAttachContent);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: AppColors.backgroundGradient,
      ),
      child: Scaffold(
        key: _scaffoldKey,
        backgroundColor: Colors.transparent,
        appBar: CustomAppBar(
          email: widget.email,
          title: 'Admin Dashboard',
          isAdmin: true,
          onMenuPressed: () => _scaffoldKey.currentState?.openDrawer(),
          onProfileUpdated: _loadUsers,
        ),
        drawer: CustomDrawer(
          isAdmin: true,
          onManageBookSelected: _handleManageBookSelection,
          isManageBookSelected: _showManageBooks,
          onManageUserSelected: _handleManageUserSelection,
          isManageUserSelected: _showManageUsers,
          onManageBookContentSelected: _handleManageBookContentSelection,
          isManageBookContentSelected: _showManageBookContent,
        ),
        body: SingleChildScrollView(
          child: Column(
            children: [
              if (_showManageBooks) ...[
                PostHeader(
                  onPostPressed: () {
                    showDialog(
                      context: context,
                      builder: (context) => AddBookModal(
                        onAdd: (book) async {
                          await _handleAddBook(book);
                          await _loadBooks();
                        },
                      ),
                    );
                  },
                ),
                const Divider(
                  color: AppColors.textPrimary,
                  thickness: 1,
                  height: 32,
                ),
              ],
              if (_showManageUsers)
                UserTable(users: users),
              if (!_showManageBooks && !_showManageUsers && !_showManageBookContent)
                BookGrid(
                  title: 'All Books',
                  books: books,
                  onBookTap: (book) => showAdminBookDetail(
                    context,
                    book,
                    onEdit: null,
                    onDelete: null,
                  ),
                ),
              if (_showManageBooks)
                BookGrid(
                  title: 'All Books',
                  books: books,
                  onBookTap: (book) => showAdminBookDetail(
                    context,
                    book,
                    onEdit: _handleEditBook,
                    onDelete: _handleDeleteBook,
                  ),
                ),
              if (_showManageBookContent)
                BookGrid(
                  title: 'Book Content Management',
                  books: books,
                  onBookTap: _handleBookContentTap,
                ),
            ],
          ),
        ),
      ),
    );
  }
}