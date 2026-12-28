class DailyPriority {
  const DailyPriority({
    required this.id,
    required this.dayKey,
    required this.timeLabel,
    required this.title,
    required this.pillarId,
    required this.isDone,
  });

  final String id;
  final String dayKey;
  final String timeLabel;
  final String title;
  final String pillarId;
  final bool isDone;

  DailyPriority copyWith({
    String? timeLabel,
    String? title,
    String? pillarId,
    bool? isDone,
  }) {
    return DailyPriority(
      id: id,
      dayKey: dayKey,
      timeLabel: timeLabel ?? this.timeLabel,
      title: title ?? this.title,
      pillarId: pillarId ?? this.pillarId,
      isDone: isDone ?? this.isDone,
    );
  }
}

class LearnedMemory {
  const LearnedMemory({
    required this.id,
    required this.dimension,
    required this.text,
    required this.confidence,
    required this.isConfirmed,
    required this.createdAt,
  });

  final String id;
  final String dimension;
  final String text;
  final String confidence;
  final bool isConfirmed;
  final DateTime createdAt;

  LearnedMemory copyWith({
    String? dimension,
    String? text,
    String? confidence,
    bool? isConfirmed,
  }) {
    return LearnedMemory(
      id: id,
      dimension: dimension ?? this.dimension,
      text: text ?? this.text,
      confidence: confidence ?? this.confidence,
      isConfirmed: isConfirmed ?? this.isConfirmed,
      createdAt: createdAt,
    );
  }
}

class QuickCaptureEntry {
  const QuickCaptureEntry({
    required this.id,
    required this.pillar,
    required this.category,
    required this.title,
    required this.detail,
    required this.rawText,
    required this.createdAt,
  });

  final String id;
  final String pillar;
  final String category;
  final String title;
  final String detail;
  final String rawText;
  final DateTime createdAt;
}

class ScratchpadNote {
  const ScratchpadNote({
    required this.id,
    required this.text,
    required this.createdAt,
  });

  final String id;
  final String text;
  final DateTime createdAt;
}
