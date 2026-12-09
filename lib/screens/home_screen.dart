import 'dart:async';

import 'package:flutter/material.dart';

import '../core/services/activity_notifications.dart';
import '../core/services/entry_database.dart';
import '../features/doctor/activity_editor_dialog.dart';
import '../features/doctor/activity_details_dialog.dart';
import '../features/patient/activity_status_dialog.dart';
import '../models/entry.dart';
import '../widgets/app_sidebar.dart';
import '../widgets/month_calendar.dart';
import '../widgets/schedule_card.dart';
import 'section_pages.dart';

class MainShell extends StatefulWidget {
  final String patientId;
  final String patientName;
  final bool doctorPatientView;
  final List<Entry>? entries;
  final EntryDatabase? database;
  final ActivityNotifications? notifications;
  final VoidCallback? onSignOut;

  const MainShell({
    super.key,
    this.patientId = 'patient-x',
    this.patientName = 'Patient X',
    this.doctorPatientView = false,
    this.entries,
    this.database,
    this.notifications,
    this.onSignOut,
  });

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  final _homeKey = GlobalKey<_HomePageState>();
  final List<Entry> _entries = [];
  late final EntryDatabase _database =
      widget.database ?? EntryDatabase.instance;
  late final ActivityNotifications _notifications =
      widget.notifications ?? LocalActivityNotifications.instance;
  int _selectedSection = 0;
  bool _isLoadingEntries = true;
  String? _loadError;
  StreamSubscription<int>? _notificationTapSubscription;
  int? _pendingNotificationActivityId;

  @override
  void initState() {
    super.initState();
    if (widget.entries case final entries?) {
      _entries.addAll(entries);
      _isLoadingEntries = false;
    } else {
      _loadEntries();
    }
    _listenForNotificationTaps();
  }

  @override
  void dispose() {
    _notificationTapSubscription?.cancel();
    super.dispose();
  }

