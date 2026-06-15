import 'dart:async';
import 'package:flutter/foundation.dart';

import 'stt_engine.dart';
import 'platform_stt_engine.dart';
import 'whisper_stt_engine.dart';

/// STT 引擎管理器
///
/// 负责引擎注册、切换、转写调度。
/// 所有引擎统一通过 [registerEngine] 注册，
/// 通过 [setCurrentEngine] 切换。
class SttEngineManager extends ChangeNotifier {
  final Map<String, SttEngine> _engines = {};
  SttEngine? _currentEngine;

  SttEngineManager() {
    // 注册内置引擎
    registerEngine(PlatformSttEngine());
    registerEngine(WhisperSttEngine());
    // 默认使用平台原生引擎
    _currentEngine = _engines['platform-stt'];
  }

  /// 注册引擎
  void registerEngine(SttEngine engine) {
    _engines[engine.id] = engine;
  }

  /// 获取所有可用引擎
  List<SttEngine> get engines => _engines.values.toList();

  /// 获取当前引擎
  SttEngine? get currentEngine => _currentEngine;

  /// 当前引擎 ID
  String get currentEngineId => _currentEngine?.id ?? '';

  /// 切换引擎
  void setCurrentEngine(String id) {
    if (_engines.containsKey(id)) {
      _currentEngine = _engines[id];
      notifyListeners();
    }
  }

  /// 执行转写
  Future<SttResult> transcribe(String audioPath) async {
    final engine = _currentEngine;
    if (engine == null) {
      throw Exception('未选择转写引擎');
    }
    return engine.transcribe(audioPath);
  }

  @override
  void dispose() {
    for (final engine in _engines.values) {
      engine.dispose();
    }
    super.dispose();
  }
}
