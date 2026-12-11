import 'dart:io';

import 'package:flutter/material.dart';

import '../library_controller.dart';
import '../theme.dart';

Color coverColorFor(String seed) {
  final sum = seed.codeUnits.fold<int>(0, (a, b) => a + b);
  return Palette.coverColors[sum % Palette.coverColors.length];
}

String fmtDuration(int seconds) {
  final m = seconds ~/ 60;
  final s = (seconds % 60).toString().padLeft(2, '0');
  return '$m:$s';
}

class CoverImage extends StatelessWidget {
  final String? relativePath;
  final String seed;
  final double size;
  final IconData icon;
  final double radius;

  const CoverImage({
    super.key,
    required this.relativePath,
    required this.seed,
    required this.size,
    this.icon = Icons.folder_rounded,
    this.radius = 8,
  });

  @override
  Widget build(BuildContext context) {
    final path = relativePath == null ? null : library.resolve(relativePath!);
    if (path != null && File(path).existsSync()) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: Image.file(File(path), width: size, height: size, fit: BoxFit.cover),
      );
    }
    final base = coverColorFor(seed);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        gradient: LinearGradient(
          colors: [base, base.withOpacity(0.45)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Icon(icon, color: Colors.white70, size: size * 0.42),
    );
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.video_library_outlined, size: 64, color: Palette.darkCyan),
            SizedBox(height: 16),
            Text('Belum ada isi', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            SizedBox(height: 8),
            Text(
              'Tekan Tambah untuk membuat playlist atau upload video dari galeri.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white60),
            ),
          ],
        ),
      ),
    );
  }
}

Future<String?> askText(
  BuildContext context, {
  required String title,
  String initial = '',
  String hint = '',
}) {
  final ctrl = TextEditingController(text: initial);
  return showDialog<String>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: TextField(
        controller: ctrl,
        autofocus: true,
        decoration: InputDecoration(hintText: hint),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
        FilledButton(
          onPressed: () {
            final t = ctrl.text.trim();
            Navigator.pop(ctx, t.isEmpty ? null : t);
          },
          child: const Text('Simpan'),
        ),
      ],
    ),
  ).whenComplete(ctrl.dispose);
}

Future<bool> confirmDialog(BuildContext context, String title, String message) async {
  final res = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: Palette.vermilion),
          onPressed: () => Navigator.pop(ctx, true),
          child: const Text('Hapus'),
        ),
      ],
    ),
  );
  return res ?? false;
}
