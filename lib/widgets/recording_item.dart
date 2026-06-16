import 'package:flutter/material.dart';
import '../models/recording.dart';

class RecordingItem extends StatelessWidget {
  final Recording recording;
  final bool isPlaying;
  final VoidCallback onPlay;
  final VoidCallback onDelete;
  final VoidCallback? onExport;
  final VoidCallback? onTap;

  const RecordingItem({
    super.key,
    required this.recording,
    this.isPlaying = false,
    required this.onPlay,
    required this.onDelete,
    this.onExport,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      decoration: BoxDecoration(
        color: isPlaying
            ? theme.colorScheme.primaryContainer.withOpacity(0.3)
            : Colors.white.withOpacity(0.04),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: onTap ?? onPlay,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: onPlay,
                    child: Container(
                      width: 36, height: 36,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: theme.colorScheme.primary.withOpacity(0.2),
                      ),
                      child: Icon(
                        isPlaying ? Icons.pause : Icons.play_arrow_rounded,
                        color: theme.colorScheme.primary, size: 20,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          recording.displayName,
                          style: TextStyle(fontSize: 14, color: theme.colorScheme.onSurface),
                          maxLines: 1, overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          recording.displayTime,
                          style: TextStyle(fontSize: 11, color: theme.colorScheme.onSurface.withOpacity(0.4)),
                        ),
                      ],
                    ),
                  ),
                  if (onExport != null && recording.transcription != null)
                    IconButton(
                      icon: const Icon(Icons.description_outlined, size: 18),
                      color: Colors.grey, onPressed: onExport,
                      padding: EdgeInsets.all(4),
                      constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                    ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline, size: 18),
                    color: Colors.grey, onPressed: onDelete,
                    padding: EdgeInsets.all(4),
                    constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                  ),
                ],
              ),
            ),
          ),
          _buildTranscriptionStatus(theme),
        ],
      ),
    );
  }

  Widget _buildTranscriptionStatus(ThemeData theme) {
    if (recording.isTranscribing) {
      return Padding(
        padding: const EdgeInsets.only(left: 60, right: 14, bottom: 10),
        child: Row(children: [
          SizedBox(width: 12, height: 12, child: CircularProgressIndicator(strokeWidth: 2)),
          const SizedBox(width: 6),
          const Text('转写中…', style: TextStyle(fontSize: 11, color: Colors.grey)),
        ]),
      );
    }

    if (recording.hasError) {
      return const Padding(
        padding: EdgeInsets.only(left: 60, right: 14, bottom: 10),
        child: Text('✗ 转写失败', style: TextStyle(fontSize: 11, color: Colors.redAccent)),
      );
    }

    if (recording.transcription != null && recording.transcription!.isNotEmpty) {
      return Padding(
        padding: const EdgeInsets.only(left: 60, right: 14, bottom: 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              const Icon(Icons.check_circle, size: 12, color: Colors.green),
              const SizedBox(width: 4),
              const Text('已转写', style: TextStyle(fontSize: 11, color: Colors.green)),
            ]),
            const SizedBox(height: 4),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.02),
                borderRadius: BorderRadius.circular(8),
                border: Border(left: BorderSide(color: theme.colorScheme.primary.withOpacity(0.3), width: 3)),
              ),
              child: Text(
                recording.transcription!,
                style: const TextStyle(fontSize: 13, color: Colors.grey),
                maxLines: 2, overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      );
    }

    return const SizedBox.shrink();
  }
}
