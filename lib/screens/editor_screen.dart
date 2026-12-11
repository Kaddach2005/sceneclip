import 'package:flutter/material.dart';
import '../main.dart';
import '../models/project.dart';
import '../services/storage_service.dart';
import 'timeline_screen.dart';

class EditorScreen extends StatefulWidget {
  final String projectId;
  const EditorScreen({super.key, required this.projectId});

  @override
  State<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends State<EditorScreen> {
  final _storage = StorageService();
  Project? _project;
  final _scriptCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final list = await _storage.loadProjects();
    Project? p;
    for (final e in list) { if (e.id == widget.projectId) { p = e; break; } }
    if (!mounted) return;
    setState(() {
      _project = p;
      _scriptCtrl.text = p?.script ?? '';
      _nameCtrl.text = p?.name ?? '';
      _loading = false;
    });
  }

  Future<void> _save() async {
    final p = _project;
    if (p == null) return;
    p.name = _nameCtrl.text.trim().isEmpty ? L10n.of(context).t('untitled') : _nameCtrl.text.trim();
    p.script = _scriptCtrl.text;
    await _storage.upsertProject(p);
    if (mounted) setState(() {});
  }

  Future<void> _splitFromScript() async {
    final p = _project;
    if (p == null) return;
    p.script = _scriptCtrl.text;
    final scenes = StorageService.splitScript(p.script);
    setState(() {
      p.scenes = scenes;
    });
    await _save();
  }

