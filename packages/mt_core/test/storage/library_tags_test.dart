import 'package:mt_core/mt_core.dart';
import 'package:test/test.dart';

/// A scripted Kill-Tube server: keeps tags per URL and records each call.
class _FakeServer {
  _FakeServer(this.tags);

  final Map<String, List<String>> tags;
  final List<(List<String>, List<String>, String)> calls = [];
  bool upstream = false;

  Future<Map<String, List<String>>> write(
    List<String> urls,
    List<String> given, {
    String mode = 'set',
  }) async {
    if (upstream) throw const NoApiException();
    calls.add((urls, given, mode));
    final out = <String, List<String>>{};
    for (final url in urls) {
      final current = [...?tags[url]];
      final next = switch (mode) {
        'add' => [
          ...current,
          for (final t in given)
            if (!current.contains(t)) t,
        ],
        'remove' => [
          for (final t in current)
            if (!given.contains(t)) t,
        ],
        _ => [...given],
      };
      tags[url] = next;
      out[url] = next;
    }
    return out;
  }

  HistoryResponse history() => HistoryResponse(
    done: [
      for (final MapEntry(:key, :value) in tags.entries)
        HistoryItem(id: key, canonicalUrl: key, tags: value),
    ],
  );
}

void main() {
  late MemoryKeyValueStore store;
  late TagsIndex local;
  const fav = MTConstants.favoritesSystemTag;

  setUp(() {
    store = MemoryKeyValueStore();
    local = TagsIndex(store: store, mutex: PrefsMutex());
  });

  LibraryTags tagsFor(
    _FakeServer server, {
    Map<String, List<String>>? overlay,
  }) => LibraryTags(
    local: local,
    history: server.history(),
    writer: server.write,
    overlay: overlay,
  );

  test('server tags win for server items; favourites stay local', () async {
    final server = _FakeServer({
      'u1': ['music'],
      'u2': [],
    });
    await local.toggleTag('u1', fav);
    await local.toggleTag('phone-only', 'trip');
    final tags = tagsFor(server);
    expect(await tags.readAll(), {
      'u1': ['music', fav],
      'phone-only': ['trip'],
    });
    expect(await tags.allTagsWithCounts(), {'music': 1, 'trip': 1});
    expect(tags.serverHasTags, isTrue);
  });

  test('setTag writes server items in one call, phone items locally', () async {
    final server = _FakeServer({'u1': [], 'u2': []});
    final tags = tagsFor(server);
    await tags.setTag(['u1', 'u2', 'phone-only'], 'fav band', adding: true);
    expect(server.calls.single.$1, ['u1', 'u2']);
    expect(server.calls.single.$3, 'add');
    expect(await local.tagsOf('phone-only'), ['fav band']);
    expect(await local.tagsOf('u1'), isEmpty);
    // Visible at once, before the next /history.
    expect(await tags.tagsOf('u1'), ['fav band']);
  });

  test('the overlay survives a rebuild until /history reports it', () async {
    final server = _FakeServer({'u1': []});
    final overlay = <String, List<String>>{};
    final stale = server.history();
    await tagsFor(server, overlay: overlay).setTag(['u1'], 'a', adding: true);
    final rebuilt = LibraryTags(
      local: local,
      history: HistoryResponse(
        done: [HistoryItem(id: 'u2', canonicalUrl: 'u2', tags: const [])],
      ),
      writer: server.write,
      overlay: overlay,
    );
    expect(await rebuilt.tagsOf('u1'), ['a']);
    final fresh = LibraryTags(
      local: local,
      history: stale,
      writer: server.write,
      overlay: overlay,
    );
    // The server's /history is the truth again once it has the item.
    expect(await fresh.tagsOf('u1'), isEmpty);
    expect(overlay, isEmpty);
  });

  test('rename and delete reach both the server and the phone', () async {
    final server = _FakeServer({
      'u1': ['old'],
      'u2': ['keep'],
    });
    await local.toggleTag('phone-only', 'old');
    final tags = tagsFor(server);
    await tags.renameTag('old', 'new');
    expect(server.tags['u1'], ['new']);
    expect(await local.tagsOf('phone-only'), ['new']);
    await tags.deleteTag('new');
    expect(server.tags['u1'], isEmpty);
    expect(await local.tagsOf('phone-only'), isEmpty);
    expect(server.tags['u2'], ['keep']);
  });

  test('migration moves phone tags of server items, merged, once', () async {
    final server = _FakeServer({
      'u1': ['web'],
      'u2': [],
    });
    await local.toggleTag('u1', 'phone');
    await local.toggleTag('u1', fav);
    await local.toggleTag('phone-only', 'trip');
    final tags = tagsFor(server);
    expect(await tags.migrateLocalTags(), 1);
    expect(server.tags['u1'], ['web', 'phone']);
    expect(await local.tagsOf('u1'), [fav]);
    expect(await local.tagsOf('phone-only'), ['trip']);
    expect(await tagsFor(server).migrateLocalTags(), 0);
  });

  test('an upstream Kill-Tube keeps everything on the phone', () async {
    final tags = LibraryTags(
      local: local,
      history: HistoryResponse(
        done: [HistoryItem(id: 'u1', canonicalUrl: 'u1')],
      ),
      writer: _FakeServer({}).write,
    );
    expect(tags.serverHasTags, isFalse);
    await tags.setTag(['u1'], 'x', adding: true);
    expect(await local.tagsOf('u1'), ['x']);
    expect(await tags.migrateLocalTags(), 0);
  });

  test('a server that stops offering tags falls back to the phone', () async {
    final server = _FakeServer({'u1': []});
    final tags = tagsFor(server);
    server.upstream = true;
    await tags.setTag(['u1'], 'x', adding: true);
    expect(await local.tagsOf('u1'), ['x']);
  });
}
