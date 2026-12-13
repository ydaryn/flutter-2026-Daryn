// Warm-up 2, second attempt — written from an empty project without
// looking at the first one. Plan said in the first two minutes:
// repo interface → fake with `fail` flag → model(repo) with status enum →
// one switch with four branches → Retry calls load().
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

abstract interface class TaskRepository {
  Future<List<String>> fetch();
}

class FakeTaskRepository implements TaskRepository {
  FakeTaskRepository({this.tasks = const ['Read', 'Code', 'Sleep']});

  List<String> tasks;
  bool fail = false;

  @override
  Future<List<String>> fetch() async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    if (fail) throw StateError('No connection');
    return tasks;
  }
}

enum Status { loading, error, empty, data }

class TasksModel extends ChangeNotifier {
  TasksModel(this.repo);

  final TaskRepository repo;
  Status status = Status.loading;
  List<String> tasks = const [];
  String? error;
  bool _closed = false;

  Future<void> load() async {
    status = Status.loading;
    _notify();
    try {
      tasks = await repo.fetch();
      status = tasks.isEmpty ? Status.empty : Status.data;
    } catch (e) {
      error = '$e';
      status = Status.error;
    }
    _notify();
  }

  void _notify() {
    if (!_closed) notifyListeners();
  }

  @override
  void dispose() {
    _closed = true;
    super.dispose();
  }
}

void main() => runApp(TasksApp(repo: FakeTaskRepository()));

class TasksApp extends StatelessWidget {
  const TasksApp({super.key, required this.repo});

  final FakeTaskRepository repo;

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
        create: (_) => TasksModel(repo)..load(),
        child: MaterialApp(home: TasksScreen(repo: repo)),
      );
}

class TasksScreen extends StatelessWidget {
  const TasksScreen({super.key, required this.repo});

  final FakeTaskRepository repo;

  @override
  Widget build(BuildContext context) {
    final model = context.watch<TasksModel>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tasks'),
        actions: [
          Switch(
            value: repo.fail,
            onChanged: (v) {
              repo.fail = v;
              context.read<TasksModel>().load();
            },
          ),
        ],
      ),
      body: switch (model.status) {
        Status.loading => const Center(child: CircularProgressIndicator()),
        Status.error => Center(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text(model.error ?? 'Error'),
              TextButton(
                onPressed: () => context.read<TasksModel>().load(),
                child: const Text('Retry'),
              ),
            ]),
          ),
        Status.empty => const Center(child: Text('No tasks')),
        Status.data => ListView(
            children: [for (final t in model.tasks) ListTile(title: Text(t))],
          ),
      },
    );
  }
}
