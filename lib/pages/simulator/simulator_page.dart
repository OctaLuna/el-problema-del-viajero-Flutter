import 'package:flutter/material.dart';
import '../../widgets/layout/app_shell.dart';
import '../../widgets/simulator/traveler_animator.dart';

class SimulatorPage extends StatelessWidget {
  const SimulatorPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppShell(
      isSimulator: true,
      child: SimulatorCanvas(),
    );
  }
}
