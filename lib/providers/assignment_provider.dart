import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Assignment {
  final int id;
  final String title;
  final String course;
  final String dueDate;
  final bool completed;
  final String category;

  Assignment({
    required this.id,
    required this.title,
    required this.course,
    required this.dueDate,
    required this.completed,
    required this.category,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'course': course,
    'dueDate': dueDate,
    'completed': completed,
    'category': category,
  };

  factory Assignment.fromJson(Map<String, dynamic> json) => Assignment(
    id: json['id'],
    title: json['title'],
    course: json['course'],
    dueDate: json['dueDate'],
    completed: json['completed'],
    category: json['category'],
  );
}

class AssignmentProvider with ChangeNotifier {
  List<Assignment> _assignments = [];
  static const String _storageKey = 'courseHub_assignments';

  List<Assignment> get assignments => _assignments;

  AssignmentProvider() {
    _loadAssignments();
  }

  Future<void> _loadAssignments() async {
    final prefs = await SharedPreferences.getInstance();
    final String? assignmentsJson = prefs.getString(_storageKey);
    if (assignmentsJson != null) {
      final List<dynamic> decoded = jsonDecode(assignmentsJson);
      _assignments = decoded.map((item) => Assignment.fromJson(item)).toList();
      notifyListeners();
    } else {
      _assignments = [];
    }
  }

  Future<void> _saveAssignments() async {
    final prefs = await SharedPreferences.getInstance();
    final String encoded = jsonEncode(
      _assignments.map((a) => a.toJson()).toList(),
    );
    await prefs.setString(_storageKey, encoded);
  }

  void addAssignment(Assignment assignment) {
    _assignments.add(assignment);
    notifyListeners();
    _saveAssignments();
  }

  void updateAssignment(Assignment assignment) {
    final index = _assignments.indexWhere((a) => a.id == assignment.id);
    if (index != -1) {
      _assignments[index] = assignment;
      notifyListeners();
      _saveAssignments();
    }
  }

  void deleteAssignment(int id) {
    _assignments.removeWhere((a) => a.id == id);
    notifyListeners();
    _saveAssignments();
  }

  void toggleComplete(int id) {
    final index = _assignments.indexWhere((a) => a.id == id);
    if (index != -1) {
      final current = _assignments[index];
      _assignments[index] = Assignment(
        id: current.id,
        title: current.title,
        course: current.course,
        dueDate: current.dueDate,
        completed: !current.completed,
        category: current.category,
      );
      notifyListeners();
      _saveAssignments();
    }
  }
}
