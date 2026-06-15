import '../models/recording.dart';

/// STT（语音转文字）引擎接口
///
/// 所有引擎必须实现此接口。
/// 在 [SttEngineManager] 中注册后即可使用。
abstract class SttEngine {
  String get id;
  String get name;
  String get description;
  bool get isInitialized;

  /// 初始化（加载模型等），首次调用 [transcribe] 前会自动调用
  Future<void> init();

  /// 转写音频文件
  /// [audioPath] 音频文件绝对路径
  /// 返回 [SttResult]
  Future<SttResult> transcribe(String audioPath);

  /// 释放资源
  Future<void> dispose();
}

class SttResult {
  final String text;
  final List<SttSegment>? segments;
  final int durationSeconds;

  SttResult({
    required this.text,
    this.segments,
    this.durationSeconds = 0,
  });
}

class SttSegment {
  final double start;
  final double end;
  final String text;

  SttSegment({required this.start, required this.end, required this.text});
}
