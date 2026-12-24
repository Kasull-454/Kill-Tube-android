import '../api/api_exceptions.dart';
import '../constants/mt_constants.dart';
import '../models/history_response.dart';
import 'tags_index.dart';

/// Writes tags on the server: `ids`, `tags`, `mode` (`set`/`add`/`remove`)
/// in, each item's stored tags out. `KillTubeApiClient.setTags` in the app.
typedef ServerTagWriter = Future<Map<String, List<String>>> Function(
  List<String> canonicalUrls,
  List<String> tags, {
  String mode,
});

/// **The library's tags, read from the server** (Kill-Tube).
///
/// A Kill-Tube server keeps every item's tags in a sidecar beside the file
/// and reports them in `/history`, so the web page, this app and anything
/// else that reads the sidecar see the same tags. This class puts that
/// behind the same questions the screens used to ask the phone's
/// [TagsIndex]:
///
/// - an item the server reports tags for (even an empty list) takes **the
///   server's** tags, and changing them writes to the server;
/// - an item the server knows nothing about (a clip only on the phone, or
///   an upstream Kill-Tube without tags) keeps its tags **on the phone**, as
///   before;
/// - favourites always stay on the phone: they are a personal mark, not a
///   tag, and the server's web page has no heart to show them with.
///
/// [overlay] carries what the server answered to a write until the next
/// `/history` reports it, so a tag appears the moment it is saved rather
/// than on the next poll. It is shared across instances by the caller.
class LibraryTags {
  LibraryTags({
    required this.local,
    required this.history,
    this.writer,
    Map<String, List<String>>? overlay,
  }) : _overlay = overlay ?? <String, List<String>>{} {
    final server = <String, List<String>>{};
    for (final item in history?.done ?? const []) {
      final tags = item.tags;
      if (tags != null && item.canonicalUrl.isNotEmpty) {
        server[item.canonicalUrl] = tags;
      }
    }
    // A pending write the server now reports is no longer pending; one it
    // reports differently was changed elsewhere since, and the server wins.
    _overlay.removeWhere((url, _) => server.containsKey(url));
    _server = {...server, ..._overlay};
  }

  /// The phone's own tags: favourites, and items the server has no tags for.
  final TagsIndex local;
  final Map<String, List<String>> _overlay;
  final HistoryResponse? history;
  final ServerTagWriter? writer;
  late final Map<String, List<String>> _server;

  static const _fav = MTConstants.favoritesSystemTag;

  /// Whether the server keeps tags at all (a Kill-Tube server).
  bool get serverHasTags => _server.isNotEmpty;

  bool isOnServer(String canonicalUrl) =>
      writer != null && _server.containsKey(canonicalUrl);

  /// canonicalUrl to tags, favourites included as the system tag, the same
  /// shape [TagsIndex.readAll] returns.
  Future<Map<String, List<String>>> readAll() async {
    final stored = await local.readAll();
    final out = <String, List<String>>{};
    for (final MapEntry(:key, :value) in stored.entries) {
      if (_server.containsKey(key)) {
        out[key] = [..._server[key]!, if (value.contains(_fav)) _fav];
      } else {
        out[key] = value;
      }
    }
    for (final MapEntry(:key, :value) in _server.entries) {
      if (!out.containsKey(key) && value.isNotEmpty) out[key] = value;
    }
    out.removeWhere((_, tags) => tags.isEmpty);
    return out;
  }

  Future<List<String>> tagsOf(String canonicalUrl) async =>
      (await readAll())[canonicalUrl] ?? const [];

  /// Every user tag with how many items carry it (favourites left out).
  Future<Map<String, int>> allTagsWithCounts() async {
    final counts = <String, int>{};
    for (final tags in (await readAll()).values) {
      for (final tag in tags) {
        if (tag == _fav) continue;
        counts[tag] = (counts[tag] ?? 0) + 1;
      }
    }
    return counts;
  }

  /// Adds [tag] to, or removes it from, every item in [canonicalUrls]:
  /// one request for all the server's items, the phone for the rest.
  Future<void> setTag(
    List<String> canonicalUrls,
    String tag, {
    required bool adding,
  }) async {
    final onServer = [
      for (final url in canonicalUrls)
        if (isOnServer(url)) url,
    ];
    final onPhone = [
      for (final url in canonicalUrls)
        if (!isOnServer(url)) url,
    ];
    if (onServer.isNotEmpty) {
      try {
        await _write(onServer, [tag], adding ? 'add' : 'remove');
      } on NoApiException {
        // The server stopped offering tags (switched back to upstream):
        // keep the change rather than lose it.
        onPhone.addAll(onServer);
      }
    }
    for (final url in onPhone) {
      final has = (await local.tagsOf(url)).contains(tag);
      if (has != adding) await local.toggleTag(url, tag);
    }
  }

  Future<void> renameTag(String oldName, String newName) async {
    final urls = await _serverUrlsWith(oldName);
    if (urls.isNotEmpty) {
      await _write(urls, [oldName], 'remove');
      await _write(urls, [newName], 'add');
    }
    await local.renameTag(oldName, newName);
  }

  Future<void> deleteTag(String tag) async {
    final urls = await _serverUrlsWith(tag);
    if (urls.isNotEmpty) await _write(urls, [tag], 'remove');
    await local.deleteTag(tag);
  }

  /// **Moves the phone's tags to the server**, once per item: tags given
  /// on the phone before the server had them, for items the server now
  /// keeps tags for. Merged in (`add`), so nothing tagged on the web is
  /// lost, then dropped from the phone. Returns how many items moved.
  Future<int> migrateLocalTags() async {
    if (writer == null || !serverHasTags) return 0;
    final stored = await local.readAll();
    final byTag = <String, List<String>>{};
    final moved = <String>{};
    for (final MapEntry(:key, :value) in stored.entries) {
      if (!isOnServer(key)) continue;
      for (final tag in value) {
        if (tag == _fav) continue;
        (byTag[tag] ??= []).add(key);
        moved.add(key);
      }
    }
    if (moved.isEmpty) return 0;
    for (final MapEntry(:key, :value) in byTag.entries) {
      await _write(value, [key], 'add');
    }
    await local.dropUserTags(moved);
    return moved.length;
  }

  Future<List<String>> _serverUrlsWith(String tag) async => [
    for (final MapEntry(:key, :value) in _server.entries)
      if (value.contains(tag) && isOnServer(key)) key,
  ];

  Future<void> _write(List<String> urls, List<String> tags, String mode) async {
    final stored = await writer!(urls, tags, mode: mode);
    _overlay.addAll(stored);
    _server.addAll(stored);
  }
}
