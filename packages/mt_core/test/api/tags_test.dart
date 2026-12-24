import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:mt_core/mt_core.dart';
import 'package:test/test.dart';

class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter(this.handler);

  final ResponseBody Function(RequestOptions options) handler;
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return handler(options);
  }

  @override
  void close({bool force = false}) {}
}

(KillTubeApiClient, _FakeAdapter) _makeClient(
  ResponseBody Function(RequestOptions) handler,
) {
  final adapter = _FakeAdapter(handler);
  final dio = Dio()..httpClientAdapter = adapter;
  final client = KillTubeApiClient(
    config: ServerConfig(baseUrl: 'https://metube.example.com'),
    dio: dio,
  );
  return (client, adapter);
}

ResponseBody _json(String body, {int status = 200}) => ResponseBody.fromString(
  body,
  status,
  headers: {
    Headers.contentTypeHeader: ['application/json'],
  },
);

void main() {
  group('HistoryItem tags', () {
    test('absent key means a server without tags', () {
      final item = HistoryItem.fromJson({'url': 'https://x.example/1'});
      expect(item.tags, isNull);
    });

    test('a list is trimmed and de-duplicated, case-insensitively', () {
      final item = HistoryItem.fromJson({
        'url': 'https://x.example/1',
        'tags': [' music ', 'Music', '', 'to watch', null],
      });
      expect(item.tags, ['music', 'to watch']);
    });

    test('an empty list is a server with tags and an untagged item', () {
      final item = HistoryItem.fromJson({'url': 'u', 'tags': <String>[]});
      expect(item.tags, isEmpty);
    });
  });

  group('setTags', () {
    test('posts ids, tags and mode and returns the stored tags', () async {
      final (client, adapter) = _makeClient(
        (_) => _json(
          '{"status":"ok","results":[{"id":"u1","status":"ok","tags":["a","b"]},'
          '{"id":"u2","status":"error","msg":"download has no file"}]}',
        ),
      );
      final out = await client.setTags(['u1', 'u2'], ['b'], mode: 'add');
      expect(out, {
        'u1': ['a', 'b'],
      });
      final req = adapter.requests.single;
      expect(req.path, 'https://metube.example.com/tags');
      expect(json.decode(req.data as String), {
        'ids': ['u1', 'u2'],
        'tags': ['b'],
        'mode': 'add',
      });
    });

    test('every item failing is an error', () async {
      final (client, _) = _makeClient(
        (_) => _json(
          '{"status":"partial","results":[{"id":"u1","status":"error","msg":"unknown download"}]}',
        ),
      );
      expect(
        () => client.setTags(['u1'], ['a']),
        throwsA(isA<ServerErrorException>()),
      );
    });

    test('an upstream Kill-Tube answers 404', () async {
      final (client, _) = _makeClient((_) => _json('', status: 404));
      expect(
        () => client.setTags(['u1'], ['a']),
        throwsA(isA<NoApiException>()),
      );
    });

    test('no ids sends nothing', () async {
      final (client, adapter) = _makeClient((_) => _json('{}'));
      expect(await client.setTags([], ['a']), isEmpty);
      expect(adapter.requests, isEmpty);
    });
  });
}
