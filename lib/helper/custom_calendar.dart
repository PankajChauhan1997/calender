import 'package:calender/Controller/calendar_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CalendarGrid extends StatelessWidget {
  final controller = Get.find<CalendarController>();

  CalendarGrid({super.key});

  List<DateTime> _daysInMonth(DateTime date) {
    final first = DateTime(date.year, date.month, 1);
    final daysBefore = first.weekday % 7;
    final firstToDisplay = first.subtract(Duration(days: daysBefore));

    final last = DateTime(date.year, date.month + 1, 0);
    final daysAfter = 6 - (last.weekday % 7);
    final lastToDisplay = last.add(Duration(days: daysAfter));

    return List.generate(
      lastToDisplay.difference(firstToDisplay).inDays + 1,
          (index) => DateTime(
        firstToDisplay.year,
        firstToDisplay.month,
        firstToDisplay.day + index,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final days = _daysInMonth(controller.selectedDate.value);
      final allTasks = controller.allTasks;
      final today = DateTime.now();

      return Column(
        children: [
          _buildHeader(),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: days.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisSpacing: 4,
              crossAxisSpacing: 4,
            ),
            itemBuilder: (_, index) {
              final day = days[index];
              final isSelected = controller.selectedDate.value.year == day.year &&
                  controller.selectedDate.value.month == day.month &&
                  controller.selectedDate.value.day == day.day;

              final isToday = today.year == day.year &&
                  today.month == day.month &&
                  today.day == day.day;

              final hasTask = allTasks.any((task) =>
              task.date.year == day.year &&
                  task.date.month == day.month &&
                  task.date.day == day.day);

              return GestureDetector(
                onTap: () => controller.changeDate(day),
                child: Container(
                  decoration: BoxDecoration(
                    color: isSelected
                        ? Colors.blue
                        : isToday
                        ? Colors.greenAccent.withOpacity(0.6)
                        : Colors.grey[200],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Text(
                        "${day.day}",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: isSelected
                              ? Colors.white
                              : isToday
                              ? Colors.black
                              : Colors.black87,
                        ),
                      ),
                      if (hasTask)
                        Positioned(
                          bottom: 4,
                          child: Container(
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(
                              color: isSelected ? Colors.white : Colors.red,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      );
    });
  }

  Widget _buildHeader() {
    final now = controller.selectedDate.value;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_left),
            onPressed: () {
              final prevMonth = DateTime(now.year, now.month - 1, 1);
              controller.changeDate(prevMonth);
            },
          ),
          Text(
            "${_monthName(now.month)} ${now.year}",
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          IconButton(
            icon: const Icon(Icons.arrow_right),
            onPressed: () {
              final nextMonth = DateTime(now.year, now.month + 1, 1);
              controller.changeDate(nextMonth);
            },
          ),
        ],
      ),
    );
  }

  String _monthName(int month) {
    const names = [
      "January", "February", "March", "April", "May", "June",
      "July", "August", "September", "October", "November", "December"
    ];
    return names[month - 1];
  }
}
