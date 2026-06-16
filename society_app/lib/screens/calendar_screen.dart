import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';

import '../services/event_service.dart';
import 'login_screen.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() =>
      _CalendarScreenState();
}

class _CalendarScreenState
    extends State<CalendarScreen> {
  final EventService _eventService = EventService();

  DateTime _focusedDay = DateTime.now();
  DateTime _selectedDay = DateTime.now();

  CalendarFormat _calendarFormat =
      CalendarFormat.month;

  void _addEvent() {
    final controller = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Add Event"),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            hintText: "Event title",
          ),
        ),
        actions: [
          TextButton(
            onPressed: () async {
              if (controller.text.trim().isNotEmpty) {
                await _eventService.addEvent(
                  title: controller.text.trim(),
                  date: _selectedDay,
                  creatorName: "User",
                  creatorColor: "#0000FF",
                );
              }

              if (mounted) {
                Navigator.pop(context);
              }
            },
            child: const Text("Save"),
          )
        ],
      ),
    );
  }

  bool _sameDay(DateTime a, DateTime b) {
    return a.year == b.year &&
        a.month == b.month &&
        a.day == b.day;
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text("Calendar"),
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisAlignment:
                  MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.lock,
                  size: 100,
                ),
                const SizedBox(height: 20),
                const Text(
                  "Calendar Locked",
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight:
                        FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  "Login or Register to view community events.",
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            const LoginScreen(),
                      ),
                    );
                  },
                  child: const Text("Login"),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Calendar"),
      ),
      floatingActionButton:
          FloatingActionButton(
        onPressed: _addEvent,
        child: const Icon(Icons.add),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _eventService.getEvents(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(
              child:
                  CircularProgressIndicator(),
            );
          }

          final docs = snapshot.data!.docs;

          final selectedDayEvents =
              docs.where((doc) {
            final date =
                (doc['date'] as Timestamp)
                    .toDate();

            return _sameDay(
              date,
              _selectedDay,
            );
          }).toList();

          return Column(
            children: [
              TableCalendar(
                firstDay:
                    DateTime.utc(2020, 1, 1),
                lastDay:
                    DateTime.utc(2035, 12, 31),
                focusedDay: _focusedDay,
                calendarFormat:
                    _calendarFormat,
                selectedDayPredicate:
                    (day) {
                  return isSameDay(
                    day,
                    _selectedDay,
                  );
                },
                onDaySelected:
                    (selectedDay,
                        focusedDay) {
                  setState(() {
                    _selectedDay =
                        selectedDay;
                    _focusedDay =
                        focusedDay;
                  });
                },
                onFormatChanged:
                    (format) {
                  setState(() {
                    _calendarFormat =
                        format;
                  });
                },
              ),
              Expanded(
                child:
                    selectedDayEvents.isEmpty
                        ? const Center(
                            child: Text(
                              "No events for this day",
                            ),
                          )
                        : ListView.builder(
                            itemCount:
                                selectedDayEvents
                                    .length,
                            itemBuilder:
                                (context,
                                    index) {
                              final event =
                                  selectedDayEvents[
                                      index];

                              return Card(
                                child: ListTile(
                                  leading:
                                      const Icon(
                                    Icons.event,
                                  ),
                                  title: Text(
                                    event[
                                        'title'],
                                  ),
                                  subtitle:
                                      Text(
                                    "By ${event['creatorName']}",
                                  ),
                                ),
                              );
                            },
                          ),
              ),
            ],
          );
        },
      ),
    );
  }
}