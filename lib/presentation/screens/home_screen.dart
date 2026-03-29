
import 'package:fieldforce_offline_first_app/core/utils/app_theme.dart';
import 'package:fieldforce_offline_first_app/presentation/controllers/auth_controller.dart';
import 'package:fieldforce_offline_first_app/presentation/controllers/task_controller.dart';
import 'package:fieldforce_offline_first_app/presentation/controllers/theme_controller.dart';
import 'package:fieldforce_offline_first_app/presentation/screens/edit_screen.dart';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

class HomeScreen extends StatelessWidget {
  HomeScreen({super.key}) {
    print('HomeScreen constructor called');
  }

  final authController = Get.find<AuthController>();
  final themecontroller = Get.find<ThemeController>();
  
  @override
  Widget build(BuildContext context) {
    // Initialize TaskController only after auth is initialized
    if (authController.isInitialized.value) {
      if (!Get.isRegistered<TaskController>()) {
        Get.put(TaskController());
        print('TaskController registered');
      }
      // Load tasks after controller is registered
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (Get.isRegistered<TaskController>()) {
          Get.find<TaskController>().loadTasks();
        }
      });
    }
    
    return Scaffold(
      appBar: AppBar(
        title: const Text("FieldForce Pro"),
        actions: [
          // Theme Toggle
          Obx(() => IconButton(
            icon: themecontroller.themeMode.value == ThemeMode.dark
                ? const Icon(Icons.dark_mode)
                : const Icon(Icons.brightness_4),
            onPressed: () {
              themecontroller.toggleTheme();
            },
          )),
          
          // User Menu
          PopupMenuButton<String>(
            icon: const Icon(Icons.person),
            onSelected: (value) async {
              if (value == 'sync') {
                if (authController.isInitialized.value && Get.isRegistered<TaskController>()) {
                  await Get.find<TaskController>().manualSync();
                  Get.snackbar(
                    'Sync',
                    'Tasks synced successfully',
                    backgroundColor: Colors.green,
                    colorText: Colors.white,
                  );
                }
              } else if (value == 'logout') {
                _showSignOutDialog(context);
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem<String>(
                value: 'info',
                enabled: false,
                child: Row(
                  children: [
                    const Icon(Icons.account_circle),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            authController.getUserName(),
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            authController.getUserEmail(),
                            style: const TextStyle(fontSize: 12),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const PopupMenuDivider(),
              const PopupMenuItem<String>(
                value: 'sync',
                child: Row(
                  children: [
                    Icon(Icons.sync),
                    SizedBox(width: 12),
                    Text('Sync Now'),
                  ],
                ),
              ),
              const PopupMenuItem<String>(
                value: 'logout',
                child: Row(
                  children: [
                    Icon(Icons.logout, color: Colors.red),
                    SizedBox(width: 12),
                    Text('Sign Out', style: TextStyle(color: Colors.red)),
                  ],
                ),
              ),
            ],
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              onChanged: (value) {
                if (authController.isInitialized.value && Get.isRegistered<TaskController>()) {
                  Get.find<TaskController>().updateSearchQuery(value);
                }
              },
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
      body: Obx(() {
        // Show loading while initializing
        if (!authController.isInitialized.value) {
          print('Waiting for initialization... isInitialized: ${authController.isInitialized.value}');
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 16),
                Text('Initializing... Please wait'),
              ],
            ),
          );
        }
        
        // Ensure TaskController is registered
        if (!Get.isRegistered<TaskController>()) {
          print('TaskController not registered, registering now...');
          Get.put(TaskController());
        }
        
        final controller = Get.find<TaskController>();
        
        return _buildBody(context, controller);
      }),
    );
  }
  
  Widget _buildBody(BuildContext context, TaskController controller) {
    return Container(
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
          _buildAddTaskCard(context, controller),
          const SizedBox(height: 16),
          _buildTaskHeader(context, controller),
          const SizedBox(height: 8),
          _buildFilterChip(context, controller),
          const SizedBox(height: 8),
          Expanded(
            child: _buildTaskList(context, controller),
          ),
        ],
      ),
    );
  }
  
  Widget _buildAddTaskCard(BuildContext context, TaskController controller) {
    final taskNameController = TextEditingController();
    final taskDesController = TextEditingController();
    
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              TextField(
                controller: taskNameController,
                decoration: const InputDecoration(
                  hintText: "Enter task title",
                  prefixIcon: Icon(Icons.task),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: taskDesController,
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
                    if (taskNameController.text.trim().isEmpty) {
                      Get.snackbar(
                        'Error',
                        'Please enter a task title',
                        snackPosition: SnackPosition.BOTTOM,
                        backgroundColor: Colors.red,
                        colorText: Colors.white,
                      );
                      return;
                    }
                    controller.addTask(taskNameController.text, taskDesController.text);
                    taskNameController.clear();
                    taskDesController.clear();
                  },
                  child: const Text("Add Task"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
  
  Widget _buildTaskHeader(BuildContext context, TaskController controller) {
    return Padding(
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
              Obx(() => Chip(
                label: Text("${controller.pendingTasksCount} pending"),
                backgroundColor: Colors.orange.withOpacity(0.1),
              )),
              const SizedBox(width: 8),
              Obx(() => Chip(
                label: Text("${controller.completedTasksCount} completed"),
                backgroundColor: Colors.green.withOpacity(0.1),
              )),
            ],
          ),
        ],
      ),
    );
  }
  
  Widget _buildFilterChip(BuildContext context, TaskController controller) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Obx(() => FilterChip(
            label: const Text('Show Completed Only'),
            selected: controller.filterCompleted.value,
            onSelected: (_) => controller.toggleFilterCompleted(),
          )),
        ],
      ),
    );
  }
  
  Widget _buildTaskList(BuildContext context, TaskController controller) {
    return Obx(() {
      if (controller.filteredTasks.isEmpty) {
        return SingleChildScrollView(
          child: Center(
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
          ),
        );
      }
      
      return ListView.builder(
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
      );
    });
  }
  
  void _showSignOutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sign Out'),
        content: const Text('Are you sure you want to sign out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              authController.signOut();
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );
  }
}