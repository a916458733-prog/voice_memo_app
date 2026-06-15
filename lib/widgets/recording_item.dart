import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/recording.dart';

class RecordingItem extends StatelessWidget {
  final Recording recording;
  final bool isPlaying;
  final VoidCallback onPlay;
  final VoidCallback onDelete;
  final VoidCallback? onExport;
  final VoidCallback? onExpandTranscription;

  const RecordingItem({
    super.key,
    required this.recording,
    this.isPlaying = false,
    required this.onPlay,
    required this.onDelete,
    this.onExport,
    this.onExpandTranscription,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      margin: EdgeInsets.only(bottom: 6),
      decoration: BoxDecoration(
        color: isPlaying
            ? theme.colorScheme.primaryContainer.withOpacity(0.3)
            : theme.brightness == Brightness.dark
                ? Colors.white.withOpacity(0.04)
                : Colors.grey.withOpacity(0.06),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 主行
          InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: onPlay,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(
                children: [
                  // 播放图标
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: theme.colorScheme.primary.withOpacity(0.2),
                    ),
                    child: Icon(
                      isPlaying ? Icons.pause : Icons.play_arrow_rounded,
                      color: theme.colorScheme.primary,
                      size: 20,
                    ),
                  ),
                  SizedBox(width: 12),
                  // 文件信息
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          recording.displayName,
                          style: TextStyle(
                            fontSize: 14,
                            color: theme.colorScheme.onSurface,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        SizedBox(height: 2),
                        Text(
                          recording.displayTime,
                          style: TextStyle(
                            fontSize: 11,
                            color: theme.colorScheme.onSurface.withOpacity(0.4),
                          ),
                        ),
                      ],
                    ),
                  ),
                  // 操作按钮
                  if (onExport != null && recording.transcription != null)
                    IconButton(
                      icon: Icon(Icons.description_outlined, size: 18),
                      color: Colors.grey,
                      onPressed: onExport,
                      padding: EdgeInsets.all(4),
                      constraints: BoxConstraints(minWidth: 28, minHeight: 28),
                      tooltip: '导出 Word',
                    ),
                  IconButton(
                    icon: Icon(Icons.delete_outline, size: 18),
                    color: Colors.grey,
                    onPressed: onDelete,
                    padding: EdgeInsets.all(4),
                    constraints: BoxConstraints(minWidth: 28, minHeight: 28),
                    tooltip: '删除',
                  ),
                ],
              ),
            ),
          ),
          // 转写状态行
          _buildTranscriptionStatus(theme),
        ],
      ),
    );
  }

  Widget _buildTranscriptionStatus(ThemeData theme) {
    if (recording.isTranscribing) {
      return Padding(
        padding: EdgeInsets.only(left: 60, right: 14, bottom: 10),
        child: Row(
          children: [
            SizedBox(
              width: 12, height: 12,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            SizedBox(width: 6),
            Text('转写中…', style: TextStyle(fontSize: 11, color: Colors.grey)),
          ],
        ),
      );
    }

    if (recording.hasError) {
      return Padding(
        padding: EdgeInsets.only(left: 60, right: 14, bottom: 10),
        child: Text('✗ 转写失败', style: TextStyle(fontSize: 11, color: Colors.redAccent)),
      );
    }

    if (recording.transcription != null && recording.transcription!.isNotEmpty) {
      return Padding(
        padding: EdgeInsets.only(left: 60, right: 14, bottom: 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.check_circle, size: 12, color: Colors.green),
                SizedBox(width: 4),
                Text('已转写', style: TextStyle(fontSize: 11, color: Colors.green)),
              ],
            ),
            SizedBox(height: 4),
            // 转写预览（最多2行）
            InkWell(
              onTap: onExpandTranscription,
              child: Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(
                  color: theme.brightness == Brightness.dark
                      ? Colors.white.withOpacity(0.02)
                      : Colors.grey.withOpacity(0.04),
                  borderRadius: BorderRadius.circular(8),
                  border: Border(left: BorderSide(color: theme.colorScheme.primary.withOpacity(0.3), width: 3)),
                ),
                child: Text(
                  recording.transcription!,
                  style: TextStyle(fontSize: 13, color: Colors.grey),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return SizedBox.shrink();
  }
}
