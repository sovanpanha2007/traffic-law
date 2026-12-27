class Certificate {
  static const title = 'Certificate of Completion';
  static const description =
      'This certificate shows the holder passed the final exam of Traffic Law KH. It is for practice only and is not a driving licence.';
  static const appName = 'Traffic Law KH';
  static const maxNameLength = 40;

  // English letters for now, and the signs of names like O'Neil and Anne-Marie
  static final nameCharacters = RegExp(r"[A-Za-z .'\-]");

  final String holderName;
  final DateTime issuedAt;

  const Certificate({required this.holderName, required this.issuedAt});

  factory Certificate.fromJson(Map<String, dynamic> json) {
    return Certificate(
      holderName: json['holderName'] as String,
      issuedAt: DateTime.parse(json['issuedAt'] as String),
    );
  }

  Map<String, dynamic> toJson() => {
    'holderName': holderName,
    'issuedAt': issuedAt.toIso8601String(),
  };

  // only nameCharacters, not too long, and at least one letter
  static bool isNameAllowed(String text) {
    final name = text.trim();
    return name.length <= maxNameLength &&
        name.contains(RegExp('[A-Za-z]')) &&
        name.replaceAll(nameCharacters, '').isEmpty;
  }
}
