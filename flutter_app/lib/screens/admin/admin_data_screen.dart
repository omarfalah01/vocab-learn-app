import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../models/exercise.dart';
import '../../models/level.dart';
import '../../models/section.dart';
import '../../providers/levels_provider.dart';
import '../../services/api_client.dart';
import '../../theme/app_theme.dart';
import '../../theme/responsive.dart';
import 'admin_exercise_fields.dart';
import 'admin_chat_steps_editor.dart';

/// Temporary in-app screen to add sections, levels, words, and exercises.
class AdminDataScreen extends ConsumerStatefulWidget {
  const AdminDataScreen({super.key});

  @override
  ConsumerState<AdminDataScreen> createState() => _AdminDataScreenState();
}

class _AdminDataScreenState extends ConsumerState<AdminDataScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final sectionsAsync = ref.watch(sectionsProvider);
    final colors = context.appColors;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: colors.barBackground,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        title: const Text('Add content'),
        bottom: TabBar(
          controller: _tabs,
          isScrollable: true,
          labelColor: AppColors.primary,
          unselectedLabelColor: colors.textHint,
          indicatorColor: AppColors.primary,
          tabs: const [
            Tab(text: 'Section'),
            Tab(text: 'Level'),
            Tab(text: 'Word'),
            Tab(text: 'Exercise'),
          ],
        ),
      ),
      body: sectionsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator(color: AppColors.primary)),
        error: (e, _) => Center(child: Text('$e')),
        data: (sections) => TabBarView(
          controller: _tabs,
          children: [
            _SectionForm(onSaved: _onSaved),
            _LevelForm(sections: sections, onSaved: _onSaved),
            _WordForm(sections: sections, onSaved: _onSaved),
            _ExerciseForm(sections: sections, onSaved: _onSaved),
          ],
        ),
      ),
    );
  }

  void _onSaved(String message) {
    ref.invalidate(sectionsProvider);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: AppColors.primary),
    );
  }
}

// ── Shared helpers ────────────────────────────────────────────────────────────

class _FormCard extends StatelessWidget {
  final List<Widget> children;
  const _FormCard({required this.children});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: EdgeInsets.fromLTRB(context.hPadding, 16, context.hPadding, 32),
      children: children,
    );
  }
}

class _Field extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final String? hint;
  final int maxLines;
  final TextInputType? keyboard;

  const _Field({
    required this.label,
    required this.controller,
    this.hint,
    this.maxLines = 1,
    this.keyboard,
  });

  static InputDecoration _decoration(BuildContext context, String label, String? hint) {
    final colors = context.appColors;
    return InputDecoration(
      labelText: label,
      hintText: hint,
      hintStyle: TextStyle(color: colors.textHint, fontWeight: FontWeight.w400),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        keyboardType: keyboard,
        style: TextStyle(color: colors.textPrimary),
        decoration: _decoration(context, label, hint),
      ),
    );
  }
}

class _SaveButton extends StatelessWidget {
  final String label;
  final bool loading;
  final VoidCallback? onPressed;

  const _SaveButton({required this.label, required this.loading, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: loading ? null : onPressed,
      child: loading
          ? const SizedBox(
              height: 22,
              width: 22,
              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
            )
          : Text(label),
    );
  }
}

Future<void> _submit({
  required BuildContext context,
  required VoidCallback onSuccess,
  required Future<void> Function() action,
}) async {
  try {
    await action();
    onSuccess();
  } on DioException catch (e) {
    final msg = e.response?.data is Map
        ? (e.response!.data as Map)['error']?.toString() ?? e.message
        : e.message;
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(msg ?? 'Request failed'), backgroundColor: AppColors.againText),
      );
    }
  } catch (e) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$e'), backgroundColor: AppColors.againText),
      );
    }
  }
}

class _LevelPicker extends StatelessWidget {
  final List<Section> sections;
  final int? sectionId;
  final int? levelId;
  final ValueChanged<int?> onSectionChanged;
  final ValueChanged<int?> onLevelChanged;

