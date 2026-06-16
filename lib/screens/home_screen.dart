import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:record/record.dart';
import 'package:path_provider/path_provider.dart';
import 'package:audioplayers/audioplayers.dart';

import '../models/recording.dart';
import '../services/recording_service.dart';
import '../engines/stt_engine_manager.dart';
import '../engines/platform_stt_engine.dart';
import '../widgets/recording_item.dart';
import '../widgets/engine_selector.dart';
import 'detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final AudioRecorder _recorder = AudioRecorder();
  final AudioPlayer _player = AudioPlayer();
  final SttEngineManager _engineManager = SttEngineManager();

  late RecordingService _recordingService;
  List<MapEntry<String, List<Recording>>> _recordings = [];

  bool _isRecording = false;
  bool _isPlaying = false;
  String? _playingPath;
  Timer? _timer;
  int _recordingSeconds = 0;

  @override
  void initState() {
    super.initState();
    _initService();
    _engineManager.addListener(_onEngineChanged);
  }

  Future<void> _initService() async {
    final dir = await getApplicationDocumentsDirectory();
    _recordingService = RecordingService(basePath: dir.path);
    _refreshRecordings();
  }

  void _refreshRecordings() {
    setState(() {
      _recordings = _recordingService.getRecordings();
    });
  }

  void _onEngineChanged() {}

  // ---- 录音 ----
  Future<void> _startRecording() async {
    try {
      final hasPermission = await _recorder.hasPermission();
      if (!hasPermission) {
        _showSnackBar('需要麦克风权限');
        return;
      }

      // 启动实时语音识别
      final engine = _engineManager.currentEngine;
      if (engine is PlatformSttEngine) {
        try { await engine.startListening(); } catch (_) {}
      }

      final filePath = _recordingService.todayFilePath;
      await _recorder.start(
        const RecordConfig(
          encoder: AudioEncoder.aacLc,
          bitRate: 128000,
          sampleRate: 44100,
        ),
        path: filePath,
      );

      setState(() {
        _isRecording = true;
        _recordingSeconds = 0;
      });

      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted) setState(() => _recordingSeconds++);
      });
    } catch (e) {
      _showSnackBar('录音启动失败: $e');
    }
  }

  Future<void> _stopRecording() async {
    String? path;
    String? sttText;

    try {
      path = await _recorder.stop();
    } catch (_) {}
    _timer?.cancel();

    // 获取 STT 转写结果
    final engine = _engineManager.currentEngine;
    if (engine is PlatformSttEngine) {
      try { sttText = await engine.stopListening(); } catch (_) {}
    }

    if (mounted) setState(() => _isRecording = false);

    if (path != null) {
      final name = path.split('/').last;
      final date = path.split('/')[path.split('/').length - 2];
      final text = (sttText != null && sttText.isNotEmpty) ? sttText : '';

      // 保存转写结果
      if (text.isNotEmpty) {
        _recordingService.saveMeta(name, date, {
          'transcription': text,
          'engineUsed': _engineManager.currentEngineId,
          'durationSeconds': _recordingSeconds,
          'segments': [],
        });
      }

      _refreshRecordings();
    }
  }

  // ---- 详情页 ----
  void _openDetail(Recording recording) {
    final date = recording.date;
    Navigator.push(context, MaterialPageRoute(
      builder: (_) => DetailScreen(recording: recording, date: date),
    ));
  }

  // ---- 播放 ----
  Future<void> _playRecording(Recording recording) async {
    if (_isPlaying && _playingPath == recording.path) {
      await _player.stop();
      setState(() { _isPlaying = false; _playingPath = null; });
      return;
    }
    if (_isPlaying) await _player.stop();

    try {
      await _player.play(DeviceFileSource(recording.path));
      setState(() { _isPlaying = true; _playingPath = recording.path; });
      _player.onPlayerComplete.listen((_) {
        if (mounted) setState(() { _isPlaying = false; _playingPath = null; });
      });
    } catch (_) {}
  }

  // ---- 导出 ----
  Future<void> _exportWord(Recording recording) async {
    final text = recording.transcription;
    if (text == null || text.isEmpty) {
      _showSnackBar('没有转写结果可导出');
      return;
    }
    final dir = await getApplicationDocumentsDirectory();
    final exportDir = Directory('${dir.path}/exports');
    if (!exportDir.existsSync()) exportDir.createSync(recursive: true);
    final exportFile = File('${exportDir.path}/${recording.date}_${recording.displayName}.txt');
    await exportFile.writeAsString('语音速记 - ${recording.date} ${recording.displayName}\n${'=' * 40}\n录音时间: ${recording.displayTime}\n${recording.durationSeconds > 0 ? '录音时长: ${recording.durationFormatted}' : ''}\n转写引擎: ${_engineManager.currentEngineId}\n\n${'=' * 40}\n转写全文:\n\n$text\n');
    _showSnackBar('导出成功: ${exportFile.path}');
  }

  void _deleteRecording(Recording recording) {
    _recordingService.deleteRecording(recording);
    _refreshRecordings();
  }

  void _showSnackBar(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), duration: const Duration(seconds: 2)));
  }

  @override
  void dispose() {
    _recorder.dispose();
    _player.dispose();
    _timer?.cancel();
    _engineManager.removeListener(_onEngineChanged);
    _engineManager.dispose();
    super.dispose();
  }

  // ---- UI ----
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1a1a2e),
      appBar: AppBar(
        title: const Text('语音速记', style: TextStyle(color: Colors.grey)),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Column(
        children: [
          Expanded(child: _buildRecordingList()),
          _buildRecorderArea(),
          EngineSelector(engineManager: _engineManager),
        ],
      ),
    );
  }

  Widget _buildRecordingList() {
    if (_recordings.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('🎤', style: TextStyle(fontSize: 48)),
            const SizedBox(height: 12),
            Text('还没有录音记录', style: TextStyle(color: Colors.grey[600], fontSize: 15)),
            const SizedBox(height: 6),
            Text('点击下方按钮开始录制', style: TextStyle(color: Colors.grey[700], fontSize: 12)),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: _recordings.length,
      itemBuilder: (context, index) {
        final group = _recordings[index];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 8, bottom: 4, left: 4),
              child: Text(group.key, style: TextStyle(fontSize: 12, color: Colors.grey[600], fontWeight: FontWeight.w500)),
            ),
            ...group.value.map((r) => RecordingItem(
              recording: r,
              isPlaying: _isPlaying && _playingPath == r.path,
              onPlay: () => _playRecording(r),
              onTap: () => _openDetail(r),
              onDelete: () => _deleteRecording(r),
              onExport: () => _exportWord(r),
            )),
          ],
        );
      },
    );
  }

  Widget _buildRecorderArea() {
    return Container(
      padding: const EdgeInsets.only(top: 16, bottom: 4),
      child: Column(
        children: [
          Text(
            _isRecording
                ? '${(_recordingSeconds ~/ 60).toString().padLeft(2, '0')}:${(_recordingSeconds % 60).toString().padLeft(2, '0')}'
                : '00:00',
            style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w200, color: Colors.grey, letterSpacing: 2),
          ),
          const SizedBox(height: 8),
          GestureDetector(
            onTap: _isRecording ? _stopRecording : _startRecording,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              width: 80, height: 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: _isRecording
                    ? const LinearGradient(colors: [Colors.redAccent, Colors.red])
                    : const LinearGradient(colors: [Color(0xFF6366f1), Color(0xFF8b5cf6)]),
                boxShadow: _isRecording
                    ? [BoxShadow(color: Colors.red.withOpacity(0.5), blurRadius: 40, spreadRadius: 5)]
                    : [BoxShadow(color: const Color(0xFF6366f1).withOpacity(0.3), blurRadius: 30)],
              ),
              child: AnimatedScale(
                scale: _isRecording ? 0.6 : 1.0,
                duration: const Duration(milliseconds: 300),
                child: _isRecording
                    ? Container(width: 24, height: 24, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(4)))
                    : const Icon(Icons.mic, color: Colors.white, size: 32),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            _isRecording ? '录音中...' : '点击录制',
            style: TextStyle(fontSize: 12, color: _isRecording ? Colors.redAccent : Colors.grey[600]),
          ),
        ],
      ),
    );
  }
}
