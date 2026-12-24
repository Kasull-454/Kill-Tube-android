import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:mt_core/mt_core.dart';
import 'package:test/test.dart';

class _Adapter implements HttpClientAdapter {
  _Adapter(this.body, {this.status = 200});

  final String body;
  final int status;
  RequestOptions? last;
  int bytesSeen = 0;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    last = options;
    await for (final chunk
        in requestStream ?? const Stream<Uint8List>.empty()) {
      bytesSeen += chunk.length;
    }
    return ResponseBody.fromString(
      body,
      status,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  late Directory dir;
  setUp(() => dir = Directory.systemTemp.createTempSync('kt-upload'));
  tearDown(() => dir.deleteSync(recursive: true));

  KillTubeApiClient client(_Adapter adapter) => KillTubeApiClient(
    config: ServerConfig(baseUrl: 'https://kt.example.com'),
    dio: Dio()..httpClientAdapter = adapter,
  );

  test('streams the files to /upload and reports the progress', () async {
    final file = File('${dir.path}/clip.mp4')
      ..writeAsBytesSync(List.filled(5000, 7));
    final adapter = _Adapter('{"status": "ok", "saved": 1, "results": []}');
    final progress = <int>[];

    final saved = await client(adapter).uploadFiles(
      [file.path],
      names: ['creator.dQw4w9WgXcQ.mp4'],
      onProgress: (sent, total) => progress.add(sent),
    );

    expect(saved, 1);
    expect(adapter.last!.path, 'https://kt.example.com/upload');
    expect(adapter.last!.method, 'POST');
    final form = adapter.last!.data as FormData;
    expect(form.files.single.key, 'files');
    expect(form.files.single.value.filename, 'creator.dQw4w9WgXcQ.mp4');
    expect(form.fields, isEmpty);
    expect(adapter.bytesSeen, greaterThan(5000));
    expect(progress, isNotEmpty);
  });

  test('a server error reaches the caller', () async {
    final file = File('${dir.path}/a.mp4')..writeAsBytesSync([1, 2, 3]);
    final adapter = _Adapter(
      '{"status": "error", "msg": "Uploads are disabled"}',
      status: 400,
    );
    await expectLater(
      client(adapter).uploadFiles([file.path], names: ['a.mp4']),
      throwsA(isA<MTApiException>()),
    );
  });

  test('nothing to send sends nothing', () async {
    final adapter = _Adapter('{}');
    expect(await client(adapter).uploadFiles(const [], names: const []), 0);
    expect(adapter.last, isNull);
  });
}
