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
      drive.endDate,
      drive.startDate,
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

  bool _isDriveExpired(CampusDrive drive) {
    final today = _normalizeDate(DateTime.now());
    final driveDate = _parseDriveDate(drive);
    final status = drive.status.trim().toLowerCase();

    if (status.contains('closed') || status.contains('expired')) {
      return true;
    }

    if (driveDate != null && driveDate.isBefore(today)) {
      return true;
    }

    return false;
  }

  Map<DateTime, List<CampusDrive>> _groupDrivesByDate(
      List<CampusDrive> drives,
      ) {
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
    return groupedDrives[_normalizeDate(day)] ?? const [];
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
    if (drive.city.trim().isNotEmpty) {
      return drive.city.trim();
    }

    if (drive.venue.trim().isNotEmpty) {
      return drive.venue.trim();
    }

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
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 18,
          ),
        ),
      ),
      body: BlocConsumer<CampusDriveBloc, CampusDriveState>(
        listener: (context, state) {
          if (state.errorMessage != null &&
              state.errorMessage!.isNotEmpty &&
              !state.isCalendarDrivesLoading) {
            TopSnackBar.showError(
              context,
              message: state.errorMessage!,
            );
          }
        },
        builder: (context, state) {
          final groupedDrives = _groupDrivesByDate(state.calendarDrives);
          final selectedDayDrives = _eventsForDay(
            _selectedDay,
            groupedDrives,
          );

          if (state.isCalendarDrivesLoading &&
              state.calendarDrives.isEmpty) {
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
              message:
              state.errorMessage ??
                  'Unable to load calendar drives.',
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
              padding: const EdgeInsets.all(
                AppConstants.defaultPadding,
              ),
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(
                      AppConstants.largeBorderRadius,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppConstants.primaryColor.withOpacity(0.08),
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
                    eventLoader: (day) =>
                        _eventsForDay(day, groupedDrives),
                    selectedDayPredicate: (day) =>
                        isSameDay(_selectedDay, day),
                    headerStyle: const HeaderStyle(
                      titleCentered: true,
                      formatButtonVisible: false,
                    ),
                    calendarStyle: const CalendarStyle(
                      outsideDaysVisible: false,
                    ),
                    calendarBuilders: CalendarBuilders(
                      defaultBuilder: (context, day, focusedDay) {
                        final events = _eventsForDay(day, groupedDrives);

                        if (events.isEmpty) return null;

                        final hasExpired = events.any(
                              (e) => _isDriveExpired(e),
                        );

                        return _CalendarDayCell(
                          day: day.day.toString(),
                          isSelected: false,
                          isToday: false,
                          isExpired: hasExpired,
                        );
                      },
                      todayBuilder: (context, day, focusedDay) {
                        final events = _eventsForDay(day, groupedDrives);

                        final hasExpired = events.any(
                              (e) => _isDriveExpired(e),
                        );

                        return _CalendarDayCell(
                          day: day.day.toString(),
                          isSelected: false,
                          isToday: true,
                          isExpired: hasExpired,
                        );
                      },
                      selectedBuilder: (context, day, focusedDay) {
                        final events = _eventsForDay(day, groupedDrives);

                        final hasExpired = events.any(
                              (e) => _isDriveExpired(e),
                        );

                        return _CalendarDayCell(
                          day: day.day.toString(),
                          isSelected: true,
                          isToday: false,
                          isExpired: hasExpired,
                        );
                      },
                      outsideBuilder: (context, day, focusedDay) => const SizedBox.shrink(),
                    ),
                    onDaySelected: (selectedDay, focusedDay) {
                      setState(() {
                        _selectedDay = _normalizeDate(selectedDay);
                        _focusedDay = _normalizeDate(focusedDay);
                      });
                    },
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'Drives on ${_formatReadableDate(_selectedDay)}',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),
                if (selectedDayDrives.isEmpty)
                  const EmptyStateWidget(
                    icon: Icons.event_busy_outlined,
                    title: 'No campus drives',
                    subtitle:
                    'There are no campus drives scheduled for this date.',
                  )
                else
                  ...selectedDayDrives.map(
                        (drive) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _DriveEventCard(
                        drive: drive,
                        dateLabel: _formatDriveDate(drive),
                        locationLabel: _driveLocation(drive),
                        isExpired: _isDriveExpired(drive),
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
  final bool isExpired;

  const _CalendarDayCell({
    required this.day,
    required this.isSelected,
    required this.isToday,
    required this.isExpired,
  });

  @override
  Widget build(BuildContext context) {
    Color bg = Colors.transparent;
    Color text = AppConstants.textPrimaryColor;

    if (isSelected) {
      bg = AppConstants.primaryColor;
      text = Colors.white;
    } else if (isExpired) {
      bg = Colors.red.withOpacity(0.15);
      text = Colors.red;
    } else {
      bg = AppConstants.secondaryColor.withOpacity(0.15);
      text = AppConstants.secondaryColor;
    }

    return Center(
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: bg,
          shape: BoxShape.circle,
        ),
        alignment: Alignment.center,
        child: Text(
          day,
          style: TextStyle(
            color: text,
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
  final bool isExpired;
  final VoidCallback onApply;

  const _DriveEventCard({
    required this.drive,
    required this.locationLabel,
    required this.dateLabel,
    required this.isExpired,
    required this.onApply,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppConstants.defaultPadding),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(
          AppConstants.largeBorderRadius,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            drive.title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(locationLabel),
          const SizedBox(height: 8),
          Text(dateLabel),
          if (isExpired) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: AppConstants.primaryColor.withOpacity(0.05),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  Column(
                    children: [
                      const Text(
                        'Applied',
                        style: TextStyle(fontSize: 12, color: Colors.grey, fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${drive.totalApplications ?? 0}',
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  Container(
                    height: 30,
                    width: 1,
                    color: Colors.grey.withOpacity(0.3),
                  ),
                  Column(
                    children: [
                      const Text(
                        'Selected',
                        style: TextStyle(fontSize: 12, color: Colors.grey, fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${drive.totalSelected ?? 0}',
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.green),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: isExpired ? null : onApply,
              style: ElevatedButton.styleFrom(
                backgroundColor:
                isExpired
                    ? Colors.grey
                    : AppConstants.primaryColor,
              ),
              child: Text(
                isExpired ? 'Expired' : 'Apply',
              ),
            ),
          ),
        ],
      ),
    );
  }
}