  Future<void> _listenForNotificationTaps() async {
    final notifications = _notifications;
    if (notifications is LocalActivityNotifications) {
      _notificationTapSubscription = notifications.activityNotificationTaps
          .listen(_openActivityFromNotification);
      if (notifications.enabled) {
        await notifications.initialize();
      }
      if (!mounted) return;
      final activityId = notifications.takePendingActivityId();
      if (activityId != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _openActivityFromNotification(activityId);
        });
      }
    }
  }

  void _openActivityFromNotification(int activityId) {
    if (!mounted) return;
    void openEntry() {
      Entry? entry;
      for (final candidate in _entries) {
        if (candidate.id == activityId) {
          entry = candidate;
          break;
        }
      }
      if (entry == null) return;
      _pendingNotificationActivityId = null;
      setState(() => _selectedSection = 0);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _homeKey.currentState?.selectDate(entry!.when);
        _showActivityDetails(entry!);
      });
    }

    if (_isLoadingEntries) {
      _pendingNotificationActivityId = activityId;
    } else {
      openEntry();
    }
  }

  Future<void> _loadEntries() async {
    try {
      final entries = await _database.getEntries(widget.patientId);
      if (!mounted) return;
      setState(() {
        _entries
          ..clear()
          ..addAll(entries);
        _isLoadingEntries = false;
        _loadError = null;
      });
      final pendingId = _pendingNotificationActivityId;
      if (pendingId != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _openActivityFromNotification(pendingId);
        });
      }
    } on Object catch (error) {
      if (!mounted) return;
      setState(() {
        _isLoadingEntries = false;
        _loadError = error.toString();
      });
    }
  }

  void _onSidebarSelect(int index) {
    _scaffoldKey.currentState?.closeDrawer();
    setState(() => _selectedSection = index);
  }

  Future<Entry?> _editActivity({Entry? entry, DateTime? date}) async {
    final result = await showDialog<Entry>(
      context: context,
      builder: (context) => ActivityEditorDialog(
        initialEntry: entry,
        defaultDate: date ?? DateTime.now(),
      ),
    );
    if (result == null || !mounted) return null;

    try {
      final savedEntry = widget.entries == null
          ? entry == null
                ? await _database.insertEntry(widget.patientId, result)
                : await _database.updateEntry(
                    widget.patientId,
                    result.copyWith(id: entry.id),
                  )
          : result.copyWith(id: entry?.id);
      final refreshedEntries = widget.entries == null
          ? await _database.getEntries(widget.patientId)
          : null;

      if (!mounted) return null;
      setState(() {
        if (refreshedEntries != null) {
          _entries
            ..clear()
            ..addAll(refreshedEntries);
        } else if (entry == null) {
          _entries.add(savedEntry);
        } else {
          final index = entry.id == null
              ? _entries.indexOf(entry)
              : _entries.indexWhere((item) => item.id == entry.id);
          if (index >= 0) _entries[index] = savedEntry;
        }
      });
      if (entry == null) {
        _homeKey.currentState?.selectDate(savedEntry.when, scrollToEnd: true);
      }
      try {
        final permissionGranted = entry == null
            ? await _notifications.activityAdded(savedEntry)
            : await _notifications.activityUpdated(entry, savedEntry);
        if (!permissionGranted && mounted) {
          _showNotificationPermissionMessage();
        }
      } on Object catch (error) {
        if (mounted) {
          _showMessage('Activity saved, but its notification failed: $error');
        }
      }
      return savedEntry;
    } on Object catch (error) {
      if (!mounted) return null;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Unable to save activity: $error')),
      );
      return null;
    }
  }

  Future<void> _showActivityDetails(
    Entry entry, {
    bool fromUpdates = false,
  }) async {
    final action = await showDialog<ActivityDetailsAction>(
      context: context,
      builder: (context) => ActivityDetailsDialog(
        entry: entry,
        doctorView: widget.doctorPatientView,
        backToUpdates: fromUpdates,
      ),
    );
    if (!mounted) return;
    switch (action) {
      case ActivityDetailsAction.edit:
        final updatedEntry = await _editActivity(entry: entry);
        if (!mounted) return;
        if (updatedEntry == null) {
          await _showActivityDetails(entry, fromUpdates: fromUpdates);
        } else if (fromUpdates) {
          Navigator.of(context).pop();
        }
      case ActivityDetailsAction.delete:
        final deleted = await _deleteActivity(entry);
        if (!mounted) return;
        if (!deleted) {
          await _showActivityDetails(entry, fromUpdates: fromUpdates);
        } else if (fromUpdates) {
          Navigator.of(context).pop();
        }
      case ActivityDetailsAction.reportUpdate:
        await _reportActivityStatus(entry);
      case null:
        break;
    }
  }

  Future<void> _reportActivityStatus(Entry entry) async {
    final result = await showDialog<ActivityStatusUpdate>(
      context: context,
      builder: (context) => ActivityStatusDialog(entry: entry),
    );
    if (result == null || !mounted) return;

    final updatedEntry = entry.copyWith(
      status: result.status,
      patientComment: result.comment,
    );
    try {
      final savedEntry = widget.entries == null
          ? await _database.updateEntry(widget.patientId, updatedEntry)
          : updatedEntry;
      final refreshedEntries = widget.entries == null
          ? await _database.getEntries(widget.patientId)
          : null;
      if (!mounted) return;
      setState(() {
        if (refreshedEntries != null) {
          _entries
            ..clear()
            ..addAll(refreshedEntries);
        } else {
          final index = _entries.indexOf(entry);
          if (index >= 0) _entries[index] = savedEntry;
        }
      });

      try {
        final permissionGranted = await _notifications.activityUpdated(
          entry,
          savedEntry,
        );
        if (!permissionGranted && mounted) {
          _showNotificationPermissionMessage();
        }
      } on Object catch (error) {
        if (mounted) {
          _showMessage('Status saved, but its notification failed: $error');
        }
      }
    } on Object catch (error) {
      if (mounted) _showMessage('Unable to update activity status: $error');
    }
  }

  Future<bool> _deleteActivity(Entry entry) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete activity?'),
        content: Text('Delete "${entry.title}" from this patient schedule?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (shouldDelete != true || !mounted) return false;

    try {
      if (widget.entries == null) {
        await _database.deleteEntry(widget.patientId, entry);
      }
      setState(() {
        _entries.removeWhere(
          (item) => entry.id != null ? item.id == entry.id : item == entry,
        );
      });
      try {
        await _notifications.activityDeleted(entry);
      } on Object catch (error) {
        if (mounted) {
          _showMessage('Activity deleted, but its notification failed: $error');
        }
      }
      return true;
    } on Object catch (error) {
      if (mounted) _showMessage('Unable to delete activity: $error');
      return false;
    }
  }

  void _showNotificationPermissionMessage() {
    _showMessage('Enable notifications to receive activity updates.');
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  void _showActivityUpdates() {
    final pastEntries =
        _entries
            .where(
              (entry) =>
                  entry.when.isBefore(DateTime.now()) ||
                  entry.status != EntryStatus.scheduled,
            )
            .toList()
          ..sort((a, b) => b.when.compareTo(a.when));

    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Past activity updates'),
        content: SizedBox(
          width: 460,
          height: 420,
          child: pastEntries.isEmpty
              ? const Center(child: Text('No past activities to review.'))
              : ScrollConfiguration(
                  behavior: ScrollConfiguration.of(context)
                      .copyWith(scrollbars: false),
                  child: ListView.separated(
                    key: const ValueKey('activity-updates-list'),
                    itemCount: pastEntries.length,
                    separatorBuilder: (context, index) =>
                        const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final entry = pastEntries[index];
                      return ListTile(
                        key: ValueKey('past-activity-${entry.id}'),
                        contentPadding: EdgeInsets.zero,
                        onTap: () =>
                            _showActivityDetails(entry, fromUpdates: true),
                        title: Text(entry.title),
                        subtitle: Text(
                          '${formatEntryDate(entry.when)} · ${entry.time}',
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Chip(
                              label: Text(entry.status.label),
                              backgroundColor: switch (entry.status) {
                                EntryStatus.missed => const Color(0xFFFFE4E4),
                                EntryStatus.issue => const Color(0xFFFFF1C2),
                                EntryStatus.completed => const Color(
                                  0xFFE2F1E5,
                                ),
                                EntryStatus.scheduled => const Color(
                                  0xFFE9E7EE,
                                ),
                              },
                              labelStyle: TextStyle(
                                color: entryStatusColor(entry.status),
                                fontWeight: FontWeight.w600,
                              ),
                              side: BorderSide.none,
                            ),
                            const Icon(Icons.chevron_right),
                          ],
                        ),
                      );
                    },
                  ),
                ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  List<Entry> get _sectionEntries {
    if (_selectedSection == 1) {
      return _entries
          .where((entry) => entry.type == EntryType.appointment)
          .toList();
    }
    if (_selectedSection == 2) {
      return _entries
          .where((entry) => entry.type == EntryType.medication)
          .toList();
    }
    return _entries;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 800;
        final sidebar = AppSidebar(
          selected: _selectedSection,
          onSelect: _onSidebarSelect,
        );

        return Scaffold(
          key: _scaffoldKey,
          drawer: wide ? null : Drawer(child: sidebar),
          body: SafeArea(
            child: Row(
              children: [
                if (wide) SizedBox(width: 240, child: sidebar),
                Expanded(
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 640),
                      child: Column(
                        children: [
                          _buildHeader(wide),
                          Expanded(
                            child: _isLoadingEntries
                                ? const Center(
                                    child: CircularProgressIndicator(),
                                  )
                                : _loadError != null
                                ? Center(
                                    child: Padding(
                                      padding: const EdgeInsets.all(24),
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const Text(
                                            'Unable to load activities.',
                                            style: TextStyle(
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          const SizedBox(height: 8),
                                          Text(_loadError!),
                                          TextButton(
                                            onPressed: () {
                                              setState(() {
                                                _isLoadingEntries = true;
                                                _loadError = null;
                                              });
                                              _loadEntries();
                                            },
                                            child: const Text('Retry'),
                                          ),
                                        ],
                                      ),
                                    ),
                                  )
                                : _buildSection(),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSection() {
    return switch (_selectedSection) {
      1 => AppointmentsPage(
        entries: _sectionEntries,
        onEntryTap: _showActivityDetails,
      ),
      2 => MedicationsPage(
        entries: _sectionEntries,
        doctorView: widget.doctorPatientView,
        // Doctors get the edit/delete dialog; patients go straight to
        // reporting how the dose went.
        onEntryTap: widget.doctorPatientView
            ? _showActivityDetails
            : _reportActivityStatus,
      ),
      _ => HomePage(
        key: _homeKey,
        entries: _sectionEntries,
        doctorView: widget.doctorPatientView,
        onEntryTap: _showActivityDetails,
      ),
    };
  }

  Widget _buildHeader(bool wide) {
    final onSubPage = _selectedSection != 0;
    final patientOnSubPage = !widget.doctorPatientView && onSubPage;
    final showLeadingControl = onSubPage || widget.doctorPatientView || !wide;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 12),
      child: Row(
        children: [
          if (showLeadingControl)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: IconButton(
                tooltip: patientOnSubPage
                    ? 'Open navigation'
                    : onSubPage
                    ? 'Back to home'
                    : widget.doctorPatientView
                    ? 'Back to patients'
                    : 'Open navigation',
                icon: Icon(
                  patientOnSubPage || (!onSubPage && !widget.doctorPatientView)
                      ? Icons.menu
                      : Icons.arrow_back,
                  color: onSubPage && !patientOnSubPage
                      ? const Color(0xFFE5566F)
                      : null,
                ),
                onPressed: patientOnSubPage
                    ? () => _scaffoldKey.currentState?.openDrawer()
                    : onSubPage
                    ? () => setState(() => _selectedSection = 0)
                    : widget.doctorPatientView
                    ? () => Navigator.of(context).maybePop()
                    : () => _scaffoldKey.currentState?.openDrawer(),
                visualDensity: VisualDensity.compact,
              ),
            ),
          // Expanded + ellipsis so long titles ("Appointments") never push
          // the patient name and account button off a narrow phone screen.
          Expanded(
            child: Text(
              widget.doctorPatientView && _selectedSection == 0
                  ? widget.patientName
                  : const [
                      'Home',
                      'Appointments',
                      'Medications',
                    ][_selectedSection],
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w600),
            ),
          ),
          if (widget.doctorPatientView) ...[
            IconButton(
              tooltip: 'Review activity updates',
              onPressed: _showActivityUpdates,
              icon: const Icon(Icons.fact_check_outlined),
            ),
            IconButton(
              tooltip: 'Add activity',
              onPressed: () =>
                  _editActivity(date: _homeKey.currentState?.selectedDate),
              icon: const Icon(Icons.add_circle_outline_rounded),
            ),
          ],
          if (!widget.doctorPatientView) ...[
            Text(
              widget.patientName,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),
            const SizedBox(width: 8),
            PopupMenuButton<String>(
              tooltip: 'Account options',
              onSelected: (_) => widget.onSignOut?.call(),
              itemBuilder: (context) => const [
                PopupMenuItem(value: 'signOut', child: Text('Sign out')),
              ],
              child: const CircleAvatar(
                radius: 14,
                backgroundColor: Color(0xFFE2E5E8),
                child: Icon(Icons.person, size: 18, color: Colors.black87),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class HomePage extends StatefulWidget {
  final List<Entry> entries;
  final bool doctorView;
  final ValueChanged<Entry>? onEntryTap;

  const HomePage({
    super.key,
    required this.entries,
    this.doctorView = false,
    this.onEntryTap,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _activitiesScrollController = ScrollController();
  DateTime _selectedDate = DateUtils.dateOnly(DateTime.now());
  late DateTime _visibleMonth = DateTime(
    _selectedDate.year,
    _selectedDate.month,
  );
  DateTime get selectedDate => _selectedDate;

  @override
  void dispose() {
    _activitiesScrollController.dispose();
    super.dispose();
  }

  void selectDate(DateTime date, {bool scrollToEnd = false}) {
    setState(() {
      _selectedDate = DateUtils.dateOnly(date);
      _visibleMonth = DateTime(date.year, date.month);
    });
    if (scrollToEnd) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_activitiesScrollController.hasClients) {
          _activitiesScrollController.jumpTo(
            _activitiesScrollController.position.maxScrollExtent,
          );
        }
      });
    }
  }

  List<Entry> _entriesOn(DateTime date) {
    final list =
        widget.entries
            .where((entry) => DateUtils.isSameDay(entry.when, date))
            .toList()
          ..sort((a, b) => a.when.compareTo(b.when));
    return list;
  }

  void _selectDate(DateTime date) {
    setState(() {
      _selectedDate = date;
    });
  }

  void _changeMonth(int delta) {
    setState(() {
      _visibleMonth = DateTime(_visibleMonth.year, _visibleMonth.month + delta);
    });
  }

  @override
  Widget build(BuildContext context) {
    final dayEntries = _entriesOn(_selectedDate);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 4, 0, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: MonthCalendar(
              visibleMonth: _visibleMonth,
              selectedDate: _selectedDate,
              hasEntries: (date) => _entriesOn(date).isNotEmpty,
              onSelect: _selectDate,
              onPrev: () => _changeMonth(-1),
              onNext: () => _changeMonth(1),
            ),
          ),
          const SizedBox(height: 8),
          if (dayEntries.isEmpty)
            const Padding(
              padding: EdgeInsets.fromLTRB(0, 32, 16, 32),
              child: Center(
                child: Text(
                  'Nothing scheduled for this day.',
                  style: TextStyle(color: Colors.black54),
                ),
              ),
            )
          else
            ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.sizeOf(context).height * 0.42,
              ),
              child: ScrollbarTheme(
                data: const ScrollbarThemeData(crossAxisMargin: 2),
                child: Scrollbar(
                  key: const ValueKey('day-activities-scrollbar'),
                  controller: _activitiesScrollController,
                  thumbVisibility: true,
                  scrollbarOrientation: ScrollbarOrientation.right,
                  child: ListView.builder(
                    key: const ValueKey('day-activities-list'),
                    controller: _activitiesScrollController,
                    shrinkWrap: true,
                    padding: const EdgeInsets.only(right: 16),
                    itemCount: dayEntries.length,
                    itemBuilder: (context, index) {
                      final entry = dayEntries[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: ScheduleCard(
                          title: entry.title,
                          subtitle: entry.time,
                          status: entry.status,
                          doctorView: widget.doctorView,
                          onTap: () => widget.onEntryTap?.call(entry),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
