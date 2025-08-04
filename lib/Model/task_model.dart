
import 'package:flutter/material.dart';

class Task {
  final int? id;
  final String title;
  final String description;
  final DateTime date;
  final TimeOfDay time;

  Task({
    this.id,
    required this.title,
    required this.description,
    required this.date,
    required this.time,
  });

  Map<String, dynamic> toMap() {
    // Combine date + time into a single DateTime for precise storage
    final fullDateTime = DateTime(
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    );

    return {
      'id': id,
      'title': title,
      'description': description,
      'date': fullDateTime.toIso8601String(), // stores full date-time
      'time': '${time.hour}:${time.minute}',  // optional field for display
    };
  }

  factory Task.fromMap(Map<String, dynamic> map) {
    final parsedDate = DateTime.parse(map['date']);
    final timeParts = map['time'].split(':');

    return Task(
      id: map['id'],
      title: map['title'],
      description: map['description'],
      date: DateTime(parsedDate.year, parsedDate.month, parsedDate.day),
      time: TimeOfDay(
        hour: int.parse(timeParts[0]),
        minute: int.parse(timeParts[1]),
      ),
    );
  }
}
