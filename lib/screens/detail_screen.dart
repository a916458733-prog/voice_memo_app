import 'dart:async';
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';

import '../models/recording.dart';

class DetailScreen extends StatefulWidget {
  final Recording recording;
  final String date;

  const DetailScreen({super.key, required this.recording, required this.date});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  final AudioPlayer _player = AudioPlayer();
  bool _isPlaying = false;
  int _currentSegment = -1;
  Timer? _progressTimer;
  double _playProgress = 0;
  List<_Segment> _segments = [];

  @override
  void initState() {
    super.initState();
    _parseSegments();
  }

  void _parseSegments() {
    final text = widget.recording.transcription ?? '';
    if (text.isEmpty) return;
    final parts = text.split(RegExp(r'(?<=[。！？])')).map((s) => s.trim()).where((s) => s.isNotEmpty).toList();
    if (parts.isEmpty) {
      _segments = [_Segment(text: text, start: 0, end: 10)];
      return;
    }
    final totalDur = widget.recording.durationSeconds > 0 ? widget.recording.durationSeconds.toDouble() : 10.0;
    final per = totalDur / parts.length;
    _segments = parts.asMap().entries.map((e) => _Segment(
      text: e.value,
      start: e.key * per,
      end: (e.key + 1) * per,
    )).toList();
  }

  Future<void> _playSegment(int index) async {
    if (_isPlaying && _currentSegment == index) {
      await _player.stop();
      _resetPlayback();
      return;
    }
    if (_isPlaying) await _player.stop();

    try {
      await _player.play(DeviceFileSource(widget.recording.path));
      setState(() {
        _currentSegment = index;
        _isPlaying = true;
        _playProgress = 0;
      });

      final seg = _segments[index];
      final dur = seg.end - seg.start;
      _progressTimer?.cancel();
      _progressTimer = Timer.periodic(const Duration(milliseconds: 100), (t) {
        _playProgress += 0.1;
        if (_playProgress >= dur) {
          t.cancel();
          if (index < _segments.length - 1) {
            _playSegment(index + 1);
          } else {
            _resetPlayback();
          }
        } else {
          setState(() {});
        }
      });
    } catch (_) {}
  }

  void _resetPlayback() {
    _progressTimer?.cancel();
    setState(() {
      _isPlaying = false;
      _currentSegment = -1;
      _playProgress = 0;
    });
  }

  @override
  void dispose() {
    _progressTimer?.cancel();
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1a1a2e),
      appBar: AppBar(
        title: Text(widget.recording.displayName, style: const TextStyle(color: Colors.grey, fontSize: 16)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.grey),
          onPressed: () => Navigator.pop(context),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(30),
          child: Padding(
            padding: const EdgeInsets.only(left: 16, right: 16, bottom: 8),
            child: Row(
              children: [
                Text(widget.date, style: const TextStyle(color: Colors.grey, fontSize: 12)),
                const Spacer(),
                Text('${_segments.length}句', style: const TextStyle(color: Colors.grey, fontSize: 12)),
              ],
            ),
          ),
        ),
      ),
      body: _segments.isEmpty
          ? const Center(child: Text('暂无转写内容', style: TextStyle(color: Colors.grey, fontSize: 14)))
          : ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              itemCount: _segments.length,
              itemBuilder: (context, index) {
                final seg = _segments[index];
                final isActive = _currentSegment == index;
                return Column(
                  children: [
                    InkWell(
                      onTap: () => _playSegment(index),
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: isActive ? const Color(0xFF6366f1).withOpacity(0.15) : Colors.transparent,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              margin: const EdgeInsets.only(top: 2),
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: isActive ? const Color(0xFF6366f1) : const Color(0xFF6366f1).withOpacity(0.15),
                              ),
                              child: Icon(
                                isActive && _isPlaying ? Icons.pause : Icons.play_arrow_rounded,
                                color: isActive ? Colors.white : const Color(0xFF818cf8),
                                size: 18,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                seg.text,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: isActive ? Colors.white : Colors.grey[400],
                                  height: 1.5,
                                ),
                              ),
                            ),
                            Text(
                              _formatTime(seg.start),
                              style: TextStyle(fontSize: 10, color: Colors.grey[600]),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (isActive && _isPlaying)
                      Padding(
                        padding: const EdgeInsets.only(left: 40),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(2),
                          child: LinearProgressIndicator(
                            value: _segments[index].end - _segments[index].start > 0
                                ? _playProgress / (_segments[index].end - _segments[index].start)
                                : 0,
                            backgroundColor: Colors.white.withOpacity(0.06),
                            valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF6366f1)),
                            minHeight: 2,
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
    );
  }

  String _formatTime(double sec) {
    final m = (sec ~/ 60).toString().padLeft(2, '0');
    final s = (sec % 60).toInt().toString().padLeft(2, '0');
    return '$m:$s';
  }
}

class _Segment {
  final String text;
  final double start;
  final double end;
  _Segment({required this.text, required this.start, required this.end});
}
