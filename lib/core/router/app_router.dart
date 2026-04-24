import 'package:go_router/go_router.dart';
import '../../pages/welcome/welcome_page.dart';
import '../../pages/editor/editor_page.dart';
import '../../pages/simulator/simulator_page.dart';

final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const WelcomePage(),
    ),
    GoRoute(
      path: '/editor',
      builder: (context, state) => const EditorPage(),
    ),
    GoRoute(
      path: '/simulator',
      builder: (context, state) => const SimulatorPage(),
    ),
  ],
);
