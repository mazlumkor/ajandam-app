import 'package:flutter/material.dart';
import '../models/agenda_item.dart';
import 'agenda_helpers.dart';

class AgendaItemTile extends StatelessWidget {
  final AgendaItem item;
  final VoidCallback onToggle;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const AgendaItemTile({
    super.key,
    required this.item,
    required this.onToggle,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final catColor = categoryColor(item.category);

    return Dismissible(
      key: ValueKey('agenda_${item.id}_${item.title}'),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDelete(),
      background: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 20),
        alignment: Alignment.centerRight,
        decoration: BoxDecoration(
          color: AppColors.danger.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(14),
        ),
        child: const Icon(
          Icons.delete_outline_rounded,
          color: AppColors.danger,
        ),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: item.isCompleted
                ? AppColors.border.withValues(alpha: 0.7)
                : AppColors.border,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GestureDetector(
                  onTap: onToggle,
                  behavior: HitTestBehavior.opaque,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 2, right: 12),
                    child: Container(
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: item.isCompleted
                            ? AppColors.accent
                            : Colors.transparent,
                        border: Border.all(
                          color: item.isCompleted
                              ? AppColors.accent
                              : AppColors.muted.withValues(alpha: 0.6),
                          width: 1.7,
                        ),
                      ),
                      child: item.isCompleted
                          ? const Icon(
                              Icons.check_rounded,
                              size: 14,
                              color: Colors.white,
                            )
                          : null,
                    ),
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.title,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: item.isCompleted
                              ? AppColors.muted
                              : AppColors.ink,
                          decoration: item.isCompleted
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                      ),
                      if (item.note.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          item.note,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13,
                            color: AppColors.muted.withValues(
                              alpha: item.isCompleted ? 0.6 : 0.95,
                            ),
                            height: 1.35,
                          ),
                        ),
                      ],
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Container(
                            width: 7,
                            height: 7,
                            decoration: BoxDecoration(
                              color: catColor,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            item.category,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.muted,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          if (item.timeText != null) ...[
                            const SizedBox(width: 12),
                            Icon(
                              Icons.schedule_rounded,
                              size: 13,
                              color: item.hasReminder
                                  ? AppColors.accent
                                  : AppColors.muted,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              item.timeText!,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: item.hasReminder
                                    ? AppColors.accent
                                    : AppColors.muted,
                              ),
                            ),
                          ],
                          if (item.hasReminder) ...[
                            const SizedBox(width: 8),
                            const Icon(
                              Icons.notifications_active_outlined,
                              size: 13,
                              color: AppColors.accent,
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}