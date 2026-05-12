/// Парсит строку stdout от yt-dlp и извлекает прогресс скачивания.
///
/// yt-dlp выводит строки вида: `[download]  42.3% of ~ 1.50GiB at 12.5MiB/s`
/// Возвращает значение 0.0..1.0 или `null`, если строка не содержит прогресс.
abstract final class ProgressParser {
  static final _progressRegex = RegExp(r'(\d+\.?\d*)%');

  static double? parse(String line) {
    final match = _progressRegex.firstMatch(line);
    if (match == null) return null;

    final raw = double.tryParse(match.group(1)!);
    if (raw == null) return null;

    return (raw / 100.0).clamp(0.0, 1.0);
  }
}
