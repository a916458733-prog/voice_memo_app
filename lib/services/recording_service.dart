import 'dart:io';
import 'dart:convert';

import '../models/recording.dart';

class RecordingService {
  final String basePath;
  static const String _metaDirName = '.meta';

  RecordingService({required this.basePath});

  String get _recordingsPath => basePath;

  String get _metaPath => '$_recordingsPath/$_metaDirName';

  /// 获取今日日期字符串 YYYY-MM-DD
  String get todayDateStr {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  /// 获取今日文件夹路径
  String get todayFolderPath {
    final path = '$_recordingsPath/$todayDateStr';
    Directory(path).createSync(recursive: true);
    return path;
  }

  /// 获取今日完整文件路径（带文件名）
  String get todayFilePath {
    final folder = todayFolderPath;
    return '$folder/${generateFileName()}';
  }

  /// 生成文件名 HH-MM-SS.m4a
  String generateFileName() {
    final now = DateTime.now();
    return '${now.hour.toString().padLeft(2, '0')}-'
        '${now.minute.toString().padLeft(2, '0')}-'
        '${now.second.toString().padLeft(2, '0')}.m4a';
  }

  /// 获取所有录音（按日期倒序、文件倒序）
  List<MapEntry<String, List<Recording>>> getRecordings() {
    final dir = Directory(_recordingsPath);
    if (!dir.existsSync()) return [];

    final folders = dir.listSync().whereType<Directory>()
      .where((d) => !d.path.endsWith(_metaDirName))
      .toList()
      ..sort((a, b) => b.path.compareTo(a.path));

    final result = <MapEntry<String, List<Recording>>>[];
    for (final folder in folders) {
      final dateStr = folder.path.split(Platform.pathSeparator).last;
      final files = folder.listSync().whereType<File>()
        .where((f) => f.path.endsWith('.m4a') || f.path.endsWith('.wav'))
        .toList()
        ..sort((a, b) => b.path.compareTo(a.path));

      if (files.isEmpty) continue;

      final recordings = files.map((f) {
        final name = f.path.split(Platform.pathSeparator).last;
        final cached = _loadMeta(name, dateStr);
        return Recording(
          name: name,
          path: f.path,
          date: dateStr,
          durationSeconds: cached?.durationSeconds ?? 0,
          transcription: cached?.transcription,
          engineUsed: cached?.engineUsed,
          isTranscribing: false,
          hasError: false,
        );
      }).toList();

      result.add(MapEntry(dateStr, recordings));
    }
    return result;
  }

  /// 保存录音元数据（转写结果缓存）
  void saveMeta(String fileName, String date, Map<String, dynamic> data) {
    final dir = Directory(_metaPath);
    if (!dir.existsSync()) dir.createSync(recursive: true);
    final file = File('$_metaPath/${date}_${fileName.replaceAll('.m4a', '.json')}');
    file.writeAsStringSync(jsonEncode(data));
  }

  Recording? _loadMeta(String fileName, String date) {
    final file = File('$_metaPath/${date}_${fileName.replaceAll('.m4a', '.json')}');
    if (!file.existsSync()) return null;
    try {
      final json = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
      return Recording.fromJson(fileName, '$_recordingsPath/$date/$fileName', date, json);
    } catch (_) {
      return null;
    }
  }

  /// 删除录音
  void deleteRecording(Recording recording) {
    final file = File(recording.path);
    if (file.existsSync()) file.deleteSync();
    // 删除元数据
    final metaFile = File('$_metaPath/${recording.date}_${recording.name.replaceAll('.m4a', '.json')}');
    if (metaFile.existsSync()) metaFile.deleteSync();
    // 尝试删除空文件夹
    final dir = Directory(recording.path.substring(0, recording.path.lastIndexOf(Platform.pathSeparator)));
    if (dir.existsSync() && dir.listSync().isEmpty) {
      dir.deleteSync();
    }
  }
}
