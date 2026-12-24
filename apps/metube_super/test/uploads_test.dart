import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:metube_super/di.dart';
import 'package:metube_super/features/activity/uploads.dart';
import 'package:mt_core/mt_core.dart';

class _Adapter implements HttpClientAdapter {
  _Adapter(this.status, this.gate);
  final int status;
  final Completer<void> gate;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    await requestStream?.drain<void>();
    await gate.future;
    return ResponseBody.fromString(
      status == 200
          ? '{"status": "ok", "saved": 1}'
          : '{"status": "error", "msg": "nope"}',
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
  late File file;
  setUp(() {
    dir = Directory.systemTemp.createTempSync('kt-uploads');
    file = File('${dir.path}/v.mp4')..writeAsBytesSync(List.filled(2048, 1));
  });
  tearDown(() => dir.deleteSync(recursive: true));

  ProviderContainer container(int status, Completer<void> gate) {
    final client = KillTubeApiClient(
      config: ServerConfig(baseUrl: 'https://kt.example.com'),
      dio: Dio()..httpClientAdapter = _Adapter(status, gate),
    );
    final c = ProviderContainer(
      overrides: [
        apiClientProvider.overrideWithValue(client),
        historyProvider.overrideWith((ref) async => null),
      ],
    );
    addTearDown(c.dispose);
    return c;
  }

  test(
    'an upload is listed while it runs and leaves when it succeeds',
    () async {
      final gate = Completer<void>();
      final c = container(200, gate);
      final done = c
          .read(uploadsProvider.notifier)
          .start([file.path], ['clip.mp4']);
      await Future<void>.delayed(const Duration(milliseconds: 50));
      final job = c.read(uploadsProvider).single;
      expect(job.title, 'clip.mp4');
      expect(job.phase, isNot(UploadPhase.failed));
      gate.complete();
      expect(await done, isTrue);
      expect(c.read(uploadsProvider), isEmpty);
    },
  );

  test('a failed upload stays, as failed, until dismissed', () async {
    final gate = Completer<void>()..complete();
    final c = container(400, gate);
    await c.read(uploadsProvider.notifier).start([file.path], ['clip.mp4']);
    final job = c.read(uploadsProvider).single;
    expect(job.phase, UploadPhase.failed);
    expect(job.error, isA<MTApiException>());
    c.read(uploadsProvider.notifier).dismiss(job.id);
    expect(c.read(uploadsProvider), isEmpty);
  });
}
