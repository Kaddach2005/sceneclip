import 'dart:convert';

class SceneItem {
  String id;
  String narration;
  String caption;
  String visualPrompt;

  SceneItem({
    required this.id,
    required this.narration,
    String? caption,
    String? visualPrompt,
  })  : caption = caption ?? narration,
        visualPrompt = visualPrompt ?? '';

  factory SceneItem.fromJson(Map<String, dynamic> j) => SceneItem(
        id: j['id'] as String,
        narration: j['narration'] as String? ?? '',
        caption: j['caption'] as String? ?? '',
        visualPrompt: j['visualPrompt'] as String? ?? '',
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'narration': narration,
        'caption': caption,
        'visualPrompt': visualPrompt,
      };
}

class Project {
  String id;
  String name;
  String script;
  List<SceneItem> scenes;
  DateTime updatedAt;

  Project({
    required this.id,
    required this.name,
    required this.script,
    required this.scenes,
    DateTime? updatedAt,
  }) : updatedAt = updatedAt ?? DateTime.now();

  factory Project.fromJson(Map<String, dynamic> j) => Project(
        id: j['id'] as String,
        name: j['name'] as String? ?? 'مشروع',
        script: j['script'] as String? ?? '',
        scenes: (j['scenes'] as List<dynamic>? ?? [])
            .map((e) => SceneItem.fromJson(e as Map<String, dynamic>))
            .toList(),
        updatedAt: DateTime.tryParse(j['updatedAt'] as String? ?? '') ??
            DateTime.now(),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'script': script,
        'scenes': scenes.map((e) => e.toJson()).toList(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  static String encodeList(List<Project> items) =>
      jsonEncode(items.map((e) => e.toJson()).toList());

  static List<Project> decodeList(String raw) {
    if (raw.isEmpty) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((e) => Project.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}

class JobState {
  final String projectId;
  final String status; // idle|running|done|error
  final int progress; // 0-100
  final String message;
  final DateTime updatedAt;

  JobState({
    required this.projectId,
    required this.status,
    required this.progress,
    required this.message,
    DateTime? updatedAt,
  }) : updatedAt = updatedAt ?? DateTime.now();

  factory JobState.idle(String projectId) => JobState(
        projectId: projectId,
        status: 'idle',
        progress: 0,
        message: '',
      );

  factory JobState.fromJson(Map<String, dynamic> j) => JobState(
        projectId: j['projectId'] as String? ?? '',
        status: j['status'] as String? ?? 'idle',
        progress: j['progress'] as int? ?? 0,
        message: j['message'] as String? ?? '',
        updatedAt: DateTime.tryParse(j['updatedAt'] as String? ?? '') ??
            DateTime.now(),
      );

  Map<String, dynamic> toJson() => {
        'projectId': projectId,
        'status': status,
        'progress': progress,
        'message': message,
        'updatedAt': updatedAt.toIso8601String(),
      };
}
