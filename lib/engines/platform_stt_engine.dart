import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:speech_to_text/speech_to_text.dart';

import 'stt_engine.dart';

/// 平台原生语音识别引擎
///
/// 使用各平台内置的语音识别 API（Google/Siri/Windows Speech Recognition）
/// 实时麦克风录音转写，录音完成后立即获取识别结果
class PlatformSttEngine extends SttEngine {
  final SpeechToText _speechToText = SpeechToText();
  bool _initialized = false;

  // 实时识别结果收集
  String _recognizedText = '';
  bool _isListening = false;

  @override
  String get id => 'platform-stt';

  @override
  String get name => '平台原生语音识别';

  @override
  String get description => '使用操作系统内置语音识别 API，免费，支持中文，需要网络';

  @override
  bool get isInitialized => _initialized;

  @override
  Future<void> init() async {
    if (_initialized) return;
    final available = await _speechToText.initialize(
      onError: (error) => debugPrint('STT error: $error'),
      onStatus: (status) => debugPrint('STT status: $status'),
    );
    if (!available) {
      throw Exception('语音识别不可用，请检查权限和系统设置');
    }
    _initialized = true;
  }

  /// 开始实时监听语音识别
  Future<void> startListening() async {
    if (!_initialized) await init();
    _recognizedText = '';
    _isListening = true;
    await _speechToText.listen(
      onResult: (result) {
        _recognizedText = result.recognizedWords;
      },
      localeId: 'zh_CN',
      cancelOnError: true,
      listenMode: ListenMode.confirmation,
    );
  }

  /// 停止监听，返回识别结果
  Future<String> stopListening() async {
    if (_isListening) {
      await _speechToText.stop();
      _isListening = false;
    }
    return _recognizedText;
  }

  @override
  Future<SttResult> transcribe(String audioPath) async {
    if (!_initialized) await init();
    // speech_to_text 插件主要用于实时识别，不支持直接读取已有音频文件
    // 此处返回提示。实际使用中通过 startListening/stopListening 实时转写
    return SttResult(
      text: '',
      durationSeconds: 0,
    );
  }

  @override
  Future<void> dispose() async {
    if (_isListening) await _speechToText.stop();
    _initialized = false;
  }
}
