import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../controllers/task_controller.dart';
import '../../controllers/auth_controller.dart';
import '../../models/task_model.dart';
import '../../widgets/add_task_bottom_sheet.dart';
import '../../widgets/auth_dialog.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TaskController _taskController = Get.find<TaskController>();
  AuthController? _authController;
  
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay = DateTime.now();

  @override
  void initState() {
    super.initState();
    if (Get.isRegistered<AuthController>()) {
      _authController = Get.find<AuthController>();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            _buildCalendarStrip(),
            Expanded(child: _buildTaskList()),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            backgroundColor: Colors.transparent,
            builder: (context) => const AddTaskBottomSheet(),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'My Tasks',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Obx(() => Text(
                '${_taskController.tasks.where((t) => !t.isCompleted).length} pending tasks',
                style: Theme.of(context).textTheme.bodyMedium,
              )),
            ],
          ),
          Row(
            children: [
              Obx(() {
                 // Calculate progress based on today's tasks
                 final todayTasks = _taskController.tasks.where((t) => isSameDay(t.dueDate, DateTime.now())).toList();
                 final completed = todayTasks.where((t) => t.isCompleted).length;
                 final percent = todayTasks.isEmpty ? 0.0 : completed / todayTasks.length;
                 
                 return CircularPercentIndicator(
                    radius: 24.0,
                    lineWidth: 4.0,
                    percent: percent,
                    center: const Icon(Icons.check, size: 16),
                    progressColor: Theme.of(context).colorScheme.secondary,
                 );
              }),
              const SizedBox(width: 16),
              GestureDetector(
                onTap: () {
                  if (_authController != null) {
                    if (_authController!.firebaseUser.value == null) {
                      showDialog(context: context, builder: (_) => const AuthDialog());
                    } else {
                      _authController!.signOut();
                    }
                  } else {
                    Get.snackbar('Offline', 'Firebase not connected');
                  }
                },
                child: Obx(() {
                  final isLogged = _authController?.firebaseUser.value != null;
                  return CircleAvatar(
                    backgroundColor: Theme.of(context).primaryColor.withValues(alpha: 0.1),
                    child: Icon(
                      isLogged ? Icons.cloud_done : Icons.person_outline,
                      color: Theme.of(context).primaryColor,
                    ),
                  );
                }),
              )
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCalendarStrip() {
    return TableCalendar(
      firstDay: DateTime.utc(2020, 10, 16),
      lastDay: DateTime.utc(2030, 3, 14),
      focusedDay: _focusedDay,
      calendarFormat: CalendarFormat.week,
      selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
      onDaySelected: (selectedDay, focusedDay) {
        setState(() {
          _selectedDay = selectedDay;
          _focusedDay = focusedDay;
        });
      },
      headerStyle: const HeaderStyle(
        formatButtonVisible: false,
        titleCentered: true,
      ),
      calendarStyle: CalendarStyle(
        selectedDecoration: BoxDecoration(
          color: Theme.of(context).colorScheme.secondary,
          shape: BoxShape.circle,
        ),
        todayDecoration: BoxDecoration(
          color: Theme.of(context).primaryColor.withValues(alpha: 0.5),
          shape: BoxShape.circle,
        ),
      ),
    );
  }

  Widget _buildTaskList() {
    return Obx(() {
      if (_taskController.isLoading.value) {
        return const Center(child: CircularProgressIndicator());
      }
      
      final filteredTasks = _taskController.tasks.where((t) {
        return isSameDay(t.dueDate, _selectedDay);
      }).toList();

      if (filteredTasks.isEmpty) {
        return const Center(child: Text('No tasks for this day.'));
      }

      return ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        itemCount: filteredTasks.length,
        itemBuilder: (context, index) {
          final task = filteredTasks[index];
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Slidable(
              key: ValueKey(task.id),
              endActionPane: ActionPane(
                motion: const ScrollMotion(),
                children: [
                  SlidableAction(
                    onPressed: (_) => _taskController.deleteTask(task.id),
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                    icon: Icons.delete,
                    label: 'Delete',
                    borderRadius: BorderRadius.circular(12),
                  ),
                ],
              ),
              child: Container(
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface.withValues(alpha:  0.8),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.withValues(alpha: 0.1)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    )
                  ]
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(16),
                  leading: Checkbox(
                    value: task.isCompleted,
                    onChanged: (_) => _taskController.toggleTaskCompletion(task),
                    activeColor: Theme.of(context).colorScheme.secondary,
                  ),
                  title: Text(
                    task.title,
                    style: TextStyle(
                      decoration: task.isCompleted ? TextDecoration.lineThrough : null,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: Text(
                    '\${task.category} • \${DateFormat.Hm().format(task.dueDate)}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  trailing: Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _getPriorityColor(task.priority),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      );
    });
  }

  Color _getPriorityColor(TaskPriority priority) {
    switch (priority) {
      case TaskPriority.high:
        return Colors.red;
      case TaskPriority.medium:
        return Colors.orange;
      case TaskPriority.low:
        return Colors.green;
      }
  }
}
