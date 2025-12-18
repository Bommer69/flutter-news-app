enum ReadingTheme { light, sepia, dark }
enum AppFontFamily { sansSerif, serif, monospace }

class ReadingPreferences {
  final ReadingTheme theme;
  final double fontSize;
  final AppFontFamily fontFamily;

  ReadingPreferences({
    this.theme = ReadingTheme.light,
    this.fontSize = 16.0,
    this.fontFamily = AppFontFamily.sansSerif,
  });

  ReadingPreferences copyWith({
    ReadingTheme? theme,
    double? fontSize,
    AppFontFamily? fontFamily,
  }) {
    return ReadingPreferences(
      theme: theme ?? this.theme,
      fontSize: fontSize ?? this.fontSize,
      fontFamily: fontFamily ?? this.fontFamily,
    );
  }
}