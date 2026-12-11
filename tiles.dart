import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../library_controller.dart';
import '../models.dart';
import '../theme.dart';
import 'common.dart';

class FolderTile extends StatelessWidget {
  final Folder folder;
  final int count;
  final VoidCallback onTap;
  final VoidCallback onMore;

  const FolderTile({
    super.key,
    required this.folder,
    required this.count,
    required this.onTap,
    required this.onMore,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.fromLTRB(16, 4, 4, 4),
      leading: CoverImage(relativePath: folder.coverPath, seed: folder.id, size: 56),
      title: Text(
        folder.name,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      subtitle: Text('Playlist • $count item', style: const TextStyle(color: Colors.white60)),
      trailing: IconButton(icon: const Icon(Icons.more_vert), onPressed: onMore),
    );
  }
}

class VideoTile extends StatefulWidget {
  final VideoItem video;
  final VoidCallback onTap;
  final VoidCallback onMore;

  const VideoTile({
    super.key,
    required this.video,
    required this.onTap,
    required this.onMore,
  });

  @override
  State<VideoTile> createState() => _VideoTileState();
}

class _VideoTileState extends State<VideoTile> {
  late final Future<Uint8List?> _thumb;

  @override
  void initState() {
    super.initState();
    _thumb = library.thumbnailFor(widget.video);
  }

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: widget.onTap,
      contentPadding: const EdgeInsets.fromLTRB(16, 4, 4, 4),
      leading: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: SizedBox(
          width: 96,
          height: 56,
          child: FutureBuilder<Uint8List?>(
            future: _thumb,
            builder: (context, snap) {
              final data = snap.data;
              if (data != null) return Image.memory(data, fit: BoxFit.cover);
              return Container(
                color: Palette.surfaceHigh,
                child: const Icon(Icons.movie_outlined, color: Colors.white54),
              );
            },
          ),
        ),
      ),
      title: Text(
        widget.video.name,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      subtitle: const Text('Video', style: TextStyle(color: Colors.white60)),
      trailing: IconButton(icon: const Icon(Icons.more_vert), onPressed: widget.onMore),
    );
  }
}
