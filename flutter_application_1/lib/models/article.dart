class Article {
  final String url;
  final String title;
  final String? description;
  final String? content;
  final String? imageUrl;
  final String sourceName;
  final DateTime publishedAt;
  bool isFavorite;

  Article({
    required this.url,
    required this.title,
    this.description,
    this.content,
    this.imageUrl,
    required this.sourceName,
    required this.publishedAt,
    this.isFavorite = false,
  });

  factory Article.fromJson(Map<String, dynamic> json) {
    return Article(
      url: json['url'] ?? '',
      title: json['title'] ?? 'Không có tiêu đề',
      description: json['description'],
      content: json['content'],
      imageUrl: json['urlToImage'],
      sourceName: json['source']?['name'] ?? 'Không rõ nguồn',
      publishedAt: DateTime.tryParse(json['publishedAt'] ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'url': url,
      'title': title,
      'description': description,
      'content': content,
      'imageUrl': imageUrl,
      'sourceName': sourceName,
      'publishedAt': publishedAt.toIso8601String(),
    };
  }

  factory Article.fromMap(Map<String, dynamic> map) {
    return Article(
      url: map['url'],
      title: map['title'],
      description: map['description'],
      content: map['content'],
      imageUrl: map['imageUrl'],
      sourceName: map['sourceName'],
      publishedAt: DateTime.parse(map['publishedAt']),
      isFavorite: true,
    );
  }
}