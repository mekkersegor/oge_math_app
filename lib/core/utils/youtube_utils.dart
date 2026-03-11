/// Извлекает YouTube video ID из ссылки или текста.
/// Поддерживает: youtube.com/watch?v=ID, youtu.be/ID, youtube.com/embed/ID
String? extractYoutubeVideoId(String? url) {
  if (url == null || url.isEmpty) return null;
  final trimmed = url.trim();
  final watchMatch = RegExp(r'[?&]v=([a-zA-Z0-9_-]{11})').firstMatch(trimmed);
  if (watchMatch != null) return watchMatch.group(1);
  final shortMatch = RegExp(r'youtu\.be/([a-zA-Z0-9_-]{11})').firstMatch(trimmed);
  if (shortMatch != null) return shortMatch.group(1);
  final embedMatch = RegExp(r'youtube\.com/embed/([a-zA-Z0-9_-]{11})').firstMatch(trimmed);
  if (embedMatch != null) return embedMatch.group(1);
  return null;
}
