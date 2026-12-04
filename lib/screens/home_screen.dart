import 'package:flutter/material.dart';

import '../data/sample_entries.dart';
import '../models/entry.dart';
import '../widgets/app_sidebar.dart';
import '../widgets/month_calendar.dart';
import '../widgets/schedule_card.dart';

const _segmentNames = ['Morning', 'Afternoon', 'Evening'];

class MainShell extends StatefulWidget {
  final String patientName;
  final bool doctorPatientView;
  final VoidCallback? onSignOut;

  const MainShell({
    super.key,
    this.patientName = 'Patient X',
    this.doctorPatientView = false,
    this.onSignOut,
  });

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  int _selectedSection = 0;

  void _onSidebarSelect(int i) {
    _scaffoldKey.currentState?.closeDrawer();
    setState(() => _selectedSection = i);
  }

  void _showAddActivityMessage() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Adding activities will be available soon.'),
      ),
    );
  }

  List<Entry> get _sectionEntries {
    if (_selectedSection == 1) {
      return sampleEntries
          .where((entry) => entry.type == EntryType.appointment)
          .toList();
    }
    if (_selectedSection == 2) {
      return sampleEntries
          .where((entry) => entry.type == EntryType.medication)
          .toList();
    }
    return sampleEntries;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Permanent sidebar on wide screens, drawer on phones.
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
                          Expanded(child: HomePage(entries: _sectionEntries)),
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

  Widget _buildHeader(bool wide) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 12),
      child: Row(
        children: [
          if (widget.doctorPatientView || !wide)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: IconButton(
                tooltip: widget.doctorPatientView
                    ? 'Back to patients'
                    : 'Open navigation',
                icon: Icon(
                  widget.doctorPatientView ? Icons.arrow_back : Icons.menu,
                ),
                onPressed: widget.doctorPatientView
                    ? () => Navigator.of(context).maybePop()
                    : () => _scaffoldKey.currentState?.openDrawer(),
                visualDensity: VisualDensity.compact,
              ),
            ),
          Text(
            widget.doctorPatientView && _selectedSection == 0
                ? widget.patientName
                : const [
                    'Home',
                    'Appointments',
                    'Medications',
                  ][_selectedSection],
            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w600),
          ),
          const Spacer(),
          if (widget.doctorPatientView)
            IconButton(
              tooltip: 'Add activity',
              onPressed: _showAddActivityMessage,
              icon: const Icon(Icons.add_circle_outline_rounded),
            ),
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
  const HomePage({super.key, required this.entries});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // Use DateTime.now() here if you want to start on today's date.
  DateTime _selectedDate = DateTime(2026, 11, 12);
  late DateTime _visibleMonth = DateTime(
    _selectedDate.year,
    _selectedDate.month,
  );
  int _segment = 0;

  List<Entry> _entriesOn(DateTime date) {
    final list =
        widget.entries.where((e) => DateUtils.isSameDay(e.when, date)).toList()
          ..sort((a, b) => a.when.compareTo(b.when));
    return list;
  }

  void _selectDate(DateTime date) {
    setState(() {
      _selectedDate = date;
      // If the current tab is empty for this date, jump to the first tab
      // that has something scheduled.
      final day = _entriesOn(date);
      if (!day.any((e) => e.segment == _segment)) {
        for (var s = 0; s < 3; s++) {
          if (day.any((e) => e.segment == s)) {
            _segment = s;
            break;
          }
        }
      }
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
    final shown = dayEntries.where((e) => e.segment == _segment).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MonthCalendar(
            visibleMonth: _visibleMonth,
            selectedDate: _selectedDate,
            hasEntries: (d) => _entriesOn(d).isNotEmpty,
            onSelect: _selectDate,
            onPrev: () => _changeMonth(-1),
            onNext: () => _changeMonth(1),
          ),
          const SizedBox(height: 8),
          _buildSegmentedControl(dayEntries),
          const SizedBox(height: 8),
          if (shown.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 32),
              child: Center(
                child: Text(
                  'Nothing scheduled this ${_segmentNames[_segment].toLowerCase()}.',
                  style: const TextStyle(color: Colors.black54),
                ),
              ),
            )
          else
            for (final e in shown)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: ScheduleCard(title: e.title, subtitle: e.time),
              ),
        ],
      ),
    );
  }

  Widget _buildSegmentedControl(List<Entry> dayEntries) {
    return Container(
      height: 40,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: const Color(0xFFEDEEF0),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          for (var i = 0; i < _segmentNames.length; i++)
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => setState(() => _segment = i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: _segment == i ? Colors.white : Colors.transparent,
                    borderRadius: BorderRadius.circular(17),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _segmentNames[i],
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      // Small dot = something is scheduled in this section.
                      if (dayEntries.any((e) => e.segment == i)) ...[
                        const SizedBox(width: 5),
                        Container(
                          width: 6,
                          height: 6,
                          decoration: const BoxDecoration(
                            color: Color(0xFF8E63E8),
                            shape: BoxShape.circle,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
