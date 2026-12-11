import 'dart:io';

import 'package:chewie/chewie.dart';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import '../library_controller.dart';
import '../models.dart';
import '../theme.dart';

class PlayerScreen extends StatefulWidget {
  final List<VideoItem> playlist;
  final int index;

  const PlayerScreen({super.key, required this.playlist, required this.index});

  @override
  State<PlayerScreen> createState() => _PlayerScreenState();
}

class _PlayerScreenState extends State<PlayerScreen> {
  late int _index;
  VideoPlayerController? _vc;
  ChewieController? _cc;
  String? _error;
  bool _switching = false;

  @override
  void initState() {
    super.initState();
    _index = widget.index;
    _load(_index);
  }

  @override
  void dispose() {
    _cc?.dispose();
    _vc?.dispose();
    super.dispose();
  }

  Future<void> _load(int i) async {
    _switching = true;
    final oldCc = _cc;
    final oldVc = _vc;
    setState(() {
      _index = i;
      _cc = null;
      _vc = null;
      _error = null;
    });
    oldCc?.dispose();
    oldVc?.dispose();

    final video = widget.playlist[i];
    final vc = VideoPlayerController.file(File(library.resolve(video.filePath)));

    try {
      await vc.initialize();
    } catch (_) {
      await vc.dispose();
      if (!mounted) return;
      setState(() => _error = 'Video tidak bisa diputar.');
      _switching = false;
      return;
    }

    // Lanjut otomatis ke episode berikutnya saat selesai
    vc.addListener(() {
      final v = vc.value;
      if (!_switching &&
          v.isInitialized &&
          v.duration > Duration.zero &&
          v.position >= v.duration &&
          _index < widget.playlist.length - 1) {
        _load(_index + 1);
      }
    });

    final cc = ChewieController(
      videoPlayerController: vc,
      autoPlay: true,
      aspectRatio: vc.value.aspectRatio == 0 ? 16 / 9 : vc.value.aspectRatio,
      materialProgressColors: ChewieProgressColors(
        playedColor: Palette.darkCyan,
        handleColor: Palette.hunyadiYellow,
        bufferedColor: Colors.white24,
        backgroundColor: Colors.white12,
      ),
    );

    if (!mounted) {
      cc.dispose();
      vc.dispose();
      return;
    }
    _switching = false;
    setState(() {
      _vc = vc;
      _cc = cc;
    });
  }

  @override
  Widget build(BuildContext context) {
    final current = widget.playlist[_index];
    return Scaffold(
      appBar: AppBar(
        title: Text(current.name, maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
      body: Column(
        children: [
          AspectRatio(
            aspectRatio: 16 / 9,
            child: Container(
              color: Colors.black,
              child: _error != null
                  ? Center(child: Text(_error!))
                  : _cc == null
                      ? const Center(child: CircularProgressIndicator())
                      : Chewie(controller: _cc!),
            ),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Episode',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: widget.playlist.length,
              itemBuilder: (context, i) {
                final v = widget.playlist[i];
                final playing = i == _index;
                return ListTile(
                  selected: playing,
                  selectedTileColor: Palette.surfaceHigh,
                  leading: SizedBox(
                    width: 28,
                    child: Center(
                      child: playing
                          ? const Icon(Icons.graphic_eq, color: Palette.hunyadiYellow)
                          : Text('${i + 1}'),
                    ),
                  ),
                  title: Text(
                    v.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: playing ? Palette.hunyadiYellow : null,
                      fontWeight: playing ? FontWeight.bold : null,
                    ),
                  ),
                  onTap: playing ? null : () => _load(i),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
