import 'package:flutter/foundation.dart';

@immutable
class Item {
  const Item(this.id, this.title);

  final int id;
  final String title;
}

/// What the screen needs, nothing about HTTP.
abstract interface class ItemRepository {
  Future<List<Item>> getAll();
}

/// A fake that fails on demand: set [failNext] and the next call throws.
class FakeItemRepository implements ItemRepository {
  FakeItemRepository({
    List<Item>? items,
    this.delay = const Duration(milliseconds: 600),
  }) : items = items ??
            const [
              Item(1, 'Milk'),
              Item(2, 'Bread'),
              Item(3, 'Apples'),
            ];

  List<Item> items;
  bool failNext = false;
  final Duration delay;
  int calls = 0;

  @override
  Future<List<Item>> getAll() async {
    calls++;
    await Future<void>.delayed(delay);
    if (failNext) {
      failNext = false;
      throw Exception('Server is down');
    }
    return List.unmodifiable(items);
  }
}

/// The four states as one sealed type: the switch in the UI must handle all.
sealed class ListState {
  const ListState();
}

class Loading extends ListState {
  const Loading();
}

class Failed extends ListState {
  const Failed(this.message);
  final String message;
}

class Empty extends ListState {
  const Empty();
}

class Loaded extends ListState {
  const Loaded(this.items);
  final List<Item> items;
}

/// The model gets the repository through its constructor and never
/// touches BuildContext or `mounted`.
class ItemsModel extends ChangeNotifier {
  ItemsModel(this._repo);

  final ItemRepository _repo;
  ListState _state = const Loading();
  bool _disposed = false;

  ListState get state => _state;

  Future<void> load() async {
    _set(const Loading());
    try {
      final items = await _repo.getAll();
      _set(items.isEmpty ? const Empty() : Loaded(items));
    } on Exception catch (e) {
      _set(Failed(e.toString()));
    }
  }

  void _set(ListState next) {
    _state = next;
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
