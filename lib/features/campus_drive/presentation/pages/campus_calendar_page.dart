import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../../../core/constants/app_routes.dart';
import '../../../../core/utils/app_constants.dart';
import '../../../../shared/widgets/common/empty_state_widget.dart';
import '../../../../shared/widgets/common/no_internet_widget.dart';
import '../../../../shared/widgets/common/top_snackbar.dart';
import '../../bloc/campus_drive_bloc.dart';
import '../../bloc/campus_drive_event.dart';
import '../../bloc/campus_drive_state.dart';
import '../../models/campus_drive.dart';

class CampusCalendarPage extends StatefulWidget {
  const CampusCalendarPage({super.key});

  @override
  State<CampusCalendarPage> createState() => _CampusCalendarPageState();
}

class _CampusCalendarPageState extends State<CampusCalendarPage> {
  late DateTime _focusedDay;
  late DateTime _selectedDay;
  CalendarFormat _calendarFormat = CalendarFormat.month;

  @override
  void initState() {
    super.initState();
    _focusedDay = _normalizeDate(DateTime.now());
    _selectedDay = _focusedDay;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<CampusDriveBloc>().add(const LoadCalendarDrivesEvent());
    });
  }

  DateTime _normalizeDate(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  DateTime? _parseDriveDate(CampusDrive drive) {
    final possibleDates = [
      drive.assignedDate,
      drive.startDate,
      drive.endDate,
    ];

    for (final rawDate in possibleDates) {
      if (rawDate == null || rawDate.isEmpty) continue;
      final parsed = DateTime.tryParse(rawDate);
      if (parsed != null) {
        return _normalizeDate(parsed);
      }
    }
    return null;
  }

  Map<DateTime, List<CampusDrive>> _groupDrivesByDate(List<CampusDrive> drives) {
    final map = <DateTime, List<CampusDrive>>{};
    for (final drive in drives) {
      final date = _parseDriveDate(drive);
      if (date == null) continue;
      map.putIfAbsent(date, () => <CampusDrive>[]).add(drive);
    }
    return map;
  }

  List<CampusDrive> _eventsForDay(
    DateTime day,
    Map<DateTime, List<CampusDrive>> groupedDrives,
  ) {
    return groupedDrives[_normalizeDate(day)] ?? const <CampusDrive>[];
  }

  String _formatReadableDate(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  String _formatDriveDate(CampusDrive drive) {
    final date = _parseDriveDate(drive);
    if (date == null) return 'Date not available';
    return _formatReadableDate(date);
  }

  String _driveLocation(CampusDrive drive) {
    if (drive.city.trim().isNotEmpty) return drive.city.trim();
    if (drive.venue.trim().isNotEmpty) return drive.venue.trim();
    return 'Location not available';
  }

  Future<void> _refreshCalendar() async {
    context.read<CampusDriveBloc>().add(const LoadCalendarDrivesEvent());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppConstants.backgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: AppConstants.textPrimaryColor,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'Campus Calendar',
          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
        ),
      ),
      body: BlocConsumer<CampusDriveBloc, CampusDriveState>(
        listener: (context, state) {
          if (state.errorMessage != null &&
              state.errorMessage!.isNotEmpty &&
              !state.isCalendarDrivesLoading) {
            TopSnackBar.showError(context, message: state.errorMessage!);
          }
        },
        builder: (context, state) {
          final groupedDrives = _groupDrivesByDate(state.calendarDrives);
          final selectedDayDrives = _eventsForDay(_selectedDay, groupedDrives);

          if (state.isCalendarDrivesLoading && state.calendarDrives.isEmpty) {
            return const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(
                  AppConstants.secondaryColor,
                ),
              ),
            );
          }

          if (state.status == CampusDriveStatus.failure &&
              state.calendarDrives.isEmpty) {
            return NoInternetWidget(
              message: state.errorMessage ?? 'Unable to load calendar drives.',
              onRefresh: () {
                context.read<CampusDriveBloc>().add(
                  const LoadCalendarDrivesEvent(),
                );
              },
            );
          }

          return RefreshIndicator(
            color: AppConstants.secondaryColor,
            onRefresh: _refreshCalendar,
            child: ListView(
              padding: const EdgeInsets.all(AppConstants.defaultPadding),
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(
                      AppConstants.largeBorderRadius,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppConstants.primaryColor.withValues(alpha: 0.08),
                        blurRadius: 24,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: TableCalendar<CampusDrive>(
                    firstDay: DateTime.utc(2020, 1, 1),
                    lastDay: DateTime.utc(2035, 12, 31),
                    focusedDay: _focusedDay,
                    calendarFormat: _calendarFormat,
                    eventLoader: (day) => _eventsForDay(day, groupedDrives),
                    selectedDayPredicate: (day) =>
                        isSameDay(_selectedDay, day),
                    headerStyle: const HeaderStyle(
                      titleCentered: true,
                      formatButtonVisible: false,
                      titleTextStyle: TextStyle(
                        color: AppConstants.textPrimaryColor,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                      leftChevronIcon: Icon(
                        Icons.chevron_left,
                        color: AppConstants.primaryColor,
                      ),
                      rightChevronIcon: Icon(
                        Icons.chevron_right,
                        color: AppConstants.primaryColor,
                      ),
                    ),
                    daysOfWeekStyle: const DaysOfWeekStyle(
                      weekdayStyle: TextStyle(
                        color: AppConstants.textSecondaryColor,
                        fontWeight: FontWeight.w600,
                      ),
                      weekendStyle: TextStyle(
                        color: AppConstants.textSecondaryColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    calendarStyle: CalendarStyle(
                      outsideDaysVisible: false,
                      todayDecoration: BoxDecoration(
                        color: AppConstants.secondaryColor.withValues(alpha: 0.18),
                        shape: BoxShape.circle,
                      ),
                      selectedDecoration: const BoxDecoration(
                        color: AppConstants.primaryColor,
                        shape: BoxShape.circle,
                      ),
                      markerDecoration: const BoxDecoration(
                        color: AppConstants.secondaryColor,
                        shape: BoxShape.circle,
                      ),
                      markersMaxCount: 3,
                      selectedTextStyle: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                      todayTextStyle: const TextStyle(
                        color: AppConstants.primaryColor,
                        fontWeight: FontWeight.w700,
                      ),
                      defaultTextStyle: const TextStyle(
                        color: AppConstants.textPrimaryColor,
                        fontWeight: FontWeight.w500,
                      ),
                      weekendTextStyle: const TextStyle(
                        color: AppConstants.textPrimaryColor,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    onDaySelected: (selectedDay, focusedDay) {
                      setState(() {
                        _selectedDay = _normalizeDate(selectedDay);
                        _focusedDay = _normalizeDate(focusedDay);
                      });
                    },
                    onPageChanged: (focusedDay) {
                      _focusedDay = _normalizeDate(focusedDay);
                    },
                    onFormatChanged: (format) {
                      if (_calendarFormat == format) return;
                      setState(() {
                        _calendarFormat = format;
                      });
                    },
                    calendarBuilders: CalendarBuilders(
                      defaultBuilder: (context, day, focusedDay) {
                        final hasEvents =
                            _eventsForDay(day, groupedDrives).isNotEmpty;
                        if (!hasEvents) return null;
                        return _CalendarDayCell(
                          day: day.day.toString(),
                          isSelected: false,
                          isToday: isSameDay(day, DateTime.now()),
                          isHighlighted: true,
                        );
                      },
                      todayBuilder: (context, day, focusedDay) {
                        final hasEvents =
                            _eventsForDay(day, groupedDrives).isNotEmpty;
                        return _CalendarDayCell(
                          day: day.day.toString(),
                          isSelected: false,
                          isToday: true,
                          isHighlighted: hasEvents,
                        );
                      },
                      selectedBuilder: (context, day, focusedDay) {
                        final hasEvents =
                            _eventsForDay(day, groupedDrives).isNotEmpty;
                        return _CalendarDayCell(
                          day: day.day.toString(),
                          isSelected: true,
                          isToday: isSameDay(day, DateTime.now()),
                          isHighlighted: hasEvents,
                        );
                      },
                      markerBuilder: (context, day, events) {
                        if (events.isEmpty) return const SizedBox.shrink();
                        return Positioned(
                          bottom: 7,
                          child: Container(
                            width: 6,
                            height: 6,
                            decoration: const BoxDecoration(
                              color: AppConstants.secondaryColor,
                              shape: BoxShape.circle,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                const SizedBox(height: AppConstants.largePadding),
                Row(
                  children: [
                    const Icon(
                      Icons.event_note_rounded,
                      color: AppConstants.primaryColor,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Drives on ${_formatReadableDate(_selectedDay)}',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: AppConstants.textPrimaryColor,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (selectedDayDrives.isEmpty)
                  const EmptyStateWidget(
                    icon: Icons.event_busy_outlined,
                    title: 'No campus drives',
                    subtitle: 'There are no campus drives scheduled for this date.',
                  )
                else
                  ...selectedDayDrives.map(
                    (drive) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _DriveEventCard(
                        drive: drive,
                        dateLabel: _formatDriveDate(drive),
                        locationLabel: _driveLocation(drive),
                        onApply: () {
                          context.push(
                            AppRoutes.campusDriveDetailsWithId(
                              drive.id.toString(),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _CalendarDayCell extends StatelessWidget {
  final String day;
  final bool isSelected;
  final bool isToday;
  final bool isHighlighted;

  const _CalendarDayCell({
    required this.day,
    required this.isSelected,
    required this.isToday,
    required this.isHighlighted,
  });

  @override
  Widget build(BuildContext context) {
    Color backgroundColor = Colors.transparent;
    Color borderColor = Colors.transparent;
    Color textColor = AppConstants.textPrimaryColor;

    if (isSelected) {
      backgroundColor = AppConstants.primaryColor;
      textColor = Colors.white;
    } else if (isHighlighted) {
      backgroundColor = AppConstants.secondaryColor.withValues(alpha: 0.15);
      borderColor = AppConstants.secondaryColor.withValues(alpha: 0.35);
      textColor = AppConstants.secondaryColor;
    } else if (isToday) {
      backgroundColor = AppConstants.primaryColor.withValues(alpha: 0.08);
      textColor = AppConstants.primaryColor;
    }

    return Center(
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: backgroundColor,
          shape: BoxShape.circle,
          border: Border.all(color: borderColor),
        ),
        alignment: Alignment.center,
        child: Text(
          day,
          style: TextStyle(
            color: textColor,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _DriveEventCard extends StatelessWidget {
  final CampusDrive drive;
  final String locationLabel;
  final String dateLabel;
  final VoidCallback onApply;

  const _DriveEventCard({
    required this.drive,
    required this.locationLabel,
    required this.dateLabel,
    required this.onApply,
  });

  _DriveStatusBadgeData _statusData() {
    final normalizedStatus = drive.status.trim().toLowerCase();
    final today = DateTime.now();
    final normalizedToday = DateTime(today.year, today.month, today.day);

    DateTime? driveDate;
    final rawDate =
        drive.assignedDate != null && drive.assignedDate!.isNotEmpty
            ? drive.assignedDate!
            : drive.startDate;
    if (rawDate.isNotEmpty) {
      final parsed = DateTime.tryParse(rawDate);
      if (parsed != null) {
        driveDate = DateTime(parsed.year, parsed.month, parsed.day);
      }
    }

    if (normalizedStatus == 'live') {
      return const _DriveStatusBadgeData(
        label: 'Live',
        backgroundColor: Color(0xFFE7F6DB),
        textColor: AppConstants.secondaryColor,
      );
    }

    if (normalizedStatus == 'upcoming' ||
        (driveDate != null && driveDate.isAfter(normalizedToday))) {
      return const _DriveStatusBadgeData(
        label: 'Upcoming',
        backgroundColor: Color(0xFFE4F1FB),
        textColor: AppConstants.primaryColor,
      );
    }

    return const _DriveStatusBadgeData(
      label: 'Scheduled',
      backgroundColor: Color(0xFFF2F4F7),
      textColor: AppConstants.textSecondaryColor,
    );
  }

  @override
  Widget build(BuildContext context) {
    final statusData = _statusData();

    return Container(
      padding: const EdgeInsets.all(AppConstants.defaultPadding),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppConstants.largeBorderRadius),
        border: Border.all(color: AppConstants.borderColor),
        boxShadow: [
          BoxShadow(
            color: AppConstants.primaryColor.withValues(alpha: 0.06),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppConstants.secondaryColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.calendar_month_rounded,
                  color: AppConstants.secondaryColor,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            drive.title,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: AppConstants.textPrimaryColor,
                            ),
                          ),
                          if (drive.organizer.trim().isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(
                              drive.organizer,
                              style: const TextStyle(
                                fontSize: 13,
                                color: AppConstants.textSecondaryColor,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: statusData.backgroundColor,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        statusData.label,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: statusData.textColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _DriveMetaRow(
            icon: Icons.location_on_outlined,
            text: locationLabel,
          ),
          const SizedBox(height: 8),
          _DriveMetaRow(
            icon: Icons.event_outlined,
            text: dateLabel,
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: onApply,
              style: ElevatedButton.styleFrom(
                elevation: 0,
                backgroundColor: AppConstants.primaryColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppConstants.borderRadius),
                ),
              ),
              child: const Text(
                'Apply',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DriveStatusBadgeData {
  final String label;
  final Color backgroundColor;
  final Color textColor;

  const _DriveStatusBadgeData({
    required this.label,
    required this.backgroundColor,
    required this.textColor,
  });
}

class _DriveMetaRow extends StatelessWidget {
  final IconData icon;
  final String text;

  const _DriveMetaRow({
    required this.icon,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppConstants.textSecondaryColor),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 14,
              color: AppConstants.textSecondaryColor,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}
