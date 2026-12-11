import 'package:flutter/material.dart';
import '../models/agenda_item.dart';
import '../widgets/agenda_helpers.dart';
import '../widgets/agenda_item_tile.dart';

class MonthlyScreen extends StatelessWidget {
  final DateTime selectedDate;
  final List<AgendaItem> monthItems;
  final void Function(DateTime newDate) onDateChanged;
  final void Function(AgendaItem item) onToggleItem;
  final void Function(AgendaItem item) onEditItem;
  final void Function(int id) onDeleteItem;

  const MonthlyScreen({
    super.key,
    required this.selectedDate,
    required this.monthItems,
    required this.onDateChanged,
    required this.onToggleItem,
    required this.onEditItem,
    required this.onDeleteItem,
  });

  @override
  Widget build(BuildContext context) {
    final firstDay = DateTime(selectedDate.year, selectedDate.month, 1);
    final daysInMonth =
        DateTime(selectedDate.year, selectedDate.month + 1, 0).day;
    final leadingEmpty = firstDay.weekday - 1; // Pazartesi = 0
    final totalCells = leadingEmpty + daysInMonth;

    final monthlyGoals =
        monthItems.where((e) => e.scope == PlanScope.monthly).toList();
    final selectedDayItems = monthItems
        .where(
          (e) =>
              e.scope != PlanScope.monthly && isSameDay(e.date, selectedDate),
        )
        .toList();

    final completedTotal = monthItems.where((e) => e.isCompleted).length;

    return ListView(
      padding: const EdgeInsets.only(bottom: 90),
      children: [
        Container(
          color: AppColors.surface,
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.chevron_left_rounded),
                    onPressed: () {
                      final prevMonth = DateTime(
                        selectedDate.year,
                        selectedDate.month - 1,
                        1,
                      );
                      onDateChanged(prevMonth);
                    },
                  ),
                  Column(
                    children: [
                      Text(
                        formatMonthYear(selectedDate),
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: AppColors.ink,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${monthItems.length} kayıt • $completedTotal tamamlandı',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.muted,
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(Icons.chevron_right_rounded),
                    onPressed: () {
                      final nextMonth = DateTime(
                        selectedDate.year,
                        selectedDate.month + 1,
                        1,
                      );
                      onDateChanged(nextMonth);
                    },
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: turkishWeekdaysShort
                    .map(
                      (label) => Expanded(
                        child: Center(
                          child: Text(
                            label,
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: AppColors.muted,
                            ),
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 8),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: totalCells,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 7,
                  mainAxisSpacing: 6,
                  crossAxisSpacing: 4,
                  childAspectRatio: 1,
                ),
                itemBuilder: (context, index) {
                  if (index < leadingEmpty) {
                    return const SizedBox.shrink();
                  }

                  final dayNum = index - leadingEmpty + 1;
                  final cellDate = DateTime(
                    selectedDate.year,
                    selectedDate.month,
                    dayNum,
                  );
                  final isSelected = isSameDay(cellDate, selectedDate);
                  final isToday = isSameDay(cellDate, DateTime.now());

                  final dayRecords = monthItems
                      .where(
                        (e) =>
                            e.scope != PlanScope.monthly &&
                            isSameDay(e.date, cellDate),
                      )
                      .toList();

                  Color? dotColor;
                  if (dayRecords.isNotEmpty) {
                    final allDone = dayRecords.every((e) => e.isCompleted);
                    dotColor =
                        allDone ? AppColors.accent : const Color(0xFFB45309);
                  }

                  return GestureDetector(
                    onTap: () => onDateChanged(cellDate),
                    child: Container(
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.accent
                            : isToday
                                ? AppColors.accentSoft
                                : Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                        border: isToday && !isSelected
                            ? Border.all(color: AppColors.accent, width: 1)
                            : null,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            '$dayNum',
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: isSelected || isToday
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: isSelected ? Colors.white : AppColors.ink,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Container(
                            width: 5,
                            height: 5,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: dotColor == null
                                  ? Colors.transparent
                                  : (isSelected ? Colors.white : dotColor),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
        const Divider(height: 1, color: AppColors.border),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (monthlyGoals.isNotEmpty) ...[
                const Text(
                  'Aylık Hedefler',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.muted,
                  ),
                ),
                const SizedBox(height: 8),
                ...monthlyGoals.map(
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
                '${formatFullDate(selectedDate)} Kayıtları',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.muted,
                ),
              ),
              const SizedBox(height: 8),
              if (selectedDayItems.isEmpty)
                Container(
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: const Center(
                    child: Text(
                      'Bu tarihte kayıtlı plan bulunmuyor.',
                      style: TextStyle(color: AppColors.muted, fontSize: 13.5),
                    ),
                  ),
                )
              else
                ...selectedDayItems.map(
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