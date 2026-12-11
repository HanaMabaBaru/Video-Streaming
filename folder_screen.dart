import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../library_controller.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/tiles.dart';
import 'gallery_picker_screen.dart';
import 'player_screen.dart';

class FolderScreen extends StatelessWidget {
  final String? folderId; // null = halaman utama

  const FolderScreen({super.key, required this.folderId});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: library,
      builder: (context, _) {
        final folder = library.folderById(folderId);
        final entries = library.childrenOf(folderId);
        final videos = [for (final e in entries) if (!e.isFolder) e.video!];

        return Scaffold(
          appBar: AppBar(
            title: Text(folder?.name ?? 'Koleksi Saya'),
            actions: folder == null
                ? null
                : [
                    IconButton(
                      icon: const Icon(Icons.more_vert),
                      onPressed: () => showFolderActions(context, folder, popAfter: true),
                    ),
                  ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => showAddSheet(context, folderId),
            icon: const Icon(Icons.add),
            label: const Text('Tambah'),
          ),
          body: Column(
            children: [
              if (folder != null)
                _FolderHeader(
                  folder: folder,
                  count: entries.length,
                  onChangeCover: () => pickCover(context, folder),
                  onAdd: () => showAddSheet(context, folder.id),
                ),
              Expanded(
                child: entries.isEmpty
                    ? const EmptyState()
                    : ReorderableListView.builder(
                        padding: const EdgeInsets.only(bottom: 96),
                        itemCount: entries.length,
                        onReorder: (oldIndex, newIndex) {
                          final list = List<Entry>.of(entries);
                          if (newIndex > oldIndex) newIndex -= 1;
                          list.insert(newIndex, list.removeAt(oldIndex));
                          library.reorder(list);
                        },
                        itemBuilder: (context, i) {
                          final e = entries[i];
                          if (e.isFolder) {
                            final f = e.folder!;
                            return FolderTile(
                              key: ValueKey(f.id),
                              folder: f,
                              count: library.childrenOf(f.id).length,
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(builder: (_) => FolderScreen(folderId: f.id)),
                              ),
                              onMore: () => showFolderActions(context, f, popAfter: false),
                            );
                          }
                          final v = e.video!;
                          return VideoTile(
                            key: ValueKey(v.id),
                            video: v,
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => PlayerScreen(
                                  playlist: videos,
                                  index: videos.indexOf(v),
                                ),
                              ),
                            ),
                            onMore: () => showVideoActions(context, v),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _FolderHeader extends StatelessWidget {
  final Folder folder;
  final int count;
  final VoidCallback onChangeCover;
  final VoidCallback onAdd;

  const _FolderHeader({
    required this.folder,
    required this.count,
    required this.onChangeCover,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    final base = coverColorFor(folder.id);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [base.withOpacity(0.5), Palette.bgBase],
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          CoverImage(relativePath: folder.coverPath, seed: folder.id, size: 130, radius: 10),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'PLAYLIST',
                  style: TextStyle(fontSize: 11, letterSpacing: 1.2, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 4),
                Text(
                  folder.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 4),
                Text('$count item', style: const TextStyle(color: Colors.white70)),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    OutlinedButton.icon(
                      onPressed: onChangeCover,
                      icon: const Icon(Icons.image_outlined, size: 18),
                      label: const Text('Ganti sampul'),
                    ),
                    FilledButton.icon(
                      onPressed: onAdd,
                      icon: const Icon(Icons.add, size: 18),
                      label: const Text('Tambah'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ---------- Aksi (dipakai beberapa layar) ----------

void showAddSheet(BuildContext context, String? folderId) {
  showModalBottomSheet(
    context: context,
    backgroundColor: Palette.surface,
    builder: (ctx) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.create_new_folder_outlined),
            title: const Text('Buat playlist baru'),
            onTap: () async {
              Navigator.pop(ctx);
              final name = await askText(context, title: 'Nama playlist', hint: 'Contoh: Naruto');
              if (name != null) await library.createFolder(name, folderId);
            },
          ),
          ListTile(
            leading: const Icon(Icons.video_library_outlined),
            title: const Text('Upload video dari galeri'),
            onTap: () {
              Navigator.pop(ctx);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => GalleryPickerScreen(folderId: folderId)),
              );
            },
          ),
        ],
      ),
    ),
  );
}

void showFolderActions(BuildContext context, Folder folder, {required bool popAfter}) {
  showModalBottomSheet(
    context: context,
    backgroundColor: Palette.surface,
    builder: (ctx) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.edit_outlined),
            title: const Text('Ganti nama'),
            onTap: () async {
              Navigator.pop(ctx);
              final name = await askText(context, title: 'Nama playlist', initial: folder.name);
              if (name != null) await library.renameFolder(folder, name);
            },
          ),
          ListTile(
            leading: const Icon(Icons.image_outlined),
            title: const Text('Ganti sampul'),
            onTap: () {
              Navigator.pop(ctx);
              pickCover(context, folder);
            },
          ),
          ListTile(
            leading: const Icon(Icons.delete_outline, color: Palette.vermilion),
            title: const Text('Hapus playlist', style: TextStyle(color: Palette.vermilion)),
            onTap: () async {
              Navigator.pop(ctx);
              final ok = await confirmDialog(
                context,
                'Hapus playlist "${folder.name}"?',
                'Semua isi di dalamnya ikut terhapus dari aplikasi ini.',
              );
              if (!ok) return;
              await library.deleteFolder(folder);
              if (popAfter && context.mounted) Navigator.pop(context);
            },
          ),
        ],
      ),
    ),
  );
}

void showVideoActions(BuildContext context, VideoItem video) {
  showModalBottomSheet(
    context: context,
    backgroundColor: Palette.surface,
    builder: (ctx) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.edit_outlined),
            title: const Text('Ganti nama'),
            onTap: () async {
              Navigator.pop(ctx);
              final name = await askText(context, title: 'Nama video', initial: video.name);
              if (name != null) await library.renameVideo(video, name);
            },
          ),
          ListTile(
            leading: const Icon(Icons.delete_outline, color: Palette.vermilion),
            title: const Text('Hapus dari aplikasi', style: TextStyle(color: Palette.vermilion)),
            onTap: () async {
              Navigator.pop(ctx);
              final ok = await confirmDialog(
                context,
                'Hapus "${video.name}"?',
                'Video akan dihapus dari aplikasi ini. Tidak mempengaruhi galeri.',
              );
              if (ok) await library.deleteVideo(video);
            },
          ),
        ],
      ),
    ),
  );
}

Future<void> pickCover(BuildContext context, Folder folder) async {
  final picked = await ImagePicker().pickImage(
    source: ImageSource.gallery,
    maxWidth: 1080,
    imageQuality: 85,
  );
  if (picked == null) return;
  await library.setFolderCover(folder, File(picked.path));
}
