class BookModel {
  final String id;
  final String title;
  final String coverImage;
  final String author;
  final int publishYear;
  final String publisher;
  final List<String> previewImages;
  final String? description;
  final String category;

  BookModel({
    required this.id,
    required this.title,
    required this.coverImage,
    required this.author,
    required this.publishYear,
    required this.publisher,
    required this.previewImages,
    required this.category,
    this.description,
  }) : assert(previewImages.length >= 3, 'Phải có ít nhất 3 ảnh xem trước');

  // Chuyển đổi BookModel thành Map
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'coverImage': coverImage,
      'author': author,
      'publishYear': publishYear,
      'publisher': publisher,
      'previewImages': previewImages,
      'description': description,
      'category': category,
    };
  }

  // Tạo BookModel từ Map
  factory BookModel.fromJson(Map<String, dynamic> json) {
    return BookModel(
      id: json['id'],
      title: json['title'],
      coverImage: json['coverImage'],
      author: json['author'],
      publishYear: json['publishYear'],
      publisher: json['publisher'],
      previewImages: List<String>.from(json['previewImages']),
      description: json['description'],
      category: json['category'],
    );
  }

  // Copy with method để tạo bản sao với một số thuộc tính được thay đổi
  BookModel copyWith({
    String? id,
    String? title,
    String? coverImage,
    String? author,
    int? publishYear,
    String? publisher,
    List<String>? previewImages,
    String? description,
    String? category,
  }) {
    return BookModel(
      id: id ?? this.id,
      title: title ?? this.title,
      coverImage: coverImage ?? this.coverImage,
      author: author ?? this.author,
      publishYear: publishYear ?? this.publishYear,
      publisher: publisher ?? this.publisher,
      previewImages: previewImages ?? this.previewImages,
      description: description ?? this.description,
      category: category ?? this.category,
    );
  }

  // So sánh hai đối tượng BookModel
  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is BookModel &&
        other.id == id &&
        other.title == title &&
        other.coverImage == coverImage &&
        other.author == author &&
        other.publishYear == publishYear &&
        other.publisher == publisher &&
        other.description == description &&
        other.category == category &&
        listEquals(other.previewImages, previewImages);
  }

  @override
  int get hashCode {
    return Object.hash(
      id,
      title,
      coverImage,
      author,
      publishYear,
      publisher,
      description,
      category,
      Object.hashAll(previewImages),
    );
  }
}

// Helper function để so sánh hai list
bool listEquals<T>(List<T>? a, List<T>? b) {
  if (a == null) return b == null;
  if (b == null || a.length != b.length) return false;
  for (int i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

final List<BookModel> defaultBooks = [
  BookModel(
    id: "1",
    title: "Harry Potter and the Philosopher's Stone",
    coverImage: "assets/images/cover1.jpg",
    author: "J.K. Rowling",
    publishYear: 1997,
    publisher: "Bloomsbury",
    category: "Fantasy",
    previewImages: [
      "assets/images/cover1.jpg",
      "assets/images/cover1.jpg",
      "assets/images/cover1.jpg"
    ],
    description: "Harry Potter is a series of seven fantasy novels written by British author J. K. Rowling. The novels chronicle the lives of a young wizard, Harry Potter, and his friends Hermione Granger and Ron Weasley, all of whom are students at Hogwarts School of Witchcraft and Wizardry. The main story arc concerns Harry's struggle against Lord Voldemort, a dark wizard who intends to become immortal, overthrow the wizard governing body known as the Ministry of Magic, and subjugate all wizards and Muggles (non-magical people).",
  ),
  BookModel(
    id: "2",
    title: "The Hobbit",
    coverImage: "assets/images/cover2.jpg",
    author: "J.R.R. Tolkien",
    publishYear: 1937,
    publisher: "Allen & Unwin",
    category: "Fantasy",
    previewImages: [
      "assets/images/cover2.jpg",
      "assets/images/cover2.jpg",
      "assets/images/cover2.jpg"
    ],
    description: "The Hobbit is a fantasy novel written by English author J. R. R. Tolkien. It was published in 1937 to wide critical acclaim, being nominated for the Carnegie Medal and awarded a prize from the New York Herald Tribune for best juvenile fiction. The book remains popular and is recognized as a classic in children's literature.",
  ),
  BookModel(
    id: "3",
    title: "Kính Vạn Hoa",
    coverImage: "assets/images/cover3.jpg",
    author: "Nguyễn Nhật Ánh",
    publishYear: 2020,
    publisher: "Nhà Xuất Bản Trẻ",
    category: "Children",
    previewImages: [
      "assets/images/cover3.jpg",
      "assets/images/cover3.jpg",
      "assets/images/cover3.jpg"
    ],
  ),
];
