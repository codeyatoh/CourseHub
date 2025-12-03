import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Schedule {
  final int id;
  final String subject;
  final String startTime;
  final String endTime;
  final String room;
  final String color;
  final List<String> days;
  final String category;
  final String? instructor;

  Schedule({
    required this.id,
    required this.subject,
    required this.startTime,
    required this.endTime,
    required this.room,
    required this.color,
    required this.days,
    required this.category,
    this.instructor,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'subject': subject,
    'startTime': startTime,
    'endTime': endTime,
    'room': room,
    'color': color,
    'days': days,
    'category': category,
    'instructor': instructor,
  };

  factory Schedule.fromJson(Map<String, dynamic> json) => Schedule(
    id: json['id'],
    subject: json['subject'],
    startTime: json['startTime'],
    endTime: json['endTime'],
    room: json['room'],
    color: json['color'],
    days: List<String>.from(json['days']),
    category: json['category'],
    instructor: json['instructor'],
  );
}

class ScheduleProvider with ChangeNotifier {
  List<Schedule> _schedules = [];
  static const String _storageKey = 'courseHub_schedules';

  List<Schedule> get schedules => _schedules;

  ScheduleProvider() {
    _loadSchedules();
  }

  Future<void> _loadSchedules() async {
    final prefs = await SharedPreferences.getInstance();
    final String? schedulesJson = prefs.getString(_storageKey);
    if (schedulesJson != null) {
      final List<dynamic> decoded = jsonDecode(schedulesJson);
      _schedules = decoded.map((item) => Schedule.fromJson(item)).toList();
      notifyListeners();
    } else {
      _schedules = [];
    }
  }

  Future<void> _saveSchedules() async {
    final prefs = await SharedPreferences.getInstance();
    final String encoded = jsonEncode(
      _schedules.map((s) => s.toJson()).toList(),
    );
    await prefs.setString(_storageKey, encoded);
  }

  void addSchedule(Schedule schedule) {
    _schedules.add(schedule);
    notifyListeners();
    _saveSchedules();
  }

  void updateSchedule(Schedule schedule) {
    final index = _schedules.indexWhere((s) => s.id == schedule.id);
    if (index != -1) {
      _schedules[index] = schedule;
      notifyListeners();
      _saveSchedules();
    }
  }

  void deleteSchedule(int id) {
    _schedules.removeWhere((s) => s.id == id);
    notifyListeners();
    _saveSchedules();
  }
}
