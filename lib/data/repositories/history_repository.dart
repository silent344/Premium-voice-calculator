import '../../domain/models/calculator_models.dart';

class HistoryRepository {
  HistoryRepository() : _items = <HistoryItem>[];

  final List<HistoryItem> _items;

  List<HistoryItem> getAll() => List.unmodifiable(_items);

  void add(HistoryItem item) {
    _items.insert(0, item);
  }

  void togglePin(String id) {
    final index = _items.indexWhere((element) => element.id == id);
    if (index == -1) return;
    _items[index] = _items[index].copyWith(pinned: !_items[index].pinned);
  }
}
