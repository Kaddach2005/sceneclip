import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../models/project.dart';

class StorageService {
  static const _projectsKey = 'projects_v1';
  static const _jobKeyPrefix = 'job_v1_';
  static const _localeKey = 'locale_v1';
  static const _uuid = Uuid();

  Future<List<Project>> loadProjects() async {
    final sp = await SharedPreferences.getInstance();
    return Project.decodeList(sp.getString(_projectsKey) ?? '');
  }

  Future<void> saveProjects(List<Project> projects) async {
    final sp = await SharedPreferences.getInstance();
    // sort newest first
    projects.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    await sp.setString(_projectsKey, Project.encodeList(projects));
  }

  Future<Project> upsertProject(Project project) async {
    final list = await loadProjects();
    final idx = list.indexWhere((p) => p.id == project.id);
    project.updatedAt = DateTime.now();
    if (idx >= 0) {
      list[idx] = project;
    } else {
      list.insert(0, project);
    }
    await saveProjects(list);
    return project;
  }

  Future<void> deleteProject(String id) async {
    final list = await loadProjects();
    list.removeWhere((p) => p.id == id);
    await saveProjects(list);
    final sp = await SharedPreferences.getInstance();
    await sp.remove('$_jobKeyPrefix$id');
  }

  Future<JobState> loadJob(String projectId) async {
    final sp = await SharedPreferences.getInstance();
    final raw = sp.getString('$_jobKeyPrefix$projectId');
    if (raw == null || raw.isEmpty) return JobState.idle(projectId);
    try {
      return JobState.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return JobState.idle(projectId);
    }
  }

  Future<void> saveJob(JobState job) async {
    final sp = await SharedPreferences.getInstance();
    await sp.setString('$_jobKeyPrefix${job.projectId}', jsonEncode(job.toJson()));
  }

  Future<String?> loadLocale() async {
    final sp = await SharedPreferences.getInstance();
    return sp.getString(_localeKey);
  }

  Future<void> saveLocale(String code) async {
    final sp = await SharedPreferences.getInstance();
    await sp.setString(_localeKey, code);
  }

  static String newId() => _uuid.v4();

  static List<SceneItem> splitScript(String script) {
    // Split by one or more blank lines. Trim whitespace.
    final normalized = script.replaceAll('\r\n', '\n').trim();
    if (normalized.isEmpty) return [];
    final parts = normalized.split(RegExp(r'\n\s*\n+'));
    final scenes = <SceneItem>[];
    for (final part in parts) {
      final text = part.trim();
      if (text.isEmpty) continue;
      scenes.add(SceneItem(
        id: _uuid.v4(),
        narration: text,
        caption: _firstLine(text),
        visualPrompt: _suggestPrompt(text),
      ));
    }
    return scenes;
  }

  static String _firstLine(String text) {
    final line = text.split('\n').first.trim();
    return line.length > 80 ? '${line.substring(0, 80)}…' : line;
  }

  static String _suggestPrompt(String text) {
    // Simple mock prompt: take first 12 words as a visual hint.
    final words = text.replaceAll('\n', ' ').split(RegExp(r'\s+'));
    final take = words.take(12).join(' ');
    return 'Cinematic visual for: $take';
  }
}
