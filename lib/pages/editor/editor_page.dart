import 'package:flutter/material.dart';
import '../../widgets/layout/app_shell.dart';
import '../../widgets/graph/graph_canvas.dart';

class EditorPage extends StatelessWidget {
  const EditorPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppShell(
      isSimulator: false,
      child: GraphCanvas(),
    );
  }
}
