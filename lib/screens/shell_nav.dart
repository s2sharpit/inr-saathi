import 'package:flutter/widgets.dart';

/// Tab indexes of the main shell.
abstract final class ShellTab {
  static const today = 0;
  static const inr = 1;
  static const meds = 2;
  static const history = 3;
}

/// Lets a tab switch to another tab, e.g. Today's "History" quick action.
class ShellNav extends InheritedWidget {
  const ShellNav({super.key, required this.goTo, required super.child});

  final ValueChanged<int> goTo;

  static ShellNav? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ShellNav>();

  @override
  bool updateShouldNotify(ShellNav oldWidget) => false;
}
