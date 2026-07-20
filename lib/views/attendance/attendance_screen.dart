import 'dart:convert';

import 'package:cws_app/network/api_client.dart';
import 'package:cws_app/util/app_storage.dart';
import 'package:cws_app/widgets/shimmer_effect.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';
import '../../util/app_utils.dart';
import '../../widgets/constant.dart';
import '../../widgets/no_content_widget.dart';

class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({super.key});

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  var isLoading = true;
  List<Map<String, dynamic>> _attendanceData = [];
  Set<DateTime> _presentDates = {};
  Set<DateTime> _absentDates = {};
  DateTime _selectedDate = DateTime.now();
  DateTime _focusedDate = DateTime.now();

  Future<void> getHistory() async {
    try {
      String userId = AppStorage.getUserId();
      var response =
          await ApiClient.post('Common/attendance_list', {'emp_id': userId});

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final presentList = data['present_list'] as List<dynamic>;
        final absentList = data['absent_list'] as List<dynamic>;

        _attendanceData = presentList.map((item) {
          final date = DateTime.tryParse(item['check_in'] ?? '');
          if (date != null) {
            _presentDates.add(DateTime(date.year, date.month, date.day));
          }
          return {
            'check_in': item['check_in'],
            'check_out': item['check_out'],
            'notes': item['notes'] ?? '',
          };
        }).toList();

        for (var item in absentList) {
          final date = DateTime.tryParse(item['leave_day'] ?? '');
          if (date != null) {
            _absentDates.add(DateTime(date.year, date.month, date.day));
          }
        }

        isLoading = false;
        setState(() {});
      } else {
        _attendanceData = [];
      }
    } catch (e) {
      print("Error fetching attendance data: $e");
      _attendanceData = [];
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  List<Map<String, dynamic>> _getEventsForDay(DateTime day) {
    return _attendanceData.where((item) {
      final date = DateTime.tryParse(item['check_in'] ?? '');
      if (date == null) return false;
      return date.year == day.year &&
          date.month == day.month &&
          date.day == day.day;
    }).toList();
  }

  String _formatDate(String? dateTime) {
    if (dateTime == null || dateTime.isEmpty) return 'NA';
    final date = DateTime.tryParse(dateTime);
    if (date == null) return 'NA';
    return '${date.day}/${date.month}/${date.year}';
  }

  String _formatTime(String? dateTime) {
    if (dateTime == null || dateTime.isEmpty) return 'NA';
    final time = DateTime.tryParse(dateTime)?.toLocal();
    if (time == null) return 'NA';
    final formattedTime = DateFormat('h:mm a').format(time);
    return formattedTime;
  }

  @override
  void initState() {
    super.initState();
    getHistory();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: appthemColor,
        title: const Text('Attendance',
            style: TextStyle(color: Colors.white, fontSize: 20)),
        leading: AppUtils.backButton(),
        shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(20),
        )),
      ),
      body: isLoading
          ? CommonShimmer()
          : Column(
              children: [
                TableCalendar(
                  firstDay: DateTime.utc(2020, 1, 1),
                  lastDay: DateTime.utc(2030, 12, 31),
                  focusedDay: _focusedDate,
                  selectedDayPredicate: (day) =>
                      isSameDay(_selectedDate, day),
                  calendarFormat: CalendarFormat.month,
                  availableCalendarFormats: const {
                    CalendarFormat.month: 'Month',
                  },
                  headerStyle: const HeaderStyle(
                    formatButtonVisible: false,
                    titleCentered: true,
                  ),
                  calendarStyle: CalendarStyle(
                    selectedDecoration: BoxDecoration(
                      color: appthemColor,
                      shape: BoxShape.circle,
                    ),
                    todayDecoration: BoxDecoration(
                      color: appthemColor.withValues(alpha: 0.3),
                      shape: BoxShape.circle,
                    ),
                  ),
                  onDaySelected: (selectedDay, focusedDay) {
                    setState(() {
                      _selectedDate = selectedDay;
                      _focusedDate = focusedDay;
                    });
                  },
                  calendarBuilders: CalendarBuilders(
                    defaultBuilder: (context, day, focusedDay) {
                      final dateKey =
                          DateTime(day.year, day.month, day.day);
                      final isPresent = _presentDates.contains(dateKey);
                      final isAbsent = _absentDates.contains(dateKey);
                      return Center(
                        child: Container(
                          margin: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: isPresent
                                ? Colors.green
                                : isAbsent
                                    ? Colors.red
                                    : null,
                          ),
                          child: Center(
                            child: Text(
                              '${day.day}',
                              style: TextStyle(
                                color: isPresent || isAbsent
                                    ? Colors.white
                                    : Colors.black87,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const Divider(),
                ..._getEventsForDay(_selectedDate).map((item) {
                  final checkIn = item['check_in'] as String?;
                  final checkOut = item['check_out'] as String?;
                  final notes = item['notes'] as String? ?? '';

                  final checkInDate = _formatDate(checkIn);
                  final checkInTime = _formatTime(checkIn);
                  final checkOutTime = _formatTime(checkOut);

                  return Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 8),
                    child: Card(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      color: Colors.grey.shade100,
                      elevation: 5,
                      child: Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Center(
                              child: Text(
                                checkInDate,
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.blueGrey,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            Divider(
                              indent: 10,
                              endIndent: 10,
                              color: Colors.grey.shade300,
                              height: 2,
                            ),
                            Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Check In',
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: Colors.green,
                                        ),
                                      ),
                                      Text(
                                        checkInTime,
                                        style: TextStyle(
                                          fontSize: 16,
                                          color: Colors.black87,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.end,
                                    children: [
                                      Text(
                                        'Check Out',
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: Colors.red,
                                        ),
                                      ),
                                      Text(
                                        checkOutTime.isEmpty
                                            ? 'N/A'
                                            : checkOutTime,
                                        style: TextStyle(
                                          fontSize: 16,
                                          color: Colors.black87,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 8),
                            Text(
                              'Notes: $notes',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.black54,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
                if (_getEventsForDay(_selectedDate).isEmpty)
                  NoContentScreen(
                      message: 'No attendance record for this day.'),
              ],
            ),
    );
  }
}
