import 'stt_engine.dart';

/// Whisper 本地 STT 引擎
///
/// 基于 whisper_flutter 包调用 ONNX 格式的 Whisper 模型，
/// 纯本地运行，支持中文，无需网络。
///
/// NOTE: 此引擎需要额外集成 whisper_flutter 或 flutter_whisper，
/// 当前版本预留接口，后续接入。
class WhisperSttEngine extends SttEngine {
  bool _initialized = false;

  @override
  String get id => 'whisper-local';

  @override
  String get name => 'Whisper 本地引擎';

  @override
  String get description => '基于 Whisper 模型的纯本地语音识别，离线运行，支持中文，不依赖网络';

  @override
  bool get isInitialized => _initialized;

  @override
  Future<void> init() async {
    if (_initialized) return;
    // TODO: 初始化 Whisper 模型
    // 实际接入时可参考 flutter_whisper 或 whisper_dart 包
    _initialized = true;
  }

  @override
  Future<SttResult> transcribe(String audioPath) async {
    if (!_initialized) await init();

    // TODO: 调用 Whisper 模型转写
    // 返回模拟结果用于开发调试
    return SttResult(
      text: '（Whisper 本地引擎尚未接入，此为占位结果）',
      durationSeconds: 0,
    );
  }

  @override
  Future<void> dispose() async {
    _initialized = false;
  }
}
