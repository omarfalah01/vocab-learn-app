import 'dart:convert';

import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';

class ChatStepDraft {
  String message;
  final List<TextEditingController> optionControllers;
  int answer;

  ChatStepDraft({
    required this.message,
    required List<String> options,
    required this.answer,
  }) : optionControllers = options.map((o) => TextEditingController(text: o)).toList();

  factory ChatStepDraft.empty() => ChatStepDraft(
        message: '',
        options: ['', '', ''],
        answer: 0,
      );

  factory ChatStepDraft.fromJson(Map<String, dynamic> json) {
    final rawOptions = json['options'];
    final options = <String>['', '', ''];
    if (rawOptions is List) {
      for (var i = 0; i < rawOptions.length && i < 3; i++) {
        options[i] = rawOptions[i]?.toString() ?? '';
      }
    }
    var storedAnswer =
        json['answer'] is int ? json['answer'] as int : int.tryParse('${json['answer']}') ?? 0;

    var fieldAnswer = 0;
    var storedIdx = 0;
    for (var i = 0; i < 3; i++) {
      if (options[i].isEmpty) continue;
      if (storedIdx == storedAnswer) {
        fieldAnswer = i;
        break;
      }
      storedIdx++;
    }

    return ChatStepDraft(
      message: json['message']?.toString() ?? '',
      options: options,
      answer: fieldAnswer,
    );
  }

  Map<String, dynamic> toJson() {
    final options = <String>[];
    int? storedAnswer;
    for (var i = 0; i < optionControllers.length; i++) {
      final text = optionControllers[i].text.trim();
      if (text.isEmpty) continue;
      if (i == answer) storedAnswer = options.length;
      options.add(text);
    }
    return {
      'message': message.trim(),
      'options': options,
      'answer': storedAnswer ?? 0,
    };
  }

  void dispose() {
    for (final c in optionControllers) {
      c.dispose();
    }
  }
}

List<ChatStepDraft> parseChatSteps(String raw) {
  if (raw.trim().isEmpty) return [ChatStepDraft.empty()];
  try {
    final decoded = jsonDecode(raw);
    if (decoded is! List || decoded.isEmpty) return [ChatStepDraft.empty()];
    return decoded
        .whereType<Map>()
        .map((m) => ChatStepDraft.fromJson(Map<String, dynamic>.from(m)))
        .toList();
  } catch (_) {
    return [ChatStepDraft.empty()];
  }
}

String encodeChatSteps(List<ChatStepDraft> steps) {
  return const JsonEncoder.withIndent('  ').convert(steps.map((s) => s.toJson()).toList());
}

String defaultChatStepsJson() => encodeChatSteps([ChatStepDraft.empty()]);

void ensureChatStepsField(
  Map<String, TextEditingController> fields, {
  Map<String, String>? values,
}) {
  if (fields.containsKey('steps')) return;
  fields['steps'] = TextEditingController(
    text: values?['steps'] ?? defaultChatStepsJson(),
  );
}

/// Visual editor for chat simulation steps. Keeps [stepsController] in sync as JSON.
class ChatStepsEditor extends StatefulWidget {
  final TextEditingController stepsController;

  const ChatStepsEditor({
    super.key,
    required this.stepsController,
  });

  @override
  State<ChatStepsEditor> createState() => _ChatStepsEditorState();
}

class _ChatStepsEditorState extends State<ChatStepsEditor> {
  List<ChatStepDraft> _steps = [];
  final _messageControllers = <TextEditingController>[];

  @override
  void initState() {
    super.initState();
    _loadFromController();
  }

  void _loadFromController() {
    _clearInternalControllers();
    _steps = parseChatSteps(widget.stepsController.text);
    _messageControllers.addAll(
      _steps.map((s) => TextEditingController(text: s.message)),
    );
  }

  void _clearInternalControllers() {
    for (final c in _messageControllers) {
      c.dispose();
    }
    _messageControllers.clear();
    for (final s in _steps) {
      s.dispose();
    }
    _steps = [];
  }

  @override
  void dispose() {
    _clearInternalControllers();
    super.dispose();
  }

