# 接入新 STT 引擎

## 接口协议

所有引擎必须实现 `SttEngine` 抽象类：

```dart
abstract class SttEngine {
  String get id;          // 唯一标识，如 'aliyun-stt'
  String get name;        // 显示名称，如 '阿里云语音识别'
  String get description; // 描述文本
  bool get isInitialized;

  Future<void> init();
  Future<SttResult> transcribe(String audioPath);
  Future<void> dispose();
}
```

`SttResult`:
- `text` — 转写全文
- `segments` — 可选的分段时间戳列表
- `durationSeconds` — 音频时长

## 注册步骤

1. 在 `lib/engines/` 下新建 Dart 文件实现 `SttEngine`
2. 在 `lib/engines/stt_engine_manager.dart` 中导入并注册：
   ```dart
   registerEngine(YourEngine());
   ```
3. 重启应用，底部引擎选择器自动出现新引擎
