import 'package:flutter/material.dart';
import 'package:photo_manager/photo_manager.dart';

import '../theme.dart';
import '../widgets/common.dart';
import 'name_videos_screen.dart';

class GalleryPickerScreen extends StatefulWidget {
  final String? folderId;

  const GalleryPickerScreen({super.key, required this.folderId});

  @override
  State<GalleryPickerScreen> createState() => _GalleryPickerScreenState();
}

class _GalleryPickerScreenState extends State<GalleryPickerScreen> {
  List<AssetEntity> _assets = [];
  final List<AssetEntity> _picked = []; // urutan pilih = urutan awal upload
  bool _loading = true;
  bool _denied = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final perm = await PhotoManager.requestPermissionExtend();
    if (perm != PermissionState.authorized && perm != PermissionState.limited) {
      if (!mounted) return;
      setState(() {
        _denied = true;
        _loading = false;
      });
      return;
    }
    final paths = await PhotoManager.getAssetPathList(type: RequestType.video, onlyAll: true);
    final list = paths.isEmpty
        ? <AssetEntity>[]
        : await paths.first.getAssetListPaged(page: 0, size: 500);
    if (!mounted) return;
    setState(() {
      _assets = list;
      _loading = false;
    });
  }

  Future<void> _next() async {
    final ok = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => NameVideosScreen(
          assets: List.of(_picked),
          folderId: widget.folderId,
        ),
      ),
    );
    if (ok == true && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_picked.isEmpty ? 'Pilih video' : '${_picked.length} dipilih'),
      ),
      floatingActionButton: _picked.isEmpty
          ? null
          : FloatingActionButton.extended(
              onPressed: _next,
              icon: const Icon(Icons.arrow_forward),
              label: const Text('Lanjut'),
            ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _denied
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'Izin galeri dibutuhkan untuk memilih video.',
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 12),
                        FilledButton(
                          onPressed: () => PhotoManager.openSetting(),
                          child: const Text('Buka pengaturan'),
                        ),
                      ],
                    ),
                  ),
                )
              : _assets.isEmpty
                  ? const Center(child: Text('Tidak ada video di galeri.'))
                  : GridView.builder(
                      padding: const EdgeInsets.only(bottom: 96),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        crossAxisSpacing: 2,
                        mainAxisSpacing: 2,
                      ),
                      itemCount: _assets.length,
                      itemBuilder: (_, i) {
                        final a = _assets[i];
                        final order = _picked.indexOf(a);
                        final selected = order >= 0;
                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              if (selected) {
                                _picked.removeAt(order);
                              } else {
                                _picked.add(a);
                              }
                            });
                          },
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              AssetEntityImage(
                                a,
                                isOriginal: false,
                                thumbnailSize: ThumbnailSize.square(300),
                                fit: BoxFit.cover,
                              ),
                              if (selected)
                                Container(color: Palette.darkCyan.withOpacity(0.45)),
                              Positioned(
                                left: 6,
                                bottom: 6,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: Colors.black54,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    fmtDuration(a.duration),
                                    style: const TextStyle(fontSize: 11),
                                  ),
                                ),
                              ),
                              Positioned(
                                top: 6,
                                right: 6,
                                child: CircleAvatar(
                                  radius: 12,
                                  backgroundColor:
                                      selected ? Palette.hunyadiYellow : Colors.black38,
                                  child: selected
                                      ? Text(
                                          '${order + 1}',
                                          style: const TextStyle(
                                            color: Colors.black,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 12,
                                          ),
                                        )
                                      : null,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
    );
  }
}
