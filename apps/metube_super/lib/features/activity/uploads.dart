import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../di.dart';

enum UploadPhase { uploading, saving, failed }

/// One transfer from this phone to the server's library.
class UploadJob {
  const UploadJob({
    required this.id,
    required this.title,
    required this.files,
    this.sent = 0,
    this.total = 0,
    this.phase = UploadPhase.uploading,
    this.error,
  });

  final int id;
  final String title;
  final int files;
  final int sent;
  final int total;
  final UploadPhase phase;

  /// What went wrong, translated where it is shown.
  final Object? error;

  double? get progress => total > 0 ? sent / total : null;

  UploadJob copyWith({
    int? sent,
    int? total,
    UploadPhase? phase,
    Object? error,
  }) => UploadJob(
    id: id,
    title: title,
    files: files,
    sent: sent ?? this.sent,
    total: total ?? this.total,
    phase: phase ?? this.phase,
    error: error ?? this.error,
  );
}

/// The uploads in flight, and the failed ones until dismissed. A finished
/// upload leaves the list: the server then lists its videos as saved.
class UploadsNotifier extends StateNotifier<List<UploadJob>> {
  UploadsNotifier(this._ref) : super(const []);

  final Ref _ref;
  int _next = 0;

  /// Sends [paths] (named [names]) as one upload. Returns false when no
  /// server is configured.
  Future<bool> start(List<String> paths, List<String> names) async {
    final api = _ref.read(apiClientProvider);
    if (api == null || paths.isEmpty) return false;
    final id = ++_next;
    _put(
      UploadJob(
        id: id,
        title: names.length == 1
            ? names.first
            : '${names.length} × ${names.first}, …',
        files: names.length,
      ),
    );
    try {
      await api.uploadFiles(
        paths,
        names: names,
        onProgress: (sent, total) => _update(
          id,
          (j) => j.copyWith(
            sent: sent,
            total: total,
            phase: sent >= total ? UploadPhase.saving : UploadPhase.uploading,
          ),
        ),
      );
      state = [
        for (final j in state)
          if (j.id != id) j,
      ];
      // The server indexes the upload; read the history again.
      _ref.invalidate(historyProvider);
    } on Object catch (e) {
      _update(id, (j) => j.copyWith(phase: UploadPhase.failed, error: e));
    }
    return true;
  }

  /// Picks files on the phone and uploads them; false if nothing was
  /// picked or no server is set.
  Future<bool> pickAndUpload() async {
    final picked = await FilePicker.platform.pickFiles(allowMultiple: true);
    final files = [
      for (final f in picked?.files ?? const <PlatformFile>[])
        if (f.path != null) f,
    ];
    if (files.isEmpty) return false;
    return start(
      [for (final f in files) f.path!],
      [for (final f in files) f.name],
    );
  }

  void dismiss(int id) => state = [
    for (final j in state)
      if (j.id != id) j,
  ];

  void _put(UploadJob job) => state = [...state, job];

  void _update(int id, UploadJob Function(UploadJob) change) =>
      state = [for (final j in state) j.id == id ? change(j) : j];
}

final uploadsProvider = StateNotifierProvider<UploadsNotifier, List<UploadJob>>(
  UploadsNotifier.new,
);
