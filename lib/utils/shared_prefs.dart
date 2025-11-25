import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import '../models/book_model.dart';
import '../models/read_book_model.dart';

class SharedPrefs {
  static const String firstTimeKey = 'isFirstTime';
  static const String isLoggedInKey = 'isLoggedIn';
  static const String lastPageStateKey = 'lastPageState';
  static const String _usersKey = 'users';
  static const String _booksKey = 'books';
  static const String _readBooksKey = 'readBooks';

  static Future<bool> isFirstTime() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(firstTimeKey) ?? true;
  }

  static Future<void> setFirstTime(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(firstTimeKey, value);
  }

  static Future<String?> getLoggedInEmail() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(isLoggedInKey);
  }

  static Future<void> setLoggedIn(String? email) async {
    final prefs = await SharedPreferences.getInstance();
    if (email != null) {
      await prefs.setString(isLoggedInKey, email);
    } else {
      await prefs.remove(isLoggedInKey);
    }
  }

  static Future<void> clearLoginState() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(isLoggedInKey, false);
  }

  // Lưu danh sách users vào SharedPreferences
  static Future<void> saveUsers(List<UserModel> users) async {
    final prefs = await SharedPreferences.getInstance();
    final String usersJson = jsonEncode(users.map((user) => user.toJson()).toList());
    await prefs.setString(_usersKey, usersJson);
  }

  // Lấy danh sách users từ SharedPreferences
  static Future<List<UserModel>> getUsers() async {
    final prefs = await SharedPreferences.getInstance();
    final String? usersJson = prefs.getString(_usersKey);
    if (usersJson == null) {
      await saveUsers(defaultUsers);
      return defaultUsers;
    }
    final List<dynamic> jsonList = jsonDecode(usersJson);
    return jsonList.map((json) => UserModel.fromJson(json)).toList();
  }

  // Lấy chuỗi JSON danh sách users từ SharedPreferences (dùng cho bảng user)
  static Future<String?> getUsersString() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_usersKey);
  }

  // Thêm user mới
  static Future<void> addUser(UserModel newUser) async {
    final users = await getUsers();
    users.add(newUser);
    await saveUsers(users);
  }

  // Kiểm tra email đã tồn tại
  static Future<bool> isEmailExists(String email) async {
    final users = await getUsers();
    return users.any((user) => user.email == email);
  }

  // Tìm user theo email
  static Future<UserModel?> findUserByEmail(String email) async {
    final users = await getUsers();
    try {
      return users.firstWhere((user) => user.email == email);
    } catch (e) {
      return null;
    }
  }

  // --- BOOKS LOGIC ---
  static Future<void> saveBooks(List<BookModel> books) async {
    final prefs = await SharedPreferences.getInstance();
    final String booksJson = jsonEncode(books.map((book) => book.toJson()).toList());
    await prefs.setString(_booksKey, booksJson);
  }

  static Future<String?> getBooksString() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_booksKey);
  }

  static Future<List<BookModel>> getBooks() async {
    final prefs = await SharedPreferences.getInstance();
    final String? booksJson = prefs.getString(_booksKey);
    if (booksJson == null) {
      await saveBooks(defaultBooks);
      return defaultBooks;
    }
    final List<dynamic> jsonList = jsonDecode(booksJson);
    return jsonList.map((json) => BookModel.fromJson(json)).toList();
  }

  // Thêm sách mới
  static Future<void> addBook(BookModel newBook) async {
    final books = await getBooks();
    books.add(newBook);
    await saveBooks(books);
  }

  // Xóa sách theo id
  static Future<void> deleteBookById(String id) async {
    final books = await getBooks();
    books.removeWhere((book) => book.id == id);
    await saveBooks(books);
  }

  // Tìm sách theo id
  static Future<BookModel?> findBookById(String id) async {
    final books = await getBooks();
    try {
      return books.firstWhere((book) => book.id == id);
    } catch (e) {
      return null;
    }
  }

  // Cập nhật sách theo id
  static Future<void> updateBook(BookModel updatedBook) async {
    final books = await getBooks();
    final index = books.indexWhere((book) => book.id == updatedBook.id);
    if (index != -1) {
      books[index] = updatedBook;
      await saveBooks(books);
    }
  }

  // --- READ BOOKS LOGIC ---
  static Future<void> saveReadBooks(List<ReadBookModel> readBooks) async {
    final prefs = await SharedPreferences.getInstance();
    final String readBooksJson = jsonEncode(readBooks.map((book) => book.toJson()).toList());
    await prefs.setString(_readBooksKey, readBooksJson);
  }

  static Future<List<ReadBookModel>> getReadBooks() async {
    final prefs = await SharedPreferences.getInstance();
    final String? readBooksJson = prefs.getString(_readBooksKey);
    if (readBooksJson == null) {
      return [];
    }
    final List<dynamic> jsonList = jsonDecode(readBooksJson);
    return jsonList.map((json) => ReadBookModel.fromJson(json)).toList();
  }

  static Future<ReadBookModel?> findReadBookById(String bookId) async {
    final readBooks = await getReadBooks();
    try {
      return readBooks.firstWhere((book) => book.bookId == bookId);
    } catch (e) {
      return null;
    }
  }

  static Future<void> addReadBook(ReadBookModel readBook) async {
    final readBooks = await getReadBooks();
    // Kiểm tra xem sách đã tồn tại chưa
    final existingIndex = readBooks.indexWhere((book) => book.bookId == readBook.bookId);
    if (existingIndex != -1) {
      // Nếu đã tồn tại, cập nhật
      readBooks[existingIndex] = readBook;
    } else {
      // Nếu chưa tồn tại, thêm mới
      readBooks.add(readBook);
    }
    await saveReadBooks(readBooks);
  }

  static Future<void> removeReadBook(String bookId) async {
    final readBooks = await getReadBooks();
    readBooks.removeWhere((book) => book.bookId == bookId);
    await saveReadBooks(readBooks);
  }

  static Future<void> addReadingActivity(String email) async {
    final prefs = await SharedPreferences.getInstance();
    final key = 'reading_activity_$email';
    final now = DateTime.now();
    final today = '${now.year}-${now.month}-${now.day}';
    Map<String, int> activity = {};
    final raw = prefs.getString(key);
    if (raw != null) {
      activity = Map<String, int>.from(jsonDecode(raw));
    }
    activity[today] = (activity[today] ?? 0) + 1;
    await prefs.setString(key, jsonEncode(activity));
  }

  static Future<Map<String, int>> getReadingActivity(String email) async {
    final prefs = await SharedPreferences.getInstance();
    final key = 'reading_activity_$email';
    final raw = prefs.getString(key);
    if (raw != null) {
      return Map<String, int>.from(jsonDecode(raw));
    }
    return {};
  }
}