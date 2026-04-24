import 'package:flutter_riverpod/flutter_riverpod.dart';

enum ActivePage { editor, simulator }

enum EditorMode { select, addNode, addEdge }

final activePageProvider = StateProvider<ActivePage>((ref) => ActivePage.editor);

final editorModeProvider = StateProvider<EditorMode>((ref) => EditorMode.select);
