/// Валидация URL-адресов Twitch VOD / clip.
abstract final class TwitchUrlValidator {
  static final _twitchVodRegex = RegExp(
    r'https?://(www\.)?twitch\.tv/videos/\d+',
    caseSensitive: false,
  );

  static final _twitchClipRegex = RegExp(
    r'https?://(clips\.twitch\.tv/|www\.twitch\.tv/\w+/clip/)\S+',
    caseSensitive: false,
  );

  /// Возвращает `true`, если URL ведёт на Twitch VOD или clip.
  static bool isValid(String url) {
    return _twitchVodRegex.hasMatch(url) || _twitchClipRegex.hasMatch(url);
  }
}
