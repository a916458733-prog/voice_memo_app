import 'dart:async';
import 'dart:io';
import 'package:speech_to_text/speech_to_text.dart';

import 'stt_engine.dart';

/// 平台原生语音识别引擎
///
/// 使用各平台内置的语音识别 API：
/// - Android: Google Speech Recognition
/// - iOS: Siri Speech Recognition
/// - Windows: Windows Speech Recognition
///
/// 优点：免费、三端可用、无需下载模型
/// 缺点：需要网络（部分平台）、只能实时识别不能转写已存文件
class PlatformSttEngine extends SttEngine {
  final SpeechToText _speechToText = SpeechToText();
  bool _initialized = false;

  @override
  String get id => 'platform-stt';

  @override
  String get name => '平台原生语音识别';

  @override
  String get description => '使用操作系统内置语音识别 API（Google/Siri/Windows），免费在线识别，无需下载模型';

  @override
  bool get isInitialized => _initialized;

  @override
  Future<void> init() async {
    if (_initialized) return;
    final available = await _speechToText.initialize(
      onError: (error) {},
      onStatus: (status) {},
    );
    if (!available) {
      throw Exception('语音识别不可用，请检查权限和系统设置');
    }
    _initialized = true;
  }

  @override
  Future<SttResult> transcribe(String audioPath) async {
    if (!_initialized) await init();

    final file = File(audioPath);
    if (!file.existsSync()) {
      throw Exception('音频文件不存在: $audioPath');
    }

    // speech_to_text 插件核心支持实时麦克风识别，
    // 对于已存音频文件，使用系统 STT 能力有限。
    // 推荐使用 Whisper 本地引擎做离线文件转写。
    return SttResult(
      text: '[平台原生引擎] 如需转写已有录音，请切换到 Whisper 本地引擎。',
      durationSeconds: 0,
    );
  }

  @override
  Future<void> dispose() async {
    await _speechToText.stop();
    _initialized = false;
  }
}
