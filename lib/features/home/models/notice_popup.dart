class NoticePopup {
  final String title;
  final String description;
  final String? image;
  final String? link;

  const NoticePopup({
    required this.title,
    required this.description,
    this.image,
    this.link,
  });

  bool get hasImage => image != null && image!.trim().isNotEmpty;
  bool get hasLink => link != null && link!.trim().isNotEmpty;

  factory NoticePopup.fromJson(Map<String, dynamic> json) {
    return NoticePopup(
      title: (json['title'] ?? json['notice_title'] ?? '').toString().trim(),
      description: (json['description'] ?? json['notice_description'] ?? '')
          .toString()
          .trim(),
      image: _normalizeUrl(_toNullableString(
        json['image'] ?? json['image_url'] ?? json['notice_image'],
      )),
      link: _normalizeUrl(_toNullableString(
        json['link'] ?? json['url'] ?? json['notice_link'],
      )),
    );
  }

  static String? _toNullableString(dynamic value) {
    if (value == null) return null;
    final text = value.toString().trim();
    return text.isEmpty ? null : text;
  }

  static String? _normalizeUrl(String? value) {
    if (value == null || value.isEmpty) return null;
    if (value.startsWith('http://') || value.startsWith('https://')) return value;
    if (value.startsWith('/')) return 'https://jobsahi.com$value';
    return 'https://jobsahi.com/$value';
  }
}