  const _LevelPicker({
    required this.sections,
    required this.sectionId,
    required this.levelId,
    required this.onSectionChanged,
    required this.onLevelChanged,
  });

  List<Level> get _levels {
    if (sectionId == null) return const [];
    for (final s in sections) {
      if (s.id == sectionId) return s.levels;
    }
    return const [];
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DropdownButtonFormField<int>(
          value: sectionId,
          decoration: const InputDecoration(labelText: 'Section'),
          items: sections
              .map((s) => DropdownMenuItem(value: s.id, child: Text('${s.title} (#${s.id})')))
              .toList(),
          onChanged: (v) {
            onSectionChanged(v);
            onLevelChanged(null);
          },
        ),
        const SizedBox(height: 14),
        DropdownButtonFormField<int>(
          value: levelId,
          decoration: const InputDecoration(labelText: 'Level'),
          items: _levels
              .map((l) => DropdownMenuItem(
                    value: l.id,
                    child: Text('${l.code} · ${l.name} (#${l.id})'),
                  ))
              .toList(),
          onChanged: onLevelChanged,
        ),
      ],
    );
  }
}

// ── Section form ──────────────────────────────────────────────────────────────

class _SectionForm extends ConsumerStatefulWidget {
  final ValueChanged<String> onSaved;
  const _SectionForm({required this.onSaved});

  @override
  ConsumerState<_SectionForm> createState() => _SectionFormState();
}

class _SectionFormState extends ConsumerState<_SectionForm> {
  final _slug = TextEditingController();
  final _title = TextEditingController();
  final _sort = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _slug.dispose();
    _title.dispose();
    _sort.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    await _submit(
      context: context,
      action: () async {
        setState(() => _loading = true);
        final result = await ref.read(apiClientProvider).adminCreateSection(
              slug: _slug.text.trim(),
              title: _title.text.trim(),
              sortOrder: int.tryParse(_sort.text.trim()) ?? 0,
            );
        widget.onSaved('Section saved (#${result['id']})');
        _slug.clear();
        _title.clear();
        _sort.clear();
      },
      onSuccess: () {},
    );
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return _FormCard(
      children: [
        Text('Create a section', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 16),
        _Field(label: 'Slug (unique)', controller: _slug, hint: 'everyday-phrases'),
        _Field(label: 'Title', controller: _title, hint: 'Phrases for everyday chat'),
        _Field(label: 'Sort order', controller: _sort, hint: '1', keyboard: TextInputType.number),
        const SizedBox(height: 8),
        _SaveButton(label: 'Save section', loading: _loading, onPressed: _save),
      ],
    );
  }
}

// ── Level form ────────────────────────────────────────────────────────────────

class _LevelForm extends ConsumerStatefulWidget {
  final List<Section> sections;
  final ValueChanged<String> onSaved;
  const _LevelForm({required this.sections, required this.onSaved});

  @override
  ConsumerState<_LevelForm> createState() => _LevelFormState();
}

