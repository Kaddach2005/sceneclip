import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import '../main.dart';
import '../models/project.dart';
import '../services/storage_service.dart';
import 'editor_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _storage = StorageService();
  List<Project> _projects = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final items = await _storage.loadProjects();
    if (!mounted) return;
    setState(() {
      _projects = items;
      _loading = false;
    });
  }

  Future<void> _createProject({String? initialScript, String? name}) async {
    final t = L10n.of(context);
    final nameCtrl = TextEditingController(text: name ?? '');
    final scriptCtrl = TextEditingController(text: initialScript ?? '');
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(t.t('new_project')),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: InputDecoration(labelText: t.t('project_name')),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: scriptCtrl,
                maxLines: 6,
                decoration: InputDecoration(
                  labelText: t.t('script'),
                  hintText: t.t('paste_script'),
                  alignLabelWithHint: true,
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                t.t('auto_split_hint'),
                style: Theme.of(ctx).textTheme.bodySmall,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(t.t('cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(t.t('create')),
          ),
        ],
      ),
    );
    if (result != true) return;
    final script = scriptCtrl.text.trim();
    final project = Project(
      id: StorageService.newId(),
      name: nameCtrl.text.trim().isEmpty ? t.t('untitled') : nameCtrl.text.trim(),
      script: script,
      scenes: StorageService.splitScript(script),
    );
    await _storage.upsertProject(project);
    await _load();
    if (!mounted) return;
    _openProject(project);
  }

  Future<void> _importTxt() async {
    final picked = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['txt'],
    );
    if (picked == null || picked.files.isEmpty) return;
    final file = picked.files.single;
    String content = '';
    if (file.path != null) {
      content = await File(file.path!).readAsString();
    } else if (file.bytes != null) {
      content = String.fromCharCodes(file.bytes!);
    }
    final name = (file.name).replaceAll(RegExp(r'\.txt$', caseSensitive: false), '');
    await _createProject(initialScript: content, name: name);
  }

  Future<void> _openProject(Project project) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => EditorScreen(projectId: project.id)),
    );
    await _load();
  }

  Future<void> _deleteProject(Project p) async {
    final t = L10n.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(t.t('delete')),
        content: Text(t.t('confirm_delete')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(t.t('no'))),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(t.t('yes'))),
        ],
      ),
    );
    if (ok == true) {
      await _storage.deleteProject(p.id);
      await _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(t.t('app_title')),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            tooltip: t.t('settings'),
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SettingsScreen()),
              );
              setState(() {}); // refresh locale labels
            },
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _projects.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      t.t('no_projects'),
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(12),
                  itemCount: _projects.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, i) {
                    final p = _projects[i];
                    return Card(
                      child: ListTile(
                        title: Text(p.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                        subtitle: Text(
                          '${t.t('scene_count')}: ${p.scenes.length} • ${_fmtDate(p.updatedAt)}',
                        ),
                        leading: const Icon(Icons.movie_edit),
                        onTap: () => _openProject(p),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () => _deleteProject(p),
                        ),
                      ),
                    );
                  },
                ),
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FloatingActionButton.extended(
            heroTag: 'import',
            onPressed: _importTxt,
            icon: const Icon(Icons.upload_file),
            label: Text(t.t('import_txt')),
          ),
          const SizedBox(height: 12),
          FloatingActionButton.extended(
            heroTag: 'new',
            onPressed: () => _createProject(),
            icon: const Icon(Icons.add),
            label: Text(t.t('new_project')),
          ),
        ],
      ),
    );
  }

  String _fmtDate(DateTime d) {
    final local = d.toLocal();
    String two(int n) => n.toString().padLeft(2, '0');
    return '${local.year}-${two(local.month)}-${two(local.day)} ${two(local.hour)}:${two(local.minute)}';
  }
}
