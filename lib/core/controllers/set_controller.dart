import 'package:flutter/material.dart';

class SetController<T> extends ChangeNotifier {
  SetController({Set<T>? selected}) : _selected = Set<T>.from(selected ?? {});

  final Set<T> _selected;

  Set<T> get selected => _selected;
  set selected(Set<T> selected) {
    final newValues = Set<T>.from(selected);
    _selected.clear();
    _selected.addAll(newValues);

    notifyListeners();
  }

  bool isSelected(T? value) => value != null && _selected.contains(value);

  void toggle(T? value) {
    if (value == null) return;

    if (_selected.contains(value)) {
      _selected.remove(value);
    } else {
      _selected.add(value);
    }

    notifyListeners();
  }

  void select(T? value) {
    if (value == null) return;

    _selected.add(value);
    notifyListeners();
  }

  void unselect(T? value) {
    if (value == null) return;

    _selected.remove(value);
    notifyListeners();
  }

  void clear() {
    _selected.clear();
    notifyListeners();
  }
}
