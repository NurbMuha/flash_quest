import '../utils/category_style.dart';

/// A deck that is AVAILABLE on the server (shown on the Discover screen).
/// It only knows its category id and how many cards the server has.
class DeckInfo {
  const DeckInfo({required this.id, required this.cardCount});

  final String id;
  final int cardCount;

  String get title => CategoryStyle.of(id).title;

  /// The API's /metadata endpoint returns: { "byCategory": { "science": 1996 } }
  /// so each deck is built from one key ("science") and one value (1996).
  factory DeckInfo.fromMetadata(String id, Object? count) {
    return DeckInfo(
      id: id,
      // `as num` works for both 1996 and 1996.0, so this never crashes.
      cardCount: (count as num).toInt(),
    );
  }
}
