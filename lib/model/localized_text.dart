enum AppLanguage { km, en }

class LocalizedText {
  final String? km;
  final String? en;

  const LocalizedText({this.km, this.en}) : assert(km != null || en != null);

  // Falls back to the other language so a missing translation is never blank.
  String of(AppLanguage language) => switch (language) {
    AppLanguage.km => km ?? en!,
    AppLanguage.en => en ?? km!,
  };
}
