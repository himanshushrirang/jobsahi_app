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

  DateTime? _findNextDriveDate(Map<DateTime, List<CampusDrive>> groupedDrives) {
    final driveDates = groupedDrives.keys.toList()..sort();
    for (final date in driveDates) {
      if (date.isAfter(_selectedDay)) {
        final liveDrives = groupedDrives[date]?.where((d) => !_isDriveExpired(d)).toList() ?? [];
        if (liveDrives.isNotEmpty) {
          return date;
        }
      }
    }
    return null;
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
                if (selectedDayDrives.isEmpty) ...[
                  const EmptyStateWidget(
                    icon: Icons.event_busy_outlined,
                    title: 'No campus drives',
                    subtitle:
                    'There are no campus drives scheduled for this date.',
                  ),
                  Builder(
                    builder: (context) {
                      final nextDate = _findNextDriveDate(groupedDrives);
                      if (nextDate != null) {
                        return Padding(
                          padding: const EdgeInsets.only(top: 8, bottom: 12),
                          child: Center(
                            child: ElevatedButton.icon(
                              onPressed: () {
                                setState(() {
                                  _selectedDay = nextDate;
                                  _focusedDay = nextDate;
                                });
                              },
                              icon: const Icon(Icons.arrow_forward_rounded, size: 20),
                              label: Text('Jump to Next Drive (${_formatReadableDate(nextDate)})'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green.shade600,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                          ),
                        );
                      }
                      return const SizedBox.shrink();
                    },
                  ),
                ] else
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
        borderRadius: BorderRadius.circular(AppConstants.largeBorderRadius),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 2,
            offset: const Offset(0, 1),
          ),
        ],
        border: Border.all(color: Colors.grey.withOpacity(0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  drive.title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    letterSpacing: -0.3,
                  ),
                ),
              ),
              if (!isExpired)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.red.withOpacity(0.2)),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.circle, color: Colors.red, size: 8),
                      SizedBox(width: 6),
                      Text(
                        'Live',
                        style: TextStyle(
                          color: Colors.red,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          _buildInfoRow(Icons.location_on_outlined, 'Location', locationLabel),
          const SizedBox(height: 8),
          _buildInfoRow(Icons.event_outlined, 'Drive Date', dateLabel),
          const SizedBox(height: 8),
          _buildInfoRow(
            Icons.app_registration_outlined,
            'Reg. Date',
            '${_formatDateString(drive.startDate)} - ${_formatDateString(drive.endDate)}',
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 14),
            decoration: BoxDecoration(
              color: isExpired ? Colors.grey.shade50 : AppConstants.primaryColor.withOpacity(0.04),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: isExpired ? Colors.grey.shade200 : AppConstants.primaryColor.withOpacity(0.1)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Column(
                  children: [
                    Text(
                      'Applied',
                      style: TextStyle(fontSize: 12, color: Colors.grey.shade600, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${drive.totalApplications ?? 0}',
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                if (isExpired) ...[
                  Container(
                    height: 36,
                    width: 1,
                    color: Colors.grey.withOpacity(0.2),
                  ),
                  Column(
                    children: [
                      Text(
                        'Selected',
                        style: TextStyle(fontSize: 12, color: Colors.grey.shade600, fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${drive.totalSelected ?? 0}',
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.green),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: isExpired ? null : onApply,
              style: ElevatedButton.styleFrom(
                backgroundColor: isExpired ? Colors.grey.shade200 : AppConstants.primaryColor,
                foregroundColor: isExpired ? Colors.grey.shade600 : Colors.white,
                elevation: isExpired ? 0 : 2,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: Text(
                isExpired ? 'Expired' : 'Apply Now',
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, letterSpacing: 0.5),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDateString(String dateStr) {
    if (dateStr.isEmpty) return 'N/A';
    try {
      final date = DateTime.parse(dateStr);
      const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
      return '${date.day} ${months[date.month - 1]} ${date.year}';
    } catch (e) {
      return dateStr;
    }
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: Colors.grey.shade600),
        const SizedBox(width: 8),
        Expanded(
          child: RichText(
            text: TextSpan(
              style: TextStyle(color: Colors.grey.shade800, fontSize: 13, height: 1.4),
              children: [
                TextSpan(
                  text: '$label: ',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                TextSpan(
                  text: value,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}