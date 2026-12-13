import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'items.dart';

void main() {
  final repo = FakeItemRepository();
  runApp(ListApp(repo: repo));
}

class ListApp extends StatelessWidget {
  const ListApp({super.key, required this.repo});

  final FakeItemRepository repo;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ItemsModel(repo)..load(),
      child: MaterialApp(
        title: 'Warm-up 2',
        theme: ThemeData(colorSchemeSeed: Colors.teal),
        home: ItemsScreen(repo: repo),
      ),
    );
  }
}

class ItemsScreen extends StatelessWidget {
  const ItemsScreen({super.key, required this.repo});

  /// Only for the demo switches in the app bar.
  final FakeItemRepository repo;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<ItemsModel>().state;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Items'),
        actions: [
          IconButton(
            tooltip: 'Fail next load',
            icon: const Icon(Icons.cloud_off),
            onPressed: () {
              repo.failNext = true;
              context.read<ItemsModel>().load();
            },
          ),
          IconButton(
            tooltip: 'Empty list',
            icon: const Icon(Icons.delete_sweep),
            onPressed: () {
              repo.items = const [];
              context.read<ItemsModel>().load();
            },
          ),
        ],
      ),
      // four branches, one switch, no default
      body: switch (state) {
        Loading() => const Center(child: CircularProgressIndicator()),
        Failed(:final message) => Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline, size: 48),
                Text(message, textAlign: TextAlign.center),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: () => context.read<ItemsModel>().load(),
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
        Empty() => const Center(child: Text('Nothing here yet')),
        Loaded(:final items) => ListView.builder(
            itemCount: items.length,
            itemBuilder: (_, i) => ListTile(
              key: ValueKey(items[i].id),
              title: Text(items[i].title),
            ),
          ),
      },
    );
  }
}
