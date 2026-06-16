# 语音速记 App

三端通用语音速记应用 (Android / iOS / Windows)

## 功能

- 🎤 一键录音，自动按日期归档
- 📝 语音转文字（引擎插件架构，可切换）
- 🔊 逐句回放（类似讯飞语记）
- ✏️ 自定义标题，自动取转写前5字
- 📄 导出 Word 文档
- ➕ 续录功能

## STT 引擎体系

`lib/engines/` — 统一的引擎接口，支持切换和扩展。

接入新引擎：在 `lib/engines/` 下实现 `SttEngine` 接口，在 `stt_engine_manager.dart` 注册一行即可。

详见 `lib/engines/engine_interface.md`

## 构建

```bash
flutter pub get
flutter build apk --debug     # Android
flutter build ios              # iOS (需 Mac)
flutter build windows          # Windows
```
