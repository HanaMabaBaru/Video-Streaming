class Folder {
  final String id;
  String name;
  final String? parentId;
  String? coverPath; // path relatif di dalam folder penyimpanan aplikasi
  int order;

  Folder({
    required this.id,
    required this.name,
    this.parentId,
    this.coverPath,
    required this.order,
  });

  factory Folder.fromJson(Map<String, dynamic> j) => Folder(
        id: j['id'] as String,
        name: j['name'] as String,
        parentId: j['parentId'] as String?,
        coverPath: j['coverPath'] as String?,
        order: (j['order'] as int?) ?? 0,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'parentId': parentId,
        'coverPath': coverPath,
        'order': order,
      };
}

class VideoItem {
  final String id;
  String name;
  final String filePath; // path relatif
  final String? folderId;
  int order;

  VideoItem({
    required this.id,
    required this.name,
    required this.filePath,
    this.folderId,
    required this.order,
  });

  factory VideoItem.fromJson(Map<String, dynamic> j) => VideoItem(
        id: j['id'] as String,
        name: j['name'] as String,
        filePath: j['filePath'] as String,
        folderId: j['folderId'] as String?,
        order: (j['order'] as int?) ?? 0,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'filePath': filePath,
        'folderId': folderId,
        'order': order,
      };
}

/// Satu baris di dalam playlist: bisa folder atau video.
class Entry {
  final Folder? folder;
  final VideoItem? video;

  Entry.folder(Folder f)
      : folder = f,
        video = null;

  Entry.video(VideoItem v)
      : folder = null,
        video = v;

  bool get isFolder => folder != null;
  int get order => folder?.order ?? video!.order;
  String get key => folder?.id ?? video!.id;
}