class _LevelFormState extends ConsumerState<_LevelForm> {
  int? _sectionId;
  final _code = TextEditingController();
  final _name = TextEditingController();
  final _sort = TextEditingController();
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    if (widget.sections.isNotEmpty) _sectionId = widget.sections.first.id;
  }

  @override
  void dispose() {
    _code.dispose();
    _name.dispose();
    _sort.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_sectionId == null) return;
    await _submit(
      context: context,
      action: () async {
        setState(() => _loading = true);
        final result = await ref.read(apiClientProvider).adminCreateLevel(
              sectionId: _sectionId!,
              code: _code.text.trim(),
              name: _name.text.trim(),
              sortOrder: int.tryParse(_sort.text.trim()) ?? 0,
            );
        widget.onSaved('Level saved (#${result['id']})');
        _code.clear();
        _name.clear();
        _sort.clear();
      },
      onSuccess: () {},
    );
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return _FormCard(
      children: [
        Text('Create a level', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 16),
        DropdownButtonFormField<int>(
          value: _sectionId,
          decoration: const InputDecoration(labelText: 'Section'),
          items: widget.sections
              .map((s) => DropdownMenuItem(value: s.id, child: Text('${s.title} (#${s.id})')))
              .toList(),
          onChanged: (v) => setState(() => _sectionId = v),
        ),
        const SizedBox(height: 14),
        _Field(label: 'Code', controller: _code, hint: 'A1 or 1'),
        _Field(label: 'Name', controller: _name, hint: 'Beginner'),
        _Field(label: 'Sort order', controller: _sort, hint: '1', keyboard: TextInputType.number),
        const SizedBox(height: 8),
        _SaveButton(label: 'Save level', loading: _loading, onPressed: _save),
      ],
    );
  }
}

// ── Word form ─────────────────────────────────────────────────────────────────

class _WordForm extends ConsumerStatefulWidget {
  final List<Section> sections;
  final ValueChanged<String> onSaved;
  const _WordForm({required this.sections, required this.onSaved});

  @override
  ConsumerState<_WordForm> createState() => _WordFormState();
}

class _WordFormState extends ConsumerState<_WordForm> {
  int? _sectionId;
  int? _levelId;
  String _mediaType = 'none';
  final _english = TextEditingController();
  final _kurdish = TextEditingController();
  final _phonetic = TextEditingController();
  final _pos = TextEditingController();
  final _enExample = TextEditingController();
  final _kuExample = TextEditingController();
  final _videoUrl = TextEditingController();
  final _audioUrl = TextEditingController();
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    if (widget.sections.isNotEmpty) {
      _sectionId = widget.sections.first.id;
      final levels = widget.sections.first.levels;
      if (levels.isNotEmpty) _levelId = levels.first.id;
    }
  }

  @override
  void dispose() {
    _english.dispose();
    _kurdish.dispose();
    _phonetic.dispose();
    _pos.dispose();
    _enExample.dispose();
    _kuExample.dispose();
    _videoUrl.dispose();
    _audioUrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_levelId == null) return;
    await _submit(
      context: context,
      action: () async {
        setState(() => _loading = true);
        final result = await ref.read(apiClientProvider).adminCreateWord(
              levelId: _levelId!,
              englishText: _english.text.trim(),
              kurdishText: _kurdish.text.trim(),
              phonetic: _phonetic.text.trim(),
              partOfSpeech: _pos.text.trim(),
              englishExample: _enExample.text.trim(),
              kurdishExample: _kuExample.text.trim(),
              mediaType: _mediaType,
              videoUrl: _videoUrl.text.trim(),
              audioUrl: _audioUrl.text.trim(),
            );
        widget.onSaved('Word saved (#${result['id']})');
        _english.clear();
        _kurdish.clear();
      },
      onSuccess: () {},
    );
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return _FormCard(
      children: [
        Text('Create a word', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 16),
        _LevelPicker(
          sections: widget.sections,
          sectionId: _sectionId,
          levelId: _levelId,
          onSectionChanged: (v) => setState(() => _sectionId = v),
          onLevelChanged: (v) => setState(() => _levelId = v),
        ),
        const SizedBox(height: 14),
        _Field(label: 'English *', controller: _english, hint: 'hello'),
        _Field(label: 'Kurdish *', controller: _kurdish, hint: 'سڵاو'),
        _Field(label: 'Phonetic', controller: _phonetic, hint: 'slaw'),
        _Field(label: 'Part of speech', controller: _pos, hint: 'noun'),
        _Field(label: 'English example', controller: _enExample, hint: 'Hello, friend!', maxLines: 2),
        _Field(label: 'Kurdish example', controller: _kuExample, hint: 'سڵاو، هاوڕێ!', maxLines: 2),
        DropdownButtonFormField<String>(
          value: _mediaType,
          decoration: const InputDecoration(labelText: 'Media type'),
          items: const [
            DropdownMenuItem(value: 'none', child: Text('none')),
            DropdownMenuItem(value: 'video', child: Text('video')),
            DropdownMenuItem(value: 'image', child: Text('image')),
          ],
          onChanged: (v) => setState(() => _mediaType = v ?? 'none'),
        ),
        const SizedBox(height: 14),
        _Field(
          label: 'Video URL',
          controller: _videoUrl,
          hint: 'http://192.168.1.139:3000/media/hello.mp4',
        ),
        _Field(label: 'Audio URL', controller: _audioUrl, hint: 'https://…'),
        const SizedBox(height: 8),
        _SaveButton(label: 'Save word', loading: _loading, onPressed: _save),
      ],
    );
  }
}

