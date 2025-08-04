import 'package:calender/Controller/calendar_controller.dart';
import 'package:calender/Model/task_model.dart';
import 'package:calender/helper/custom_calendar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class HomeScreen extends StatelessWidget {
  final controller = Get.put(CalendarController());
  final titleCtrl = TextEditingController();
  final descCtrl = TextEditingController();

  HomeScreen({super.key});

  void _addTask(BuildContext context) {
    final date = controller.selectedDate.value;
    if (titleCtrl.text.isNotEmpty && descCtrl.text.isNotEmpty) {
      showTimePicker(context: context, initialTime: TimeOfDay.now()).then((time) {
        if (time != null) {
          final task = Task(
            title: titleCtrl.text,
            description: descCtrl.text,
            date: DateTime(date.year, date.month, date.day),
            time: time,
          );
          controller.addTask(task);
          titleCtrl.clear();
          descCtrl.clear();
        }
      });
    } else {
      Get.snackbar("Error", "Please fill Title and Description",
          colorText: Colors.white, backgroundColor: Colors.red);
    }
  }

  void _editTask(BuildContext context, Task task) {
    titleCtrl.text = task.title;
    descCtrl.text = task.description;
    DateTime selectedDate = task.date;
    TimeOfDay selectedTime = task.time;

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Edit Task'),
        content: StatefulBuilder(
          builder: (context, setState) => SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleCtrl,
                  decoration: const InputDecoration(labelText: 'Title'),
                ),
                TextField(
                  controller: descCtrl,
                  decoration: const InputDecoration(labelText: 'Description'),
                ),
                ListTile(
                  title: Text("Date: ${selectedDate.day}/${selectedDate.month}/${selectedDate.year}"),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: selectedDate,
                      firstDate: DateTime(2000),
                      lastDate: DateTime(2100),
                    );
                    if (picked != null) {
                      setState(() => selectedDate = picked);
                    }
                  },
                ),
                ListTile(
                  title: Text("Time: ${selectedTime.format(context)}"),
                  trailing: const Icon(Icons.access_time),
                  onTap: () async {
                    final picked = await showTimePicker(
                      context: context,
                      initialTime: selectedTime,
                    );
                    if (picked != null) {
                      setState(() => selectedTime = picked);
                    }
                  },
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final updatedTask = Task(
                id: task.id,
                title: titleCtrl.text,
                description: descCtrl.text,
                date: selectedDate,
                time: selectedTime,
              );
              controller.updateTask(updatedTask);
              titleCtrl.clear();
              descCtrl.clear();
              Navigator.pop(context);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      appBar: AppBar(title: const Text("Calendar Task Manager")),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: size.height),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                CalendarGrid(),
                Obx(() {
                  final tasks = controller.tasks;
                  final selected = controller.selectedDate.value;

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (tasks.isEmpty)
                        const Center(child: Text("No tasks for this day.")),
                      ...tasks.map((task) => Card(
                        elevation: 2,
                        margin: const EdgeInsets.symmetric(vertical: 6),
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: ListTile(
                            title: Text(task.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                            subtitle: Text("${task.description}\nTime: ${task.time.format(context)}"),
                            isThreeLine: true,
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.edit, color: Colors.blue),
                                  onPressed: () => _editTask(context, task),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete, color: Colors.red),
                                  onPressed: () => controller.deleteTask(task.id!),
                                ),
                              ],
                            ),
                          ),
                        ),
                      )),
                      const SizedBox(height: 20),
                      Text(
                        "Add task for: ${selected.day}/${selected.month}/${selected.year}",
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: titleCtrl,
                        decoration: const InputDecoration(
                          labelText: "Title",
                          border: OutlineInputBorder(),
                          contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: descCtrl,
                        decoration: const InputDecoration(
                          labelText: "Description",
                          border: OutlineInputBorder(),
                          contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () => _addTask(context),
                          icon: const Icon(Icons.add),
                          label: const Text("Add Task"),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],
                  );
                }),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
