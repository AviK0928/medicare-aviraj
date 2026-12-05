class Paged<T> {
  Paged({
    required this.content,
    required this.page,
    required this.totalPages,
    required this.totalElements,
  });

  factory Paged.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic> json) item,
  ) {
    return Paged(
      content: [
        for (final e in json['content'] as List)
          item(e as Map<String, dynamic>),
      ],
      page: json['page'] as int,
      totalPages: json['totalPages'] as int,
      totalElements: json['totalElements'] as int,
    );
  }

  final List<T> content;
  final int page;
  final int totalPages;
  final int totalElements;

  bool get hasMore => page + 1 < totalPages;
}
