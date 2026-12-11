import 'package:flutter/material.dart';
import '../models/agenda_item.dart';
import 'agenda_helpers.dart';

class AgendaEditorSheet extends StatefulWidget {
  final DateTime initialDate;
  final PlanScope initialScope;
  final AgendaItem? existingItem;
  final Future<void> Function(AgendaItem item) onSave;
  final Future<void> Function(int id)? onDelete;

  const AgendaEditorSheet({
    super.key,
    required this.initialDate,
    required this.initialScope,
    this.existingItem,
    required this.onSave,
    this.onDelete,
  });

  @override
  State<AgendaEditorSheet> createState() => _AgendaEditorSheetState();
}

class _AgendaEditorSheetState extends State<AgendaEditorSheet> {
  late TextEditingController _titleController;
  late TextEditingController _noteController;
  late DateTime _selectedDate;
  late PlanScope _scope;
  late String _category;
  TimeOfDay? _selectedTime;
  bool _hasReminder = false;
  int _reminderBefore = 0;

  final List<String> _categories = ['Kişisel', 'İş', 'Sağlık', 'Eğitim'];

  @override
  void initState() {
    super.initState();
    final existing = widget.existingItem;
    _titleController = TextEditingController(text: existing?.title ?? '');
    _noteController = TextEditingController(text: existing?.note ?? '');
    _selectedDate = existing?.date ?? widget.initialDate;
    _scope = existing?.scope ?? widget.initialScope;
    _category = existing?.category ?? 'Kişisel';
    _hasReminder = existing?.hasReminder ?? false;
    _reminderBefore = existing?.reminderMinutesBefore ?? 0;

    if (existing?.timeText != null) {
      final parts = existing!.timeText!.split(':');
      if (parts.length == 2) {
        _selectedTime = TimeOfDay(
          hour: int.tryParse(parts[0]) ?? 9,
          minute: int.tryParse(parts[1]) ?? 0,
        );
      }
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  String? get _formattedTime {
    if (_selectedTime == null) return null;
    final h = _selectedTime!.hour.toString().padLeft(2, '0');
    final m = _selectedTime!.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime ?? const TimeOfDay(hour: 9, minute: 0),
    );
    if (picked != null) {
      setState(() => _selectedTime = picked);
    }
  }

  Future<void> _submit() async {
    final title = _titleController.text.trim();
    if (title.isEmpty) return;

    final item = AgendaItem(
      id: widget.existingItem?.id,
      title: title,
      note: _noteController.text.trim(),
      date: _selectedDate,
      timeText: _formattedTime,
      scope: _scope,
      category: _category,
      isCompleted: widget.existingItem?.isCompleted ?? false,
      hasReminder: _hasReminder && _selectedTime != null,
      reminderMinutesBefore: _reminderBefore,
    );

    await widget.onSave(item);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 16, 20, 20 + bottomInset),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  widget.existingItem == null ? 'Yeni Plan' : 'Planı Düzenle',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.ink,
                  ),
                ),
                if (widget.existingItem != null && widget.onDelete != null)
                  IconButton(
                    icon: const Icon(
                      Icons.delete_outline_rounded,
                      color: AppColors.danger,
                    ),
                    onPressed: () async {
                      await widget.onDelete!(widget.existingItem!.id!);
                      if (context.mounted) Navigator.pop(context);
                    },
                  ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _titleController,
              autofocus: widget.existingItem == null,
              decoration: InputDecoration(
                hintText: 'Ne planlıyorsun?',
                filled: true,
                fillColor: AppColors.background,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _noteController,
              maxLines: 2,
              decoration: InputDecoration(
                hintText: 'Kısa not (isteğe bağlı)',
                filled: true,
                fillColor: AppColors.background,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              'Kapsam',
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: AppColors.muted,
              ),
            ),
            const SizedBox(height: 6),
            SegmentedButton<PlanScope>(
              segments: const [
                ButtonSegment(value: PlanScope.daily, label: Text('Günlük')),
                ButtonSegment(value: PlanScope.weekly, label: Text('Haftalık')),
                ButtonSegment(value: PlanScope.monthly, label: Text('Aylık')),
              ],
              selected: {_scope},
              onSelectionChanged: (set) {
                setState(() => _scope = set.first);
              },
              style: ButtonStyle(
                backgroundColor: WidgetStateProperty.resolveWith((states) {
                  if (states.contains(WidgetState.selected)) {
                    return AppColors.accentSoft;
                  }
                  return AppColors.surface;
                }),
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              'Kategori',
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: AppColors.muted,
              ),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              children: _categories.map((cat) {
                final selected = cat == _category;
                return ChoiceChip(
                  label: Text(cat),
                  selected: selected,
                  onSelected: (_) => setState(() => _category = cat),
                  selectedColor: AppColors.accentSoft,
                  backgroundColor: AppColors.background,
                  side: BorderSide(
                    color: selected ? AppColors.accent : AppColors.border,
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _pickDate,
                    icon: const Icon(Icons.calendar_today_outlined, size: 17),
                    label: Text(formatFullDate(_selectedDate)),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.ink,
                      side: const BorderSide(color: AppColors.border),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                OutlinedButton.icon(
                  onPressed: _pickTime,
                  icon: const Icon(Icons.schedule_rounded, size: 17),
                  label: Text(_formattedTime ?? 'Saat Seç'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.ink,
                    side: const BorderSide(color: AppColors.border),
                    padding: const EdgeInsets.symmetric(
                      vertical: 12,
                      horizontal: 14,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Row(
                        children: [
                          Icon(
                            Icons.notifications_none_rounded,
                            size: 19,
                            color: AppColors.accent,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'Hatırlatma Bildirimi',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                      Switch(
                        value: _hasReminder,
                        activeThumbColor: AppColors.accent,
                        onChanged: (val) async {
                          if (val && _selectedTime == null) {
                            await _pickTime();
                            if (_selectedTime == null) return;
                          }
                          setState(() => _hasReminder = val);
                        },
                      ),
                    ],
                  ),
                  if (_hasReminder)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        children: [
                          const Text(
                            'Ne zaman:',
                            style: TextStyle(
                              fontSize: 12.5,
                              color: AppColors.muted,
                            ),
                          ),
                          const SizedBox(width: 8),
                          for (final mins in [0, 15, 30])
                            Padding(
                              padding: const EdgeInsets.only(right: 6),
                              child: ChoiceChip(
                                label: Text(
                                  mins == 0 ? 'Tam saatinde' : '$mins dk önce',
                                  style: const TextStyle(fontSize: 12),
                                ),
                                selected: _reminderBefore == mins,
                                onSelected: (_) =>
                                    setState(() => _reminderBefore = mins),
                              ),
                            ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.accent,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  widget.existingItem == null ? 'Kaydet' : 'Güncelle',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}