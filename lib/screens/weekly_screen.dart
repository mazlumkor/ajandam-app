import 'package:flutter/material.dart';
import '../models/agenda_item.dart';
import '../widgets/agenda_helpers.dart';
import '../widgets/agenda_item_tile.dart';

class WeeklyScreen extends StatelessWidget {
  final DateTime selectedDate;
  final List<AgendaItem> weekItems;
  final void Function(DateTime newDate) onDateChanged;
  final void Function(AgendaItem item) onToggleItem;
  final void Function(AgendaItem item) onEditItem;
  final void Function(int id) onDeleteItem;

  const WeeklyScreen({
    super.key,
    required this.selectedDate,
    required this.weekItems,
    required this.onDateChanged,
    required this.onToggleItem,
    required this.onEditItem,
    required this.onDeleteItem,
  });

  DateTime _startOfWeek(DateTime d) {
    final clean = DateTime(d.year, d.month, d.day);
    return clean.subtract(Duration(days: clean.weekday - 1));
  }

  @override
  Widget build(BuildContext context) {
    final monday = _startOfWeek(selectedDate);
    final sunday = monday.add(const Duration(days: 6));
    final weekDays = List.generate(7, (i) => monday.add(Duration(days: i)));

    final weeklyGoals =
        weekItems.where((e) => e.scope == PlanScope.weekly).toList();
    final dayItems = weekItems
        .where(
          (e) =>
              e.scope != PlanScope.weekly && isSameDay(e.date, selectedDate),
        )
        .toList();

    final rangeTitle =
        '${monday.day} ${turkishMonths[monday.month - 1].substring(0, 3)} - '
        '${sunday.day} ${turkishMonths[sunday.month - 1].substring(0, 3)}';

    return Column(
      children: [
        Container(
          color: AppColors.surface,
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.chevron_left_rounded),
                    onPressed: () => onDateChanged(
                      selectedDate.subtract(const Duration(days: 7)),
                    ),
                  ),
                  Column(
                    children: [
                      const Text(
                        'Haftalık Program',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.muted,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                        rangeTitle,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: AppColors.ink,
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(Icons.chevron_right_rounded),
                    onPressed: () => onDateChanged(
                      selectedDate.add(const Duration(days: 7)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: weekDays.map((day) {
                  final selected = isSameDay(day, selectedDate);
                  final hasPlans = weekItems.any(
                    (e) => e.scope != PlanScope.weekly && isSameDay(e.date, day),
                  );
                  return Expanded(
                    child: GestureDetector(
                      onTap: () => onDateChanged(day),
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 2),
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        decoration: BoxDecoration(
                          color: selected
                              ? AppColors.accent
                              : AppColors.background,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color:
                                selected ? AppColors.accent : AppColors.border,
                          ),
                        ),
                        child: Column(
                          children: [
                            Text(
                              turkishWeekdaysShort[day.weekday - 1],
                              style: TextStyle(
                                fontSize: 11,
                                color:
                                    selected ? Colors.white70 : AppColors.muted,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${day.day}',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: selected ? Colors.white : AppColors.ink,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Container(
                              width: 5,
                              height: 5,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: hasPlans
                                    ? (selected
                                        ? Colors.white
                                        : AppColors.accent)
                                    : Colors.transparent,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
        const Divider(height: 1, color: AppColors.border),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 90),
            children: [
              if (weeklyGoals.isNotEmpty) ...[
                const Text(
                  'Haftanın Hedefleri',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.muted,
                  ),
                ),
                const SizedBox(height: 8),
                ...weeklyGoals.map(
                  (item) => AgendaItemTile(
                    item: item,
                    onToggle: () => onToggleItem(item),
                    onTap: () => onEditItem(item),
                    onDelete: () => onDeleteItem(item.id!),
                  ),
                ),
                const SizedBox(height: 14),
              ],
              Text(
                formatFullDate(selectedDate),
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.muted,
                ),
              ),
              const SizedBox(height: 8),
              if (dayItems.isEmpty)
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: const Center(
                    child: Text(
                      'Seçili gün için plan eklenmemiş.',
                      style: TextStyle(color: AppColors.muted, fontSize: 13.5),
                    ),
                  ),
                )
              else
                ...dayItems.map(
                  (item) => AgendaItemTile(
                    item: item,
                    onToggle: () => onToggleItem(item),
                    onTap: () => onEditItem(item),
                    onDelete: () => onDeleteItem(item.id!),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}