  Future<void> _openTimeline() async {
    await _save();
    if (!mounted || _project == null) return;
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => TimelineScreen(projectId: _project!.id)),
    );
    await _load();
  }

  void _reorder(int oldIndex, int newIndex) {
    final p = _project;
    if (p == null) return;
    setState(() {
      if (newIndex > oldIndex) newIndex -= 1;
      final item = p.scenes.removeAt(oldIndex);
      p.scenes.insert(newIndex, item);
    });
    _save();
  }

  void _mergeNext(int index) {
    final p = _project;
    if (p == null || index >= p.scenes.length - 1) return;
    final a = p.scenes[index];
    final b = p.scenes[index + 1];
    setState(() {
      a.narration = '${a.narration}\n${b.narration}'.trim();
      a.caption = a.caption.isEmpty ? b.caption : a.caption;
      a.visualPrompt = a.visualPrompt.isEmpty ? b.visualPrompt : a.visualPrompt;
      p.scenes.removeAt(index + 1);
    });
    _save();
  }

  void _splitScene(int index) {
    final p = _project;
    if (p == null) return;
    final s = p.scenes[index];
    final text = s.narration.trim();
    if (text.isEmpty) return;
    final lines = text.split('\n').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
    String first;
    String second;
    if (lines.length >= 2) {
      final mid = (lines.length / 2).ceil();
      first = lines.sublist(0, mid).join('\n');
      second = lines.sublist(mid).join('\n');
    } else {
      // split by sentence or half chars
      final parts = text.split(RegExp(r'(?<=[\.!\؟\n])\s+'));
      if (parts.length >= 2) {
        final mid = (parts.length / 2).ceil();
        first = parts.sublist(0, mid).join(' ');
        second = parts.sublist(mid).join(' ');
      } else {
        final mid = (text.length ~/ 2).clamp(1, (text.length - 1).clamp(1, text.length)).toInt();
        first = text.substring(0, mid).trim();
        second = text.substring(mid).trim();
      }
    }
    if (second.isEmpty) return;
    setState(() {
      s.narration = first;
      s.caption = first.split('\n').first;
      final newScene = SceneItem(
        id: StorageService.newId(),
        narration: second,
        caption: second.split('\n').first,
        visualPrompt: s.visualPrompt,
      );
      p.scenes.insert(index + 1, newScene);
    });
    _save();
  }

  void _deleteScene(int index) {
    final p = _project;
    if (p == null) return;
    setState(() => p.scenes.removeAt(index));
    _save();
  }

  Future<void> _editScene(int index) async {
    final p = _project;
    if (p == null) return;
    final t = L10n.of(context);
    final s = p.scenes[index];
    final narration = TextEditingController(text: s.narration);
    final caption = TextEditingController(text: s.caption);
    final prompt = TextEditingController(text: s.visualPrompt);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('${t.t('scene')} ${index + 1}'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: narration,
                maxLines: 4,
                decoration: InputDecoration(
                  labelText: t.t('narration'),
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: caption,
                maxLines: 2,
                decoration: InputDecoration(
                  labelText: t.t('caption'),
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: prompt,
                maxLines: 2,
                decoration: InputDecoration(
                  labelText: t.t('visual_prompt'),
                  border: const OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(t.t('cancel'))),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(t.t('save'))),
        ],
      ),
    );
    if (ok == true) {
      setState(() {
        s.narration = narration.text.trim();
        s.caption = caption.text.trim();
        s.visualPrompt = prompt.text.trim();
      });
      await _save();
    }
  }

  @override
  void dispose() {
    _scriptCtrl.dispose();
    _nameCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final p = _project;
    return Scaffold(
      appBar: AppBar(
        title: Text(t.t('scenes')),
        actions: [
          IconButton(
            icon: const Icon(Icons.movie_filter_outlined),
            tooltip: t.t('timeline'),
            onPressed: _openTimeline,
          ),
          IconButton(
            icon: const Icon(Icons.save_outlined),
            tooltip: t.t('save'),
            onPressed: () async {
              await _save();
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(t.t('save'))),
                );
              }
            },
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : p == null
              ? const Center(child: Text('Not found'))
              : Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
                      child: TextField(
                        controller: _nameCtrl,
                        decoration: InputDecoration(
                          labelText: t.t('project_name'),
                          border: const OutlineInputBorder(),
                        ),
                        onChanged: (_) => _save(),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
                      child: TextField(
                        controller: _scriptCtrl,
                        maxLines: 5,
                        decoration: InputDecoration(
                          labelText: t.t('script'),
                          hintText: t.t('paste_script'),
                          alignLabelWithHint: true,
                          border: const OutlineInputBorder(),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
                      child: Row(
                        children: [
                          Expanded(
                            child: FilledButton.icon(
                              onPressed: _splitFromScript,
                              icon: const Icon(Icons.auto_fix_high),
                              label: Text(t.t('split_scenes')),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              '${t.t('scenes')}: ${p.scenes.length}  •  ${t.t('reorder_hint')}',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1),
                    Expanded(
                      child: p.scenes.isEmpty
                          ? Center(
                              child: Padding(
                                padding: const EdgeInsets.all(24),
                                child: Text(t.t('no_scenes'), textAlign: TextAlign.center),
                              ),
                            )
                          : ReorderableListView.builder(
                              padding: const EdgeInsets.all(12),
                              itemCount: p.scenes.length,
                              onReorder: _reorder,
                              buildDefaultDragHandles: true,
                              itemBuilder: (context, index) {
                                final s = p.scenes[index];
                                return Card(
                                  key: ValueKey(s.id),
                                  margin: const EdgeInsets.only(bottom: 10),
                                  child: Padding(
                                    padding: const EdgeInsets.all(12),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            CircleAvatar(
                                              radius: 14,
                                              child: Text('${index + 1}'),
                                            ),
                                            const SizedBox(width: 8),
                                            Expanded(
                                              child: Text(
                                                '${t.t('scene')} ${index + 1}',
                                                style: Theme.of(context).textTheme.titleMedium,
                                              ),
                                            ),
                                            IconButton(
                                              icon: const Icon(Icons.edit_outlined),
                                              onPressed: () => _editScene(index),
                                              tooltip: t.t('save'),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          s.narration,
                                          maxLines: 3,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          '${t.t('caption')}: ${s.caption}',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: Theme.of(context).textTheme.bodySmall,
                                        ),
                                        Text(
                                          '${t.t('visual_prompt')}: ${s.visualPrompt}',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: Theme.of(context).textTheme.bodySmall,
                                        ),
                                        const SizedBox(height: 8),
                                        Wrap(
                                          spacing: 8,
                                          runSpacing: 4,
                                          children: [
                                            OutlinedButton.icon(
                                              onPressed: () => _splitScene(index),
                                              icon: const Icon(Icons.call_split, size: 18),
                                              label: Text(t.t('split_here')),
                                            ),
                                            OutlinedButton.icon(
                                              onPressed: index < p.scenes.length - 1
                                                  ? () => _mergeNext(index)
                                                  : null,
                                              icon: const Icon(Icons.merge_type, size: 18),
                                              label: Text(t.t('merge_next')),
                                            ),
                                            TextButton.icon(
                                              onPressed: () => _deleteScene(index),
                                              icon: const Icon(Icons.delete_outline, size: 18),
                                              label: Text(t.t('delete')),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                ),
    );
  }
}
