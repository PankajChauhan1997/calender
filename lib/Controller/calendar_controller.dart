// import 'package:get/get.dart';
// import '../Model/task_model.dart';
// import '../helper/db_service.dart';
//
// class CalendarController extends GetxController {
//   Rx<DateTime> selectedDate = DateTime.now().obs;
//   RxList<Task> tasks = <Task>[].obs;
//   RxList<Task> allTasks = <Task>[].obs;
//
//   @override
//   void onInit() {
//     super.onInit();
//     fetchAllTasks();
//     fetchTasks();
//   }
//
//   void changeDate(DateTime date) {
//     selectedDate.value = date;
//     fetchTasks();
//   }
//
//   Future<void> fetchTasks() async {
//     tasks.value = await DBService.getTasksForDate(selectedDate.value);
//   }
//
//   Future<void> fetchAllTasks() async {
//     allTasks.value = await DBService.getAllTasks();
//   }
//
//   Future<void> addTask(Task task) async {
//     await DBService.insertTask(task);
//     await fetchAllTasks();
//     await fetchTasks();
//   }
//
//   Future<void> updateTask(Task task) async {
//     await DBService.updateTask(task);
//     await fetchAllTasks();
//     await fetchTasks();
//   }
//
//   Future<void> deleteTask(int id) async {
//     await DBService.deleteTask(id);
//     await fetchAllTasks();
//     await fetchTasks();
//   }
// }
// controller/calendar_controller.dart
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';
import '../Model/task_model.dart';
import '../helper/db_service.dart';
import '../helper/notification_service.dart';

class CalendarController extends GetxController {
  Rx<DateTime> selectedDate = DateTime.now().obs;
  RxList<Task> tasks = <Task>[].obs;
  RxList<Task> allTasks = <Task>[].obs;


  @override
  void onInit() {
    _requestPermission();
    super.onInit();
    fetchAllTasks();
    fetchTasks();
  }

  void _requestPermission() async {
    if (await Permission.notification.isDenied) {
      await Permission.notification.request();
    }
  }

  void changeDate(DateTime date) {
    selectedDate.value = date;
    fetchTasks();
  }

  Future<void> fetchTasks() async {
    tasks.value = await DBService.getTasksForDate(selectedDate.value);
  }

  Future<void> fetchAllTasks() async {
    allTasks.value = await DBService.getAllTasks();
  }

  Future<void> addTask(Task task) async {
    await DBService.insertTask(task);
    await fetchAllTasks();
    await fetchTasks();

    final scheduledDateTime = DateTime(
      task.date.year,
      task.date.month,
      task.date.day,
      task.time.hour,
      task.time.minute,
    );
    final reminderTime = scheduledDateTime.subtract(Duration(seconds: 5));
    await NotificationService().scheduleNotification(
      id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title: "Upcoming Task: ${task.title}",
      body: task.description,
      scheduledDateTime: reminderTime,
    );
  }

  Future<void> updateTask(Task task) async {
    await DBService.updateTask(task);
    await fetchAllTasks();
    await fetchTasks();
  }

  Future<void> deleteTask(int id) async {
    await DBService.deleteTask(id);
    await fetchAllTasks();
    await fetchTasks();
  }
}
