import 'package:flutter/material.dart';

import '../models/entry.dart';

class ScheduleCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final EntryStatus status;
  final bool doctorView;
  final VoidCallback? onTap;

  const ScheduleCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.status,
    this.doctorView = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final backgroundColor = switch (status) {
      EntryStatus.missed => const Color(0xFFFFE4E4),
      EntryStatus.issue => const Color(0xFFFFF1C2),
      EntryStatus.completed => const Color(0xFFE2F1E5),
      _ => const Color(0xFFEDEEF0),
    };
    final showStatus =
        status == EntryStatus.missed ||
        status == EntryStatus.issue ||
        status == EntryStatus.completed;
    return Material(
      color: backgroundColor,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: SizedBox(
          height: 68,
          child: Row(
            children: [
              const SizedBox(width: 14),
              const CircleAvatar(
                radius: 17,
                backgroundColor: Color(0xFFE2E5E8),
                child: Icon(Icons.event_note_outlined, size: 18),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              if (showStatus)
                Padding(
                  padding: const EdgeInsets.only(right: 10),
                  child: Chip(
                    label: Text(status.label),
                    backgroundColor: Colors.white.withValues(alpha: 0.75),
                    labelStyle: TextStyle(
                      color: switch (status) {
                        EntryStatus.missed => const Color(0xFFB3261E),
                        EntryStatus.issue => const Color(0xFF805900),
                        EntryStatus.completed => const Color(0xFF256B36),
                        EntryStatus.scheduled => Colors.blueGrey,
                      },
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                    side: BorderSide.none,
                    visualDensity: VisualDensity.compact,
                    padding: EdgeInsets.zero,
                  ),
                ),
              if (onTap != null)
                const Padding(
                  padding: EdgeInsets.only(right: 14),
                  child: Icon(Icons.chevron_right, size: 22),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
