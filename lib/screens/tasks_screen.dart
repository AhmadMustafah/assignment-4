import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:task_manager/models/task.dart';
import 'package:task_manager/services/firestore_services.dart';

class TaskPage extends StatelessWidget {
  final User user;
  TaskPage({required this.user});

  final TextEditingController nameController = TextEditingController();
  final TextEditingController descController = TextEditingController();

  void showTaskDialog(BuildContext context, FirestoreService firestore, {Task? task}) {
    if (task != null) {
      nameController.text = task.name;
      descController.text = task.description;
    } else {
      nameController.clear();
      descController.clear();
    }

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(task == null ? "Add Task" : "Edit Task"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameController, decoration: InputDecoration(labelText: "Name")),
            TextField(controller: descController, decoration: InputDecoration(labelText: "Description")),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text("Cancel")),
          ElevatedButton(
            onPressed: () {
              final name = nameController.text.trim();
              final desc = descController.text.trim();
              if (name.isEmpty || desc.isEmpty) return;

              if (task == null) {
                firestore.addTask(name, desc);
              } else {
                firestore.updateTask(Task(id: task.id, name: name, description: desc, isChecked: task.isChecked));
              }
              Navigator.pop(context);
            },
            child: Text(task == null ? "Add" : "Update"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final firestore = FirestoreService(uid: user.uid);

    return Scaffold(
      appBar: AppBar(
        title: Text("Tasks"),
        actions: [
          IconButton(
            icon: Icon(Icons.logout),
            onPressed: () => FirebaseAuth.instance.signOut(),
          ),
        ],
      ),
      body: StreamBuilder<List<Task>>(
        stream: firestore.getTasks(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return Center(child: CircularProgressIndicator());
          final tasks = snapshot.data!;
          if (tasks.isEmpty) return Center(child: Text("No tasks yet."));

          return ListView.builder(
            itemCount: tasks.length,
            itemBuilder: (context, index) {
              final task = tasks[index];
              return ListTile(
                title: Text(task.name, style: TextStyle(decoration: task.isChecked ? TextDecoration.lineThrough : null)),
                subtitle: Text(task.description),
                leading: Checkbox(value: task.isChecked, onChanged: (_) => firestore.toggleChecked(task)),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(icon: Icon(Icons.edit), onPressed: () => showTaskDialog(context, firestore, task: task)),
                    IconButton(icon: Icon(Icons.delete), onPressed: () => firestore.deleteTask(task.id)),
                  ],
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => showTaskDialog(context, firestore),
        child: Icon(Icons.add),
      ),
    );
  }
}
