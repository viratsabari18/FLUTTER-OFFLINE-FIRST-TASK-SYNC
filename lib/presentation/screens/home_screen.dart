import 'package:fieldforce_offline_first_app/core/utils/app_theme.dart';
import 'package:fieldforce_offline_first_app/presentation/controllers/task_controller.dart';
import 'package:fieldforce_offline_first_app/presentation/controllers/theme_controller.dart';
import 'package:fieldforce_offline_first_app/presentation/screens/edit_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class HomeScreen extends StatelessWidget {
  HomeScreen({super.key});

  final controller = Get.put(TaskController());
  final themecontroller = Get.put(ThemeController());

  final TextEditingController taskName = TextEditingController();
  final TextEditingController taskDes = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("FieldForce Pro"),
        actions: [
          Obx(() => IconButton(
            icon: themecontroller.themeMode.value == ThemeMode.dark
                ? const Icon(Icons.dark_mode)
                : const Icon(Icons.brightness_4),
            onPressed: () {
              themecontroller.toggleTheme();
            },
          )),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              onChanged: (value) => controller.updateSearchQuery(value),
              decoration: InputDecoration(
                hintText: 'Search tasks...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Theme.of(context).brightness == Brightness.light
                    ? Colors.white
                    : Colors.grey[800],
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
        ),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: Theme.of(context).brightness == Brightness.light
              ? LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppTheme.backgroundColor,
                    AppTheme.backgroundColor.withOpacity(0.95),
                  ],
                )
              : null,
        ),
        child: Column(
          children: [
            const SizedBox(height: 16),
            
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      TextField(
                        controller: taskName,
                        decoration: const InputDecoration(
                          hintText: "Enter task title",
                          prefixIcon: Icon(Icons.task),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: taskDes,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          hintText: "Enter task description",
                          prefixIcon: Icon(Icons.description),
                          alignLabelWithHint: true,
                        ),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () {
                            if (taskName.text.trim().isEmpty) {
                              Get.snackbar(
                                'Error',
                                'Please enter a task title',
                                snackPosition: SnackPosition.BOTTOM,
                                backgroundColor: Colors.red,
                                colorText: Colors.white,
                              );
                              return;
                            }

                            controller.addTask(taskName.text, taskDes.text);
                            taskName.clear();
                            taskDes.clear();
                          },
                          child: const Text("Add Task"),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "My Tasks",
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  Row(
                    children: [
                      Obx(
                        () => Chip(
                          label: Text("${controller.pendingTasksCount} pending"),
                          backgroundColor: Colors.orange.withOpacity(0.1),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Obx(
                        () => Chip(
                          label: Text("${controller.completedTasksCount} completed"),
                          backgroundColor: Colors.green.withOpacity(0.1),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Obx(
                    () => FilterChip(
                      label: const Text('Show Completed Only'),
                      selected: controller.filterCompleted.value,
                      onSelected: (_) => controller.toggleFilterCompleted(),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: Obx(
                () => controller.filteredTasks.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.task_alt,
                              size: 64,
                              color: Theme.of(context).primaryColor.withOpacity(0.5),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              controller.searchQuery.value.isNotEmpty
                                  ? "No matching tasks found"
                                  : "No tasks yet",
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              controller.searchQuery.value.isNotEmpty
                                  ? "Try a different search term"
                                  : "Add your first task using the form above",
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: controller.filteredTasks.length,
                        itemBuilder: (context, index) {
                          final task = controller.filteredTasks[index];
                          return Dismissible(
                            key: Key(task.id),
                            background: Container(
                              color: Colors.red,
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.only(right: 20),
                              child: const Icon(
                                Icons.delete,
                                color: Colors.white,
                              ),
                            ),
                            confirmDismiss: (direction) async {
                              return await showDialog(
                                context: context,
                                builder: (context) => AlertDialog(
                                  title: const Text('Delete Task'),
                                  content: const Text(
                                    'Are you sure you want to delete this task?',
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.pop(context, false),
                                      child: const Text('Cancel'),
                                    ),
                                    TextButton(
                                      onPressed: () => Navigator.pop(context, true),
                                      style: TextButton.styleFrom(
                                        foregroundColor: Colors.red,
                                      ),
                                      child: const Text('Delete'),
                                    ),
                                  ],
                                ),
                              );
                            },
                            onDismissed: (direction) {
                              controller.deleteTask(task.id);
                            },
                            child: Card(
                              child: ListTile(
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 8,
                                ),
                                leading: CircleAvatar(
                                  backgroundColor: task.isCompleted
                                      ? Colors.green.withOpacity(0.1)
                                      : Theme.of(context).primaryColor.withOpacity(0.1),
                                  child: Icon(
                                    task.isCompleted ? Icons.check : Icons.task,
                                    color: task.isCompleted
                                        ? Colors.green
                                        : Theme.of(context).primaryColor,
                                  ),
                                ),
                                title: Text(
                                  task.title,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    decoration: task.isCompleted
                                        ? TextDecoration.lineThrough
                                        : null,
                                    color: task.isCompleted
                                        ? Colors.grey
                                        : null,
                                  ),
                                ),
                                subtitle: task.description.isNotEmpty
                                    ? Text(
                                        task.description,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          decoration: task.isCompleted
                                              ? TextDecoration.lineThrough
                                              : null,
                                        ),
                                      )
                                    : null,
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: task.isSynced
                                            ? AppTheme.successColor.withOpacity(0.1)
                                            : AppTheme.warningColor.withOpacity(0.1),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Icon(
                                        task.isSynced
                                            ? Icons.cloud_done
                                            : Icons.cloud_off,
                                        color: task.isSynced
                                            ? AppTheme.successColor
                                            : AppTheme.warningColor,
                                        size: 20,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                             
                                    Checkbox(
                                      value: task.isCompleted,
                                      onChanged: (value) {
                                        controller.toggleTaskCompletion(task.id);
                                      },
                                    ),
                                  ],
                                ),
                                onTap: () {
                                  Get.to(() => TaskDetailScreen(taskId: task.id));
                                },
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}