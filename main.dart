import 'package:flutter/material.dart';

import 'library_controller.dart';
import 'screens/folder_screen.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await library.init();
  runApp(const AnimeVaultApp());
}

class AnimeVaultApp extends StatelessWidget {
  const AnimeVaultApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Anime Vault',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      home: const FolderScreen(folderId: null),
    );
  }
}
