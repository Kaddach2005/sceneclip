import 'dart:async';
import 'package:flutter/material.dart';
import '../main.dart';
import '../models/project.dart';
import '../services/notification_service.dart';
import '../services/storage_service.dart';

class TimelineScreen extends StatefulWidget {
  final String projectId;
  const TimelineScreen({super.key, required this.projectId});

  @override
  State<TimelineScreen> createState() => _TimelineScreenState();
}

class _TimelineScreenState extends State<TimelineScreen> {
  final _storage = StorageService();
  Project? _project;
  JobState? _job;
  bool _loading = true;
  Timer? _timer;
  bool _running = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final projects = await _storage.loadProjects();
    Project? p;
    for (final e in projects) { if (e.id == widget.projectId) { p = e; break; } }
    final job = await _storage.loadJob(widget.projectId);
    if (!mounted) return;
    setState(() {
      _project = p;
      _job = job;
      _loading = false;
    });
    // If job was running when app/screen was closed, resume it.
    if (job.status == 'running') {
      _startMock(resumeFrom: job.progress);
    }
  }

  Future<void> _startMock({int resumeFrom = 0}) async {
    if (_running) return;
    final p = _project;
    if (p == null) return;
    _timer?.cancel();
    setState(() {
      _running = true;
      _job = JobState(
        projectId: p.id,
        status: 'running',
        progress: resumeFrom.clamp(0, 99).toInt(),
        message: 'mock',
      );
    });
    await _storage.saveJob(_job!);

    _timer = Timer.periodic(const Duration(milliseconds: 700), (timer) async {
      if (!mounted) {
        timer.cancel();
        return;
      }
      final current = _job?.progress ?? 0;
      final next = (current + 7).clamp(0, 100).toInt();
      final done = next >= 100;
      final job = JobState(
        projectId: p.id,
        status: done ? 'done' : 'running',
        progress: next,
        message: done ? 'done' : 'running',
      );
      setState(() {
        _job = job;
        if (done) _running = false;
      });
      await _storage.saveJob(job);
      if (done) {
        timer.cancel();
        final t = L10n.of(context);
        await NotificationService().showDone(
          title: t.t('job_done_title'),
          body: t.t('job_done_body'),
        );
      }
    });
  }

  @override
  void dispose() {
    // Save interrupted state so it can resume after app is closed.
    final job = _job;
    if (_running && job != null && job.status == 'running') {
      final interrupted = JobState(
        projectId: job.projectId,
        status: 'running', // keep as running so next open auto-resumes
        progress: job.progress,
        message: 'interrupted',
      );
      _storage.saveJob(interrupted);
    }
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final p = _project;
    final job = _job;
    return Scaffold(
      appBar: AppBar(title: Text(t.t('timeline'))),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : p == null
              ? const Center(child: Text('Not found'))
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(p.name, style: Theme.of(context).textTheme.titleLarge),
                            const SizedBox(height: 4),
                            Text('${t.t('scene_count')}: ${p.scenes.length}'),
                            const SizedBox(height: 12),
                            Text(t.t('mock_note')),
                            const SizedBox(height: 12),
                            if (job != null && job.status == 'running') ...[
                              LinearProgressIndicator(value: job.progress / 100),
                              const SizedBox(height: 8),
                              Text('${t.t('generating')} ${job.progress}%'),
                            ] else if (job != null && job.status == 'done') ...[
                              LinearProgressIndicator(value: 1),
                              const SizedBox(height: 8),
                              Text('${t.t('done')} ✅'),
                            ] else ...[
                              const LinearProgressIndicator(value: 0),
                              const SizedBox(height: 8),
                              Text('${t.t('generate')}'),
                            ],
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: FilledButton.icon(
                                    onPressed: (_running || p.scenes.isEmpty)
                                        ? null
                                        : () => _startMock(resumeFrom: 0),
                                    icon: const Icon(Icons.play_arrow),
                                    label: Text(job?.status == 'running'
                                        ? t.t('generating')
                                        : t.t('generate')),
                                  ),
                                ),
                              ],
                            ),
                            if (job != null && job.status == 'running' && job.message == 'interrupted') ...[
                              const SizedBox(height: 8),
                              Text(t.t('job_interrupted'),
                                  style: TextStyle(color: Theme.of(context).colorScheme.error)),
                            ],
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(t.t('sample_result'), style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 8),
                    if (job != null && job.status == 'done')
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.asset(
                          'assets/images/sample_scene.png',
                          height: 200,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        ),
                      )
                    else
                      Container(
                        height: 200,
                        decoration: BoxDecoration(
                          color: Colors.black12,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.black26),
                        ),
                        child: Center(child: Text(t.t('mock_note'), textAlign: TextAlign.center)),
                      ),
                    const SizedBox(height: 16),
                    Text(t.t('timeline'), style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 8),
                    if (p.scenes.isEmpty)
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text(t.t('no_scenes')),
                      )
                    else
                      ...p.scenes.asMap().entries.map((entry) {
                        final i = entry.key;
                        final s = entry.value;
                        final isDone = (job?.status == 'done') ||
                            ((job?.status == 'running') &&
                                ((i + 1) / p.scenes.length * 100) <= (job?.progress ?? 0));
                        return Card(
                          margin: const EdgeInsets.only(bottom: 10),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: isDone ? Colors.green : Colors.grey.shade300,
                              foregroundColor: isDone ? Colors.white : Colors.black87,
                              child: isDone ? const Icon(Icons.check, size: 18) : Text('${i + 1}'),
                            ),
                            title: Text(s.caption.isEmpty ? '${t.t('scene')} ${i + 1}' : s.caption,
                                maxLines: 1, overflow: TextOverflow.ellipsis),
                            subtitle: Text(s.narration, maxLines: 2, overflow: TextOverflow.ellipsis),
                            trailing: const Icon(Icons.image_outlined),
                          ),
                        );
                      }),
                  ],
                ),
    );
  }
}
