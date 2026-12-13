import 'package:flutter_test/flutter_test.dart';
import 'package:warmup_2_list_again/main.dart';

void main() {
  test('error, then retry gives data', () async {
    final repo = FakeTaskRepository()..fail = true;
    final model = TasksModel(repo);
    await model.load();
    expect(model.status, Status.error);

    repo.fail = false;
    await model.load();
    expect(model.status, Status.data);
    expect(model.tasks, ['Read', 'Code', 'Sleep']);
  });

  test('no tasks → empty', () async {
    final model = TasksModel(FakeTaskRepository(tasks: const []));
    await model.load();
    expect(model.status, Status.empty);
  });

  testWidgets('shows the list after loading', (tester) async {
    await tester.pumpWidget(TasksApp(repo: FakeTaskRepository()));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Code'), findsOneWidget);
  });
}