// ── Exercise form (multiple steps per level) ──────────────────────────────────

class _ExerciseForm extends ConsumerStatefulWidget {
  final List<Section> sections;
  final ValueChanged<String> onSaved;
  const _ExerciseForm({required this.sections, required this.onSaved});

  @override
  ConsumerState<_ExerciseForm> createState() => _ExerciseFormState();
}

class _ExerciseFormState extends ConsumerState<_ExerciseForm> {
  int? _sectionId;
  int? _levelId;
  bool _loading = false;
  final List<_ExerciseDraft> _drafts = [];

  @override
  void initState() {
    super.initState();
    if (widget.sections.isNotEmpty) {
      _sectionId = widget.sections.first.id;
      final levels = widget.sections.first.levels;
      if (levels.isNotEmpty) _levelId = levels.first.id;
    }
    _addExercise();
  }

  @override
  void dispose() {
    for (final d in _drafts) {
      d.dispose();
    }
    super.dispose();
  }

  void _reloadExercises() {
    final levelId = _levelId;
    if (levelId != null) {
      ref.invalidate(levelExercisesProvider(levelId));
    }
  }

  void _addExercise() {
    setState(() {
      _drafts.add(_ExerciseDraft());
    });
  }

  void _removeDraft(int index) {
    setState(() {
      _drafts[index].dispose();
      _drafts.removeAt(index);
    });
  }

