class Recording {
  final String name;
  final String path;
  final String date;
  final int durationSeconds;
  String? transcription;
  String? engineUsed;
  bool isTranscribing;
  bool hasError;

  Recording({
    required this.name,
    required this.path,
    required this.date,
    this.durationSeconds = 0,
    this.transcription,
    this.engineUsed,
    this.isTranscribing = false,
    this.hasError = false,
  });

  String get displayTime {
    final match = RegExp(r'(\d{2})-(\d{2})-(\d{2})').firstMatch(name);
    if (match != null) {
      return '${match.group(1)}:${match.group(2)}:${match.group(3)}';
    }
    return name.replaceAll('.m4a', '').replaceAll('.wav', '');
  }

  String get displayName {
    return name.replaceAll(RegExp(r'\.(wav|m4a|mp3|webm)$'), '');
  }

  String get durationFormatted {
    final min = durationSeconds ~/ 60;
    final sec = durationSeconds % 60;
    return '${min.toString().padLeft(2, '0')}:${sec.toString().padLeft(2, '0')}';
  }

  Map<String, dynamic> toJson() => {
    'transcription': transcription,
    'engineUsed': engineUsed,
    'durationSeconds': durationSeconds,
  };

  static Recording? fromJson(String name, String path, String date, Map<String, dynamic>? json) {
    if (json == null) return null;
    return Recording(
      name: name,
      path: path,
      date: date,
      transcription: json['transcription'] as String?,
      engineUsed: json['engineUsed'] as String?,
      durationSeconds: json['durationSeconds'] as int? ?? 0,
      isTranscribing: false,
      hasError: false,
    );
  }
}
