import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';
import 'package:video_thumbnail/video_thumbnail.dart';

import 'models.dart';

/// Instance global. Dipakai langsung oleh semua layar.
final library = LibraryController();

class LibraryController extends ChangeNotifier {
  static const _uuid = Uuid();

  late Directory _root;
  List<Folder> _folders = [];
  List<VideoItem> _videos = [];
  final Map<String, Uint8List?> _thumbs = {};

  Future<void> init() async {
    final docs = await getApplicationDocumentsDirectory();
    _root = Directory(p.join(docs.path, 'anime_vault'));
    await Directory(p.join(_root.path, 'videos')).create(recursive: true);
    await Directory(p.join(_root.path, 'covers')).create(recursive: true);

    if (await _index.exists()) {
      final data = jsonDecode(await _index.readAsString()) as Map<String, dynamic>;
      _folders = (data['folders'] as List)
          .map((e) => Folder.fromJson(e as Map<String, dynamic>))
          .toList();
      _videos = (data['videos'] as List)
          .map((e) => VideoItem.fromJson(e as Map<String, dynamic>))
          .toList();
    }
  }

  File get _index => File(p.join(_root.path, 'library.json'));

  String resolve(String relative) => p.join(_root.path, relative);

  Folder? folderById(String? id) {
    if (id == null) return null;
    for (final f in _folders) {
      if (f.id == id) return f;
    }
    return null;
  }

  /// Isi sebuah playlist (folder + video), sudah diurutkan.
  List<Entry> childrenOf(String? parentId) {
    final list = <Entry>[
      for (final f in _folders)
        if (f.parentId == parentId) Entry.folder(f),
      for (final v in _videos)
        if (v.folderId == parentId) Entry.video(v),
    ];
    list.sort((a, b) => a.order.compareTo(b.order));
    return list;
  }

  Future<void> _save() async {
    final data = {
      'folders': _folders.map((f) => f.toJson()).toList(),
      'videos': _videos.map((v) => v.toJson()).toList(),
    };
    await _index.writeAsString(jsonEncode(data));
    notifyListeners();
  }

  // ---------- Playlist ----------

  Future<void> createFolder(String name, String? parentId) async {
    _folders.add(Folder(
      id: _uuid.v4(),
      name: name,
      parentId: parentId,
      order: childrenOf(parentId).length,
    ));
    await _save();
  }

  Future<void> renameFolder(Folder f, String name) async {
    f.name = name;
    await _save();
  }

  Future<void> setFolderCover(Folder f, File source) async {
    final rel = 'covers/${f.id}${_ext(source.path, '.jpg')}';
    if (f.coverPath != null) await _deleteRel(f.coverPath!);
    await source.copy(resolve(rel));
    f.coverPath = rel;
    await _save();
  }

  Future<void> deleteFolder(Folder f) async {
    final ids = <String>{f.id, ..._descendantFolderIds(f.id)};

    for (final v in _videos.where((v) => ids.contains(v.folderId)).toList()) {
      await _deleteRel(v.filePath);
    }
    _videos.removeWhere((v) => ids.contains(v.folderId));

    for (final fo in _folders.where((x) => ids.contains(x.id)).toList()) {
      if (fo.coverPath != null) await _deleteRel(fo.coverPath!);
    }
    _folders.removeWhere((x) => ids.contains(x.id));
    await _save();
  }

  List<String> _descendantFolderIds(String id) {
    final result = <String>[];
    final queue = [id];
    while (queue.isNotEmpty) {
      final cur = queue.removeLast();
      for (final f in _folders) {
        if (f.parentId == cur) {
          result.add(f.id);
          queue.add(f.id);
        }
      }
    }
    return result;
  }

  // ---------- Video ----------

  Future<void> importVideo({
    required File source,
    required String name,
    String? folderId,
  }) async {
    final id = _uuid.v4();
    final rel = 'videos/$id${_ext(source.path, '.mp4')}';
    await source.copy(resolve(rel));
    _videos.add(VideoItem(
      id: id,
      name: name,
      filePath: rel,
      folderId: folderId,
      order: childrenOf(folderId).length,
    ));
    await _save();
  }

  Future<void> renameVideo(VideoItem v, String name) async {
    v.name = name;
    await _save();
  }

  Future<void> deleteVideo(VideoItem v) async {
    await _deleteRel(v.filePath);
    _thumbs.remove(v.id);
    _videos.remove(v);
    await _save();
  }

  Future<Uint8List?> thumbnailFor(VideoItem v) async {
    if (_thumbs.containsKey(v.id)) return _thumbs[v.id];
    try {
      final data = await VideoThumbnail.thumbnailData(
        video: resolve(v.filePath),
        imageFormat: ImageFormat.JPEG,
        maxWidth: 256,
        quality: 70,
      );
      _thumbs[v.id] = data;
      return data;
    } catch (_) {
      return null;
    }
  }

  // ---------- Urutan ----------

  /// Menyimpan urutan baru. Semua item di [ordered] berada di playlist yang sama.
  Future<void> reorder(List<Entry> ordered) async {
    for (var i = 0; i < ordered.length; i++) {
      final e = ordered[i];
      if (e.isFolder) {
        e.folder!.order = i;
      } else {
        e.video!.order = i;
      }
    }
    await _save();
  }

  // ---------- Util ----------

  String _ext(String path, String fallback) {
    final e = p.extension(path);
    return e.isEmpty ? fallback : e;
  }

  Future<void> _deleteRel(String rel) async {
    final f = File(resolve(rel));
    if (await f.exists()) await f.delete();
  }
}