  Future<void> _saveAllNew() async {
    if (_levelId == null) return;
    if (_drafts.isEmpty) return;

    final api = ref.read(apiClientProvider);
    var saved = 0;

    await _submit(
      context: context,
      action: () async {
        setState(() => _loading = true);
        for (var i = 0; i < _drafts.length; i++) {
          final draft = _drafts[i];
          final type = draft.type;
          Map<String, dynamic> data;
          try {
            data = buildExerciseData(type, draft.fieldValues);
          } catch (e) {
            throw FormatException('New exercise ${i + 1}: invalid data — $e');
          }
          final error = validateExerciseData(type, data);
          if (error != null) {
            throw FormatException('New exercise ${i + 1}: $error');
          }

          final wordId = int.tryParse(draft.wordId.text.trim());
          await api.adminCreateExercise(
            levelId: _levelId!,
            type: type,
            sortOrder: int.tryParse(draft.sortOrder.text.trim()) ?? (i + 1),
            data: data,
            wordId: wordId,
          );
          saved++;
        }
        widget.onSaved('Saved $saved new exercise${saved == 1 ? '' : 's'}');
        for (final d in _drafts) {
          d.dispose();
        }
        _drafts.clear();
        _addExercise();
        _reloadExercises();
      },
      onSuccess: () {},
    );
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    final levelId = _levelId;
    final existingAsync =
        levelId != null ? ref.watch(levelExercisesProvider(levelId)) : null;

    return ListView(
      padding: EdgeInsets.fromLTRB(context.hPadding, 16, context.hPadding, 32),
      children: [
        Text('Manage lesson exercises', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        Text(
          'Pick a level to view, edit, or remove its exercises. Add new ones below.',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 16),
        _LevelPicker(
          sections: widget.sections,
          sectionId: _sectionId,
          levelId: _levelId,
          onSectionChanged: (v) => setState(() => _sectionId = v),
          onLevelChanged: (v) {
            setState(() => _levelId = v);
            _reloadExercises();
          },
        ),
        const SizedBox(height: 24),
        if (levelId == null)
          const Text('Select a level to see its exercises.')
        else
          existingAsync!.when(
            loading: () => const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(child: CircularProgressIndicator(color: AppColors.primary)),
            ),
            error: (e, _) => Text('Could not load exercises: $e'),
            data: (exercises) {
              if (exercises.isEmpty) {
                return Text(
                  'No exercises in this level yet.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: context.appColors.textSecondary),
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Exercises in this level (${exercises.length})',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 12),
                  for (final ex in exercises) ...[
                    _SavedExerciseCard(
                      key: ValueKey('saved-${ex.id}'),
                      exercise: ex,
                      onSaved: (msg) {
                        widget.onSaved(msg);
                        _reloadExercises();
                      },
                    ),
                    const SizedBox(height: 16),
                  ],
                ],
              );
            },
          ),
        const SizedBox(height: 8),
        const Divider(height: 32),
        Text(
          'Add new exercises',
          style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 12),
        for (var i = 0; i < _drafts.length; i++) ...[
          _ExerciseDraftCard(
            index: i,
            draft: _drafts[i],
            canRemove: _drafts.length > 1,
            onRemove: () => _removeDraft(i),
            onChanged: () => setState(() {}),
          ),
          const SizedBox(height: 16),
        ],
        OutlinedButton.icon(
          onPressed: _loading ? null : _addExercise,
          icon: const Icon(Icons.add_circle_outline),
          label: const Text('Add more exercise'),
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 14),
            side: const BorderSide(color: AppColors.primary),
            foregroundColor: AppColors.primary,
          ),
        ),
        const SizedBox(height: 20),
        _SaveButton(
          label: 'Save new exercises (${_drafts.length})',
          loading: _loading,
          onPressed: _saveAllNew,
        ),
      ],
    );
  }
}

class _ExerciseDraft {
  String type = 'watch';
  final sortOrder = TextEditingController();
  final wordId = TextEditingController();
  final Map<String, TextEditingController> fields = {};

  _ExerciseDraft() {
    _setType('watch');
  }

  Map<String, String> get fieldValues =>
      fields.map((key, c) => MapEntry(key, c.text));

  void _setType(String newType, {Map<String, String>? values}) {
    type = newType;
    final oldFields = Map<String, TextEditingController>.from(fields);
    fields.clear();
    final populated = values ?? defaultFieldValues(newType);
    for (final def in exerciseFieldsByType[newType] ?? const []) {
      fields[def.key] = TextEditingController(text: populated[def.key] ?? '');
    }
    if (newType == 'chat_simulation') {
      ensureChatStepsField(fields, values: populated);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      for (final c in oldFields.values) {
        c.dispose();
      }
    });
  }

  void changeType(String newType) => _setType(newType);

  void dispose() {
    sortOrder.dispose();
    wordId.dispose();
    for (final c in fields.values) {
      c.dispose();
    }
  }
}

class _ExerciseDraftCard extends StatelessWidget {
  final int index;
  final _ExerciseDraft draft;
  final bool canRemove;
  final VoidCallback onRemove;
  final VoidCallback onChanged;

  const _ExerciseDraftCard({
    required this.index,
    required this.draft,
    required this.canRemove,
    required this.onRemove,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final fieldDefs = exerciseFieldsByType[draft.type] ?? const [];
    final colors = context.appColors;

    return Card(
      elevation: 0,
      color: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        side: BorderSide(color: colors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Text(
                  'Exercise ${index + 1}',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const Spacer(),
                if (canRemove)
                  IconButton(
                    onPressed: onRemove,
                    icon: const Icon(Icons.delete_outline, color: AppColors.againText),
                    tooltip: 'Remove',
                  ),
              ],
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              key: ValueKey('draft-type-${draft.type}-$index'),
              initialValue: draft.type,
              decoration: const InputDecoration(labelText: 'Exercise type'),
              items: exerciseTypes
                  .map((t) => DropdownMenuItem(value: t, child: Text(exerciseTypeLabel(t))))
                  .toList(),
              onChanged: (v) {
                if (v == null || v == draft.type) return;
                draft.changeType(v);
                onChanged();
              },
            ),
            const SizedBox(height: 14),
            _Field(
              label: 'Sort order in lesson',
              controller: draft.sortOrder,
              hint: '${index + 1}',
              keyboard: TextInputType.number,
            ),
            _Field(
              label: 'Word ID (optional)',
              controller: draft.wordId,
              hint: 'e.g. 12',
              keyboard: TextInputType.number,
            ),
            const SizedBox(height: 4),
            Text(
              'Content for this type',
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: colors.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: 10),
            if (draft.type == 'chat_simulation') ...[
              ChatStepsEditor(
                key: ObjectKey(draft.fields['steps']),
                stepsController: draft.fields['steps']!,
              ),
            ] else
              for (final def in fieldDefs)
                _Field(
                  label: def.label,
                  controller: draft.fields[def.key]!,
                  hint: def.hint.isNotEmpty ? def.hint : null,
                  maxLines: def.maxLines,
                ),
          ],
        ),
      ),
    );
  }
}

// ── Saved exercise editor ─────────────────────────────────────────────────────

class _SavedExerciseCard extends ConsumerStatefulWidget {
  final Exercise exercise;
  final ValueChanged<String> onSaved;

  const _SavedExerciseCard({super.key, required this.exercise, required this.onSaved});

  @override
  ConsumerState<_SavedExerciseCard> createState() => _SavedExerciseCardState();
}

class _SavedExerciseCardState extends ConsumerState<_SavedExerciseCard> {
  late String _type;
  late TextEditingController _sortOrder;
  late TextEditingController _wordId;
  late Map<String, TextEditingController> _fields;
  bool _saving = false;
  bool _deleting = false;

  @override
  void initState() {
    super.initState();
    _initFrom(widget.exercise);
  }

  @override
  void didUpdateWidget(covariant _SavedExerciseCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.exercise.id != widget.exercise.id) {
      final oldSortOrder = _sortOrder;
      final oldWordId = _wordId;
      final oldFields = _fields;
      _initFrom(widget.exercise);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        oldSortOrder.dispose();
        oldWordId.dispose();
        for (final c in oldFields.values) {
          c.dispose();
        }
      });
    }
  }

  void _initFrom(Exercise ex) {
    _type = ex.rawType;
    _sortOrder = TextEditingController(text: '${ex.sortOrder}');
    _wordId = TextEditingController(text: ex.wordId?.toString() ?? '');
    _fields = {};
    final values = exerciseDataToFieldValues(ex.rawType, ex.data);
    for (final def in exerciseFieldsByType[ex.rawType] ?? const []) {
      _fields[def.key] = TextEditingController(text: values[def.key] ?? '');
    }
    if (ex.rawType == 'chat_simulation') {
      ensureChatStepsField(_fields, values: values);
    }
  }

  void _disposeFields() {
    _sortOrder.dispose();
    _wordId.dispose();
    for (final c in _fields.values) {
      c.dispose();
    }
  }

  Map<String, String> get _fieldValues =>
      _fields.map((key, c) => MapEntry(key, c.text));

  void _changeType(String newType) {
    final oldFields = _fields;
    setState(() {
      _type = newType;
      _fields = {};
      for (final def in exerciseFieldsByType[newType] ?? const []) {
        _fields[def.key] = TextEditingController();
      }
      if (newType == 'chat_simulation') {
        ensureChatStepsField(_fields);
      }
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      for (final c in oldFields.values) {
        c.dispose();
      }
    });
  }

  Future<void> _save() async {
    Map<String, dynamic> data;
    try {
      data = buildExerciseData(_type, _fieldValues);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Invalid data: $e'), backgroundColor: AppColors.againText),
      );
      return;
    }
    final error = validateExerciseData(_type, data);
    if (error != null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error), backgroundColor: AppColors.againText),
      );
      return;
    }

    final wordRaw = _wordId.text.trim();
    final wordId = int.tryParse(wordRaw);

    await _submit(
      context: context,
      action: () async {
        setState(() => _saving = true);
        await ref.read(apiClientProvider).adminUpdateExercise(
              id: widget.exercise.id,
              type: _type,
              sortOrder: int.tryParse(_sortOrder.text.trim()) ?? widget.exercise.sortOrder,
              data: data,
              wordId: wordId,
              clearWordId: wordRaw.isEmpty,
            );
        widget.onSaved('Exercise #${widget.exercise.id} updated');
      },
      onSuccess: () {},
    );
    if (mounted) setState(() => _saving = false);
  }

  Future<void> _delete() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Remove exercise?'),
        content: Text(
          'Delete exercise #${widget.exercise.id} (${widget.exercise.rawType}) from this level?',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete', style: TextStyle(color: AppColors.againText)),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;

    await _submit(
      context: context,
      action: () async {
        setState(() => _deleting = true);
        await ref.read(apiClientProvider).adminDeleteExercise(widget.exercise.id);
        widget.onSaved('Exercise #${widget.exercise.id} removed');
      },
      onSuccess: () {},
    );
    if (mounted) setState(() => _deleting = false);
  }

  @override
  void dispose() {
    _disposeFields();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final fieldDefs = exerciseFieldsByType[_type] ?? const [];
    final busy = _saving || _deleting;
    final colors = context.appColors;

    return Card(
      elevation: 0,
      color: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        side: BorderSide(color: AppColors.primaryMid),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Text(
                  '#${widget.exercise.id} · ${exerciseTypeLabel(_type)}',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const Spacer(),
                IconButton(
                  onPressed: busy ? null : _delete,
                  icon: const Icon(Icons.delete_outline, color: AppColors.againText),
                  tooltip: 'Remove',
                ),
              ],
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              key: ValueKey('saved-type-${widget.exercise.id}-$_type'),
              initialValue: _type,
              decoration: const InputDecoration(labelText: 'Exercise type'),
              items: exerciseTypes
                  .map((t) => DropdownMenuItem(value: t, child: Text(exerciseTypeLabel(t))))
                  .toList(),
              onChanged: busy
                  ? null
                  : (v) {
                      if (v == null || v == _type) return;
                      _changeType(v);
                    },
            ),
            const SizedBox(height: 14),
            _Field(
              label: 'Sort order in lesson',
              controller: _sortOrder,
              hint: '1',
              keyboard: TextInputType.number,
            ),
            _Field(
              label: 'Word ID (optional)',
              controller: _wordId,
              hint: 'e.g. 12',
              keyboard: TextInputType.number,
            ),
            const SizedBox(height: 4),
            Text(
              'Content for this type',
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: colors.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: 10),
            if (_type == 'chat_simulation') ...[
              ChatStepsEditor(
                key: ObjectKey(_fields['steps']),
                stepsController: _fields['steps']!,
              ),
            ] else
              for (final def in fieldDefs)
                _Field(
                  label: def.label,
                  controller: _fields[def.key]!,
                  hint: def.hint.isNotEmpty ? def.hint : null,
                  maxLines: def.maxLines,
                ),
            const SizedBox(height: 8),
            _SaveButton(label: 'Save changes', loading: _saving, onPressed: busy ? null : _save),
          ],
        ),
      ),
    );
  }
}
