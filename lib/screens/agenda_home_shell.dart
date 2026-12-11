import 'package:flutter/material.dart';
import '../models/agenda_item.dart';
import '../services/database_service.dart';
import '../services/notification_service.dart';
import '../widgets/agenda_editor_sheet.dart';
import '../widgets/agenda_helpers.dart';
import 'daily_screen.dart';
import 'monthly_screen.dart';
import 'weekly_screen.dart';

class AgendaHomeShell extends StatefulWidget {
  const AgendaHomeShell({super.key});

  @override
  State<AgendaHomeShell> createState() => _AgendaHomeShellState();
}

class _AgendaHomeShellState extends State<AgendaHomeShell> {
  int _tabIndex = 0;
  DateTime _selectedDate = DateTime.now();
  bool _isLoading = true;

  List<AgendaItem> _dailyItems = [];
  List<AgendaItem> _weekItems = [];
  List<AgendaItem> _monthItems = [];

  @override
  void initState() {
    super.initState();
    _refreshData();
  }

  DateTime _startOfWeek(DateTime d) {
    final clean = DateTime(d.year, d.month, d.day);
    return clean.subtract(Duration(days: clean.weekday - 1));
  }

  Future<void> _refreshData() async {
    final db = DatabaseService.instance;
    final monday = _startOfWeek(_selectedDate);
    final sunday = monday.add(const Duration(days: 6));

    final daily = await db.getItemsByDate(_selectedDate);
    final weekly = await db.getItemsByDateRange(monday, sunday);
    final monthly = await db.getItemsByMonth(
      _selectedDate.year,
      _selectedDate.month,
    );

    if (!mounted) return;
    setState(() {
      _dailyItems = daily;
      _weekItems = weekly;
      _monthItems = monthly;
      _isLoading = false;
    });
  }

  void _onDateChanged(DateTime newDate) {
    setState(() {
      _selectedDate = newDate;
    });
    _refreshData();
  }

  Future<void> _saveItem(AgendaItem item) async {
    final db = DatabaseService.instance;
    final notif = NotificationService.instance;

    if (item.id == null) {
      final newId = await db.insertItem(item);
      final saved = item.copyWith(id: newId);
      if (saved.hasReminder && !saved.isCompleted) {
        await notif.scheduleForItem(saved);
      }
    } else {
      await db.updateItem(item);
      await notif.cancelForItem(item.id!);
      if (item.hasReminder && !item.isCompleted) {
        await notif.scheduleForItem(item);
      }
    }

    await _refreshData();
  }

  Future<void> _toggleItem(AgendaItem item) async {
    final updated = item.copyWith(isCompleted: !item.isCompleted);
    await DatabaseService.instance.updateItem(updated);

    if (updated.id != null) {
      if (updated.isCompleted) {
        await NotificationService.instance.cancelForItem(updated.id!);
      } else if (updated.hasReminder) {
        await NotificationService.instance.scheduleForItem(updated);
      }
    }

    await _refreshData();
  }

  Future<void> _deleteItem(int id) async {
    await DatabaseService.instance.deleteItem(id);
    await NotificationService.instance.cancelForItem(id);
    await _refreshData();
  }

  void _openEditor({AgendaItem? existing}) {
    final defaultScope = _tabIndex == 0
        ? PlanScope.daily
        : _tabIndex == 1
            ? PlanScope.weekly
            : PlanScope.monthly;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => AgendaEditorSheet(
        initialDate: _selectedDate,
        initialScope: defaultScope,
        existingItem: existing,
        onSave: _saveItem,
        onDelete: _deleteItem,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: const Text(
          'Ajandam',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: AppColors.ink,
            letterSpacing: -0.3,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Bugüne Git',
            icon: const Icon(Icons.today_rounded, color: AppColors.accent),
            onPressed: () => _onDateChanged(DateTime.now()),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : IndexedStack(
              index: _tabIndex,
              children: [
                DailyScreen(
                  selectedDate: _selectedDate,
                  items: _dailyItems,
                  onDateChanged: _onDateChanged,
                  onToggleItem: _toggleItem,
                  onEditItem: (item) => _openEditor(existing: item),
                  onDeleteItem: _deleteItem,
                ),
                WeeklyScreen(
                  selectedDate: _selectedDate,
                  weekItems: _weekItems,
                  onDateChanged: _onDateChanged,
                  onToggleItem: _toggleItem,
                  onEditItem: (item) => _openEditor(existing: item),
                  onDeleteItem: _deleteItem,
                ),
                MonthlyScreen(
                  selectedDate: _selectedDate,
                  monthItems: _monthItems,
                  onDateChanged: _onDateChanged,
                  onToggleItem: _toggleItem,
                  onEditItem: (item) => _openEditor(existing: item),
                  onDeleteItem: _deleteItem,
                ),
              ],
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openEditor(),
        backgroundColor: AppColors.accent,
        foregroundColor: Colors.white,
        elevation: 2,
        child: const Icon(Icons.add_rounded, size: 28),
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: NavigationBar(
          selectedIndex: _tabIndex,
          onDestinationSelected: (i) => setState(() => _tabIndex = i),
          backgroundColor: AppColors.surface,
          indicatorColor: AppColors.accentSoft,
          height: 66,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.view_day_outlined),
              selectedIcon: Icon(Icons.view_day_rounded, color: AppColors.accent),
              label: 'Günlük',
            ),
            NavigationDestination(
              icon: Icon(Icons.view_week_outlined),
              selectedIcon: Icon(Icons.view_week_rounded, color: AppColors.accent),
              label: 'Haftalık',
            ),
            NavigationDestination(
              icon: Icon(Icons.calendar_month_outlined),
              selectedIcon: Icon(Icons.calendar_month_rounded, color: AppColors.accent),
              label: 'Aylık',
            ),
          ],
        ),
      ),
    );
  }
}