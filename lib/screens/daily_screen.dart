import 'package:flutter/material.dart';
import '../models/agenda_item.dart';
import '../widgets/agenda_helpers.dart';
import '../widgets/agenda_item_tile.dart';

class DailyScreen extends StatelessWidget {
  final DateTime selectedDate;
  final List<AgendaItem> items;
  final void Function(DateTime newDate) onDateChanged;
  final void Function(AgendaItem item) onToggleItem;
  final void Function(AgendaItem item) onEditItem;
  final void Function(int id) onDeleteItem;

  const DailyScreen({
    super.key,
    required this.selectedDate,
    required this.items,
    required this.onDateChanged,
    required this.onToggleItem,
    required this.onEditItem,
    required this.onDeleteItem,
  });

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final current = DateTime(
      selectedDate.year,
      selectedDate.month,
      selectedDate.day,
    );
    final isToday = isSameDay(current, today);
    final isPast = current.isBefore(today);

    final completedCount = items.where((e) => e.isCompleted).length;
    final progress = items.isEmpty ? 0.0 : completedCount / items.length;

    return Column(
      children: [
        Container(
          color: AppColors.surface,
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.chevron_left_rounded),
                    onPressed: () => onDateChanged(
                      current.subtract(const Duration(days: 1)),
                    ),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              isToday
                                  ? 'Bugün'
                                  : isPast
                                      ? 'Geçmiş Kayıt'
                                      : 'Planlanan Gün',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: isPast
                                    ? AppColors.muted
                                    : AppColors.accent,
                              ),
                            ),
                          ],
                        ),
                        Text(
                          formatFullDate(current),
                          style: const TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w700,
                            color: AppColors.ink,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (!isToday)
                    TextButton(
                      onPressed: () => onDateChanged(today),
                      child: const Text(
                        'Bugüne Dön',
                        style: TextStyle(
                          color: AppColors.accent,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  IconButton(
                    icon: const Icon(Icons.chevron_right_rounded),
                    onPressed: () => onDateChanged(
                      current.add(const Duration(days: 1)),
                    ),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    items.isEmpty
                        ? 'Bu gün için plan yok'
                        : '${items.length} program • $completedCount tamamlandı',
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: AppColors.muted,
                    ),
                  ),
                  if (items.isNotEmpty)
                    Text(
                      '%${(progress * 100).round()}',
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.accent,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 5,
                  backgroundColor: AppColors.border,
                  valueColor: const AlwaysStoppedAnimation(AppColors.accent),
                ),
              ),
            ],
          ),
        ),
        const Divider(height: 1, color: AppColors.border),
        Expanded(
          child: items.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.event_note_outlined,
                          size: 48,
                          color: AppColors.muted.withValues(alpha: 0.5),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          isPast
                              ? 'Bu tarihte kayıtlı bir plan bulunmuyor.'
                              : 'Bugün için henüz bir plan eklemedin.',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 14.5,
                            color: AppColors.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 90),
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final item = items[index];
                    return AgendaItemTile(
                      item: item,
                      onToggle: () => onToggleItem(item),
                      onTap: () => onEditItem(item),
                      onDelete: () => onDeleteItem(item.id!),
                    );
                  },
                ),
        ),
      ],
    );
  }
}