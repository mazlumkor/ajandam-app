enum PlanScope { daily, weekly, monthly }

class AgendaItem {
  final int? id;
  final String title;
  final String note;
  final DateTime date;
  final String? timeText; // Ornek: "14:30"
  final PlanScope scope;
  final String category; // Is, Kisisel, Saglik, Egitim
  final bool isCompleted;
  final bool hasReminder;
  final int reminderMinutesBefore; // 0 = tam saatinde, 15, 30

  AgendaItem({
    this.id,
    required this.title,
    this.note = '',
    required this.date,
    this.timeText,
    this.scope = PlanScope.daily,
    this.category = 'Kişisel',
    this.isCompleted = false,
    this.hasReminder = false,
    this.reminderMinutesBefore = 0,
  });

  String get dateKey {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  String get monthKey {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    return '$y-$m';
  }

  AgendaItem copyWith({
    int? id,
    String? title,
    String? note,
    DateTime? date,
    String? timeText,
    PlanScope? scope,
    String? category,
    bool? isCompleted,
    bool? hasReminder,
    int? reminderMinutesBefore,
  }) {
    return AgendaItem(
      id: id ?? this.id,
      title: title ?? this.title,
      note: note ?? this.note,
      date: date ?? this.date,
      timeText: timeText ?? this.timeText,
      scope: scope ?? this.scope,
      category: category ?? this.category,
      isCompleted: isCompleted ?? this.isCompleted,
      hasReminder: hasReminder ?? this.hasReminder,
      reminderMinutesBefore:
          reminderMinutesBefore ?? this.reminderMinutesBefore,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'note': note,
      'dateKey': dateKey,
      'monthKey': monthKey,
      'timeText': timeText,
      'scope': scope.name,
      'category': category,
      'isCompleted': isCompleted ? 1 : 0,
      'hasReminder': hasReminder ? 1 : 0,
      'reminderMinutesBefore': reminderMinutesBefore,
    };
  }

  factory AgendaItem.fromMap(Map<String, dynamic> map) {
    final parts = (map['dateKey'] as String).split('-');
    final parsedDate = DateTime(
      int.parse(parts[0]),
      int.parse(parts[1]),
      int.parse(parts[2]),
    );

    return AgendaItem(
      id: map['id'] as int?,
      title: map['title'] as String,
      note: (map['note'] as String?) ?? '',
      date: parsedDate,
      timeText: map['timeText'] as String?,
      scope: PlanScope.values.firstWhere(
        (s) => s.name == map['scope'],
        orElse: () => PlanScope.daily,
      ),
      category: (map['category'] as String?) ?? 'Kişisel',
      isCompleted: (map['isCompleted'] as int? ?? 0) == 1,
      hasReminder: (map['hasReminder'] as int? ?? 0) == 1,
      reminderMinutesBefore: map['reminderMinutesBefore'] as int? ?? 0,
    );
  }
}