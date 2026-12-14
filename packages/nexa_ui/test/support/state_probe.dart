import 'package:material_ui/material_ui.dart';

/// A stateful counter used to check that a widget keeps its state.
///
/// It shows `count: N`. Call [StateProbeState.increment] (find it with
/// `tester.state<StateProbeState>(find.byType(StateProbe))`) and check the
/// text survives a rebuild; a remount resets it to `count: 0`.
class StateProbe extends StatefulWidget {
  /// Creates a [StateProbe].
  const StateProbe({super.key});

  @override
  State<StateProbe> createState() => StateProbeState();
}

/// The state of [StateProbe].
class StateProbeState extends State<StateProbe> {
  int _count = 0;

  /// Increments the shown count.
  void increment() => setState(() => _count++);

  @override
  Widget build(BuildContext context) => Text('count: $_count');
}
