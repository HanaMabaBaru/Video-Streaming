import 'package:flutter/material.dart';
import 'package:photo_manager/photo_manager.dart';

import '../library_controller.dart';
import '../theme.dart';

/// Memberi nama dan mengatur urutan sebelum upload.
class NameVideosScreen extends StatefulWidget {
  final List<AssetEntity> assets;
  final String? folderId;

  const NameVideosScreen({super.key, required this.assets, required this.folderId});

  @override
  State<NameVideosScreen> createState() => _NameVideosScreenState();
}

class _NameVideosScreenState extends State<NameVideosScreen> {
  late List<AssetEntity> _assets;
  late List<TextEditingController> _ctrls;
  bool _deleteAfter = true;
  bool _busy = false;
  int _done = 0;

  @override
  void initState() {
    super.initState();
    _assets = List.of(widget.assets);
    _ctrls = [
      for (final a in _assets) TextEditingController(text: _stripExt(a.title ?? 'Video')),
    ];
  }

  @override
  void dispose() {
    for (final c in _ctrls) {
      c.dispose();
    }
    super.dispose();
  }

  static String _stripExt(String s) {
    final i = s.lastIndexOf('.');
    return i > 0 ? s.substring(0, i) : s;
  }

  void _onReorder(int oldIndex, int newIndex) {
    if (_busy) return;
    setState(() {
      if (newIndex > oldIndex) newIndex -= 1;
      _assets.insert(newIndex, _assets.removeAt(oldIndex));
      _ctrls.insert(newIndex, _ctrls.removeAt(oldIndex));
    });
  }

  Future<void> _upload() async {
    setState(() {
      _busy = true;
      _done = 0;
    });

    final uploadedIds = <String>[];
    for (var i = 0; i < _assets.length; i++) {
      final asset = _assets[i];
      final file = await asset.originFile;
      final typed = _ctrls[i].text.trim();
      final name = typed.isEmpty ? _stripExt(asset.title ?? 'Video') : typed;

      if (file != null) {
        await library.importVideo(source: file, name: name, folderId: widget.folderId);
        uploadedIds.add(asset.id);
      }
      if (mounted) setState(() => _done = i + 1);
    }

    if (_deleteAfter && uploadedIds.isNotEmpty) {
      try {
        await PhotoManager.editor.deleteWithIds(uploadedIds);
      } catch (_) {
        // Pengguna menolak konfirmasi sistem: video tetap di galeri, salinan tetap di aplikasi.
      }
    }

    if (mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Beri nama video')),
      body: Column(
        children: [
          Expanded(
            child: ReorderableListView.builder(
              buildDefaultDragHandles: false,
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: _assets.length,
              onReorder: _onReorder,
              itemBuilder: (context, i) {
                final asset = _assets[i];
                return Padding(
                  key: ValueKey(asset.id),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  child: Row(
                    children: [
                      ReorderableDragStartListener(
                        index: i,
                        child: const Padding(
                          padding: EdgeInsets.only(right: 8),
                          child: Icon(Icons.drag_handle, color: Colors.white54),
                        ),
                      ),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: SizedBox(
                          width: 80,
                          height: 48,
                          child: AssetEntityImage(
                            asset,
                            isOriginal: false,
                            thumbnailSize: ThumbnailSize.square(200),
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: _ctrls[i],
                          enabled: !_busy,
                          decoration: InputDecoration(
                            labelText: 'Nama episode ${i + 1}',
                            isDense: true,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          Container(
            color: Palette.surface,
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    value: _deleteAfter,
                    onChanged: _busy ? null : (v) => setState(() => _deleteAfter = v),
                    title: const Text('Hapus dari galeri setelah diupload'),
                    subtitle: const Text('Video tetap tersimpan di aplikasi ini'),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: _busy ? null : _upload,
                      icon: const Icon(Icons.cloud_upload_outlined),
                      label: Text(
                        _busy
                            ? 'Mengupload $_done/${_assets.length}...'
                            : 'Upload ${_assets.length} video',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