  void _syncToController() {
    for (var i = 0; i < _steps.length; i++) {
      _steps[i].message = _messageControllers[i].text;
    }
    final encoded = encodeChatSteps(_steps);
    if (widget.stepsController.text != encoded) {
      widget.stepsController.text = encoded;
    }
  }

  void _addStep() {
    setState(() {
      _steps.add(ChatStepDraft.empty());
      _messageControllers.add(TextEditingController());
      _syncToController();
    });
  }

  void _removeStep(int index) {
    if (_steps.length <= 1) return;
    setState(() {
      _messageControllers[index].dispose();
      _messageControllers.removeAt(index);
      _steps[index].dispose();
      _steps.removeAt(index);
      _syncToController();
    });
  }

  void _onFieldChanged() {
    for (final step in _steps) {
      if (step.optionControllers[step.answer].text.trim().isEmpty) {
        for (var i = 0; i < step.optionControllers.length; i++) {
          if (step.optionControllers[i].text.trim().isNotEmpty) {
            step.answer = i;
            break;
          }
        }
      }
    }
    _syncToController();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < _steps.length; i++) ...[
          if (i > 0) const SizedBox(height: 12),
          _StepCard(
            key: ValueKey('chat-step-$i-${_steps.length}'),
            index: i,
            canRemove: _steps.length > 1,
            messageController: _messageControllers[i],
            step: _steps[i],
            onChanged: _onFieldChanged,
            onRemove: () => _removeStep(i),
          ),
        ],
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: _addStep,
          icon: const Icon(Icons.add_rounded, size: 18),
          label: const Text('Add chat step'),
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.primary,
            side: const BorderSide(color: AppColors.primaryMid),
          ),
        ),
      ],
    );
  }
}

class _StepCard extends StatelessWidget {
  final int index;
  final bool canRemove;
  final TextEditingController messageController;
  final ChatStepDraft step;
  final VoidCallback onChanged;
  final VoidCallback onRemove;

  const _StepCard({
    super.key,
    required this.index,
    required this.canRemove,
    required this.messageController,
    required this.step,
    required this.onChanged,
    required this.onRemove,
  });

  int _answerFieldIndex() {
    if (step.optionControllers[step.answer].text.trim().isNotEmpty) {
      return step.answer;
    }
    for (var i = 0; i < step.optionControllers.length; i++) {
      if (step.optionControllers[i].text.trim().isNotEmpty) return i;
    }
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final selectedAnswer = _answerFieldIndex();
    final colors = context.appColors;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.surfaceVariant.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text(
                'Step ${index + 1}',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const Spacer(),
              if (canRemove)
                IconButton(
                  onPressed: onRemove,
                  icon: const Icon(Icons.delete_outline, size: 20, color: AppColors.againText),
                  tooltip: 'Remove step',
                ),
            ],
          ),
          const SizedBox(height: 10),
          TextField(
            controller: messageController,
            onChanged: (_) => onChanged(),
            decoration: const InputDecoration(
              labelText: 'Their message',
              hintText: 'Hi! How are you?',
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Reply options (learner picks one)',
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: colors.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: 8),
          for (var o = 0; o < step.optionControllers.length; o++) ...[
            if (o > 0) const SizedBox(height: 8),
            TextField(
              controller: step.optionControllers[o],
              onChanged: (_) => onChanged(),
              decoration: InputDecoration(
                labelText: 'Option ${o + 1}',
                hintText: o == 0 ? 'I am fine, thanks' : 'Wrong answer',
              ),
            ),
          ],
          const SizedBox(height: 12),
          InputDecorator(
            decoration: const InputDecoration(labelText: 'Correct reply'),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<int>(
                isExpanded: true,
                value: selectedAnswer,
                items: [
                  for (var i = 0; i < step.optionControllers.length; i++)
                    DropdownMenuItem(
                      value: i,
                      enabled: step.optionControllers[i].text.trim().isNotEmpty,
                      child: Text('Option ${i + 1}'),
                    ),
                ],
                onChanged: (v) {
                  if (v == null) return;
                  step.answer = v;
                  onChanged();
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
