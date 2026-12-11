class Certificate {
  static const title = 'Certificate of Completion';
  static const description =
      'This certificate shows the holder passed the final exam of Traffic Law KH. It is for practice only and is not a driving licence.';
  static const appName = 'Traffic Law KH';

  final String holderName;
  final DateTime issuedAt;

  const Certificate({required this.holderName, required this.issuedAt});
}
