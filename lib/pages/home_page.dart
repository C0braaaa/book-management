import 'package:flutter/material.dart';
import '../utils/shared_prefs.dart';
import '../components/custom_app_bar.dart';
import '../components/app_theme.dart';
import '../components/custom_drawer.dart';
import '../models/book_model.dart';
import '../models/read_book_model.dart';
import '../components/book_detail_modal.dart';
import 'read_book_page.dart';
import 'activity_page.dart';
import '../components/find_header.dart';
import 'dart:io';

class HomePage extends StatefulWidget {
  final String email;

  const HomePage({super.key, required this.email});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String username = '';
  List<BookModel> books = [];
  List<ReadBookModel> readBooks = [];
  int _selectedIndex = 0; // 0: Home, 1: Activity
  final List<String> _categories = [
    'Fantasy',
    'Children',
    'Fiction',
    'Science',
    'Biography',
  ];

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final GlobalKey<ActivityPageState> _activityKey = GlobalKey<ActivityPageState>();

  final TextEditingController _searchController = TextEditingController();
  String _searchText = '';

  @override
  void initState() {
    super.initState();
    _loadUsername();
    _loadBooks();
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
    final loadedBooks = await SharedPrefs.getBooks();
    if (mounted) {
      setState(() {
        books = loadedBooks;
      });
    }
  }

  Future<void> _loadReadBooks() async {
    final loaded = await SharedPrefs.getReadBooks();
    if (mounted) {
      setState(() {
        readBooks = loaded;
      });
    }
  }

  List<BookModel> _booksByCategory(String category) {
    if (_searchText.isNotEmpty) {
      return books
          .where((b) =>
              b.category == category &&
              b.title.toLowerCase().contains(_searchText.toLowerCase()))
          .toList();
    }
    return books.where((b) => b.category == category).toList();
  }

  void _handleBookTap(BookModel book) {
    final readBook = readBooks.firstWhere(
      (rb) => rb.bookId == book.id,
      orElse: () => ReadBookModel(bookId: book.id, txtFileAssets: ''),
    );

    showBookDetail(
      context,
      book,
      readBook: readBook,
      onReadPressed: () async {
        await SharedPrefs.addReadingActivity(widget.email);
        if (_selectedIndex == 1) {
          _activityKey.currentState?.loadActivity();
        }
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ReadBookPage(
              book: book,
              readBook: readBook,
            ),
          ),
        );
      },
    );
  }

  Future<void> _handleDrawerSelect(int index) async {
    setState(() {
      _selectedIndex = index;
    });
    if (index == 1) {
      _activityKey.currentState?.loadActivity();
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: AppColors.backgroundGradient,
      ),
      child: Scaffold(
        key: _scaffoldKey,
        resizeToAvoidBottomInset: false,
        backgroundColor: Colors.transparent,
        appBar: CustomAppBar(
          email: widget.email,
          title: 'CBook',
          onMenuPressed: () => _scaffoldKey.currentState?.openDrawer(),
        ),
        drawer: CustomDrawer(
          onManageBookSelected: (_) => _handleDrawerSelect(0),
          isManageBookSelected: _selectedIndex == 0,
          onActivitySelected: (_) => _handleDrawerSelect(1),
          isActivitySelected: _selectedIndex == 1,
        ),
        body: SafeArea(
          child: IndexedStack(
            index: _selectedIndex,
            children: [
              // Home tab
              MediaQuery.removeViewInsets(
                context: context,
                removeBottom: true,
                child: Column(
                  children: [
                    FindHeader(
                      controller: _searchController,
                      onChanged: (value) {
                        setState(() {
                          _searchText = value;
                        });
                      },
                    ),
                    const Divider(
                      color: Colors.white,
                      thickness: 1,
                      height: 0,
                    ),
                    Expanded(
                      child: _searchText.isNotEmpty &&
                              _categories.every((cat) => _booksByCategory(cat).isEmpty)
                          ? Center(
                              child: Text(
                                'No books found.',
                                style: TextStyle(color: Colors.white70, fontSize: 18),
                              ),
                            )
                          : ListView.builder(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              itemCount: _categories.length,
                              itemBuilder: (context, index) {
                                final category = _categories[index];
                                final categoryBooks = _booksByCategory(category);
                                if (categoryBooks.isEmpty) return const SizedBox.shrink();

                                return Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                      child: Text(
                                        category,
                                        style: const TextStyle(
                                          color: AppColors.textPrimary,
                                          fontSize: 22,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    SizedBox(
                                      height: 220,
                                      child: ListView.separated(
                                        scrollDirection: Axis.horizontal,
                                        padding: const EdgeInsets.symmetric(horizontal: 16),
                                        itemCount: categoryBooks.length,
                                        separatorBuilder: (_, __) => const SizedBox(width: 16),
                                        itemBuilder: (context, bookIndex) {
                                          final book = categoryBooks[bookIndex];
                                          return GestureDetector(
                                            onTap: () => _handleBookTap(book),
                                            child: Container(
                                              width: 140,
                                              decoration: BoxDecoration(
                                                borderRadius: BorderRadius.circular(12),
                                                boxShadow: [
                                                  BoxShadow(
                                                    color: Colors.black.withAlpha(51),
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
                                    const SizedBox(height: 16),
                                  ],
                                );
                              },
                            ),
                    ),
                  ],
                ),
              ),
              // Activity tab
              ActivityPage(key: _activityKey, email: widget.email),
            ],
          ),
        ),
      ),
    );
  }
}

Widget buildBookImage(String path, {BoxFit fit = BoxFit.cover}) {
  if (path.isEmpty) {
    return const Icon(Icons.image, size: 48, color: AppColors.textPrimary);
  }
  if (path.startsWith('/')) {
    return Image.file(File(path), fit: fit);
  } else if (path.startsWith('http')) {
    return Image.network(path, fit: fit);
  } else {
    return Image.asset(path, fit: fit);
  }
}
