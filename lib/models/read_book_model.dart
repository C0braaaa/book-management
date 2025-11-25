class ReadBookModel {
  final String bookId;
  final String txtFileAssets;

  const ReadBookModel({
    required this.bookId,
    required this.txtFileAssets,
  });

  // Chuyển đổi từ Map sang ReadBookModel
  factory ReadBookModel.fromJson(Map<String, dynamic> json) {
    return ReadBookModel(
      bookId: json['bookId'] as String,
      txtFileAssets: json['txtFileAssets'] as String,
    );
  }

  // Chuyển đổi từ ReadBookModel sang Map
  Map<String, dynamic> toJson() {
    return {
      'bookId': bookId,
      'txtFileAssets': txtFileAssets,
    };
  }

  // Tạo bản sao của ReadBookModel với các giá trị mới
  ReadBookModel copyWith({
    String? bookId,
    String? txtFileAssets,
  }) {
    return ReadBookModel(
      bookId: bookId ?? this.bookId,
      txtFileAssets: txtFileAssets ?? this.txtFileAssets,
    );
  }
}