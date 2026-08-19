// Declarative spec for every exercise `type` the Flutter app renders.
// Each field describes one key in the exercise `data` payload; the builder
// renders inputs from this and assembles the JSON, so adding a new exercise
// type here is all it takes for the dashboard to support it.

export type FieldKind =
  | 'text'
  | 'number'
  | 'list' // list of strings
  | 'pattern' // list of strings where an empty entry means null (a blank)
  | 'numberList'
  | 'answerIndex' // index into a sibling options list
  | 'chatSteps'
  | 'media' // single uploaded file (or pasted URL) — video or audio
  | 'mediaList'; // multiple uploaded files (or pasted URLs)

export interface FieldSpec {
  key: string;
  label: string;
  kind: FieldKind;
  hint?: string;
  optional?: boolean;
  /** For `answerIndex`: which field holds the options it points at. */
  optionsKey?: string;
  placeholder?: string;
  /** For `media`/`mediaList`: which kind of file this field uploads. */
  mediaKind?: 'video' | 'audio';
}

export interface ExerciseTypeSpec {
  type: string;
  label: string;
  description: string;
  fields: FieldSpec[];
}

export const EXERCISE_TYPES: ExerciseTypeSpec[] = [
  {
    type: 'watch',
    label: 'Watch',
    description: 'Play one or more clips introducing the word.',
    fields: [
      { key: 'word', label: 'Word', kind: 'text', placeholder: 'hello', hint: 'The word being taught in this step.' },
      { key: 'translation', label: 'Translation', kind: 'text', placeholder: 'سڵاو', hint: 'The word’s meaning in the target language.' },
      { key: 'clips', label: 'Clips', kind: 'mediaList', mediaKind: 'video', hint: 'One video per row.' },
    ],
  },
  {
    type: 'listen_word',
    label: 'Listen to word',
    description: 'Audio-only introduction of a single word.',
    fields: [
      { key: 'word', label: 'Word', kind: 'text', hint: 'The word being taught in this step.' },
      { key: 'translation', label: 'Translation', kind: 'text', hint: 'The word’s meaning in the target language.' },
      { key: 'clips', label: 'Clips', kind: 'mediaList', mediaKind: 'audio', hint: 'One audio clip per row.' },
    ],
  },
  {
    type: 'listen_pick',
    label: 'Listen & pick',
    description: 'Play a clip, then pick the correct meaning.',
    fields: [
      { key: 'videoUrl', label: 'Video', kind: 'media', mediaKind: 'video', hint: 'The clip the learner listens to.' },
      { key: 'word', label: 'Word', kind: 'text', hint: 'The word being tested in this step.' },
      { key: 'prompt', label: 'Prompt', kind: 'text', placeholder: 'What does this mean?', hint: 'Question shown above the options.' },
      { key: 'options', label: 'Options', kind: 'list', hint: 'Answer choices shown to the learner.' },
      { key: 'answer', label: 'Correct option', kind: 'answerIndex', optionsKey: 'options', hint: 'Which of the options above is correct.' },
    ],
  },
  {
    type: 'complete_word',
    label: 'Complete the word',
    description: 'Given a prefix, choose the ending that completes the word.',
    fields: [
      { key: 'videoUrl', label: 'Video', kind: 'media', mediaKind: 'video', hint: 'Clip shown alongside the exercise.' },
      { key: 'word', label: 'Full word', kind: 'text', placeholder: 'water', hint: 'The complete word, prefix plus correct ending.' },
      { key: 'given', label: 'Given prefix', kind: 'text', placeholder: 'wa', hint: 'The part of the word shown to the learner.' },
      { key: 'choices', label: 'Choices', kind: 'list', hint: 'Endings, e.g. ter / der / len.' },
      { key: 'answer', label: 'Correct choice', kind: 'answerIndex', optionsKey: 'choices', hint: 'Which of the choices above completes the word.' },
    ],
  },
  {
    type: 'fill_blanks',
    label: 'Fill the blanks',
    description: 'Drag the right words, in order, into the blanks.',
    fields: [
      { key: 'videoUrl', label: 'Video', kind: 'media', mediaKind: 'video', hint: 'Clip shown alongside the exercise.' },
      { key: 'answer', label: 'Answer words (in order)', kind: 'list', hint: 'The correct word for each blank, left to right.' },
      {
        key: 'choices',
        label: 'All choices',
        kind: 'list',
        hint: 'Include the answers plus distractors.',
      },
    ],
  },
  {
    type: 'sentence_blanks',
    label: 'Sentence blanks',
    description: 'A sentence pattern with gaps to fill from a word bank.',
    fields: [
      {
        key: 'pattern',
        label: 'Sentence pattern',
        kind: 'pattern',
        hint: 'One token per row. Leave a row empty to make it a blank.',
      },
      { key: 'answer', label: 'Answers (in blank order)', kind: 'list', hint: 'The correct word for each blank, in order.' },
      { key: 'choices', label: 'Choices', kind: 'list', hint: 'Include the answers plus distractors.' },
    ],
  },
  {
    type: 'missing_letters',
    label: 'Missing letters',
    description: 'Fill the hidden letters of a word from a set of choices.',
    fields: [
      { key: 'videoUrl', label: 'Video', kind: 'media', mediaKind: 'video', hint: 'Clip shown alongside the exercise.' },
      { key: 'word', label: 'Word', kind: 'text', placeholder: 'friend', hint: 'The full word, with letters hidden per the positions below.' },
      {
        key: 'missing',
        label: 'Missing letter positions',
        kind: 'numberList',
        hint: 'Zero-based indexes into the word, e.g. 1 and 4 for f_ie_d.',
      },
      { key: 'choices', label: 'Letter choices', kind: 'list', hint: 'Letters the learner can pick from, including the correct ones.' },
    ],
  },
  {
    type: 'keyboard_spelling',
    label: 'Keyboard spelling',
    description: 'Type the word out on the keyboard.',
    fields: [
      { key: 'videoUrl', label: 'Video', kind: 'media', mediaKind: 'video', hint: 'Clip shown alongside the exercise.' },
      { key: 'word', label: 'Word to spell', kind: 'text', hint: 'The word the learner must type correctly.' },
    ],
  },
  {
    type: 'listen_understand',
    label: 'Listen & understand',
    description: 'Hear a clip and choose what it means.',
    fields: [
      { key: 'videoUrl', label: 'Video', kind: 'media', mediaKind: 'video', hint: 'The clip the learner listens to.' },
      { key: 'prompt', label: 'Prompt', kind: 'text', placeholder: 'What do you hear?', hint: 'Question shown above the options.' },
      { key: 'options', label: 'Options', kind: 'list', hint: 'Answer choices shown to the learner.' },
      { key: 'answer', label: 'Correct option', kind: 'answerIndex', optionsKey: 'options', hint: 'Which of the options above is correct.' },
    ],
  },
  {
    type: 'arrange_sentence',
    label: 'Arrange sentence',
    description: 'Put shuffled words back into a correct sentence.',
    fields: [
      { key: 'videoUrl', label: 'Video', kind: 'media', mediaKind: 'video', hint: 'Clip shown alongside the exercise.' },
      { key: 'words', label: 'Words (correct order)', kind: 'list', hint: 'The sentence’s words in correct order; the app shuffles them for the learner.' },
    ],
  },
  {
    type: 'partial_word',
    label: 'Partial word',
    description: 'Part of the word is hidden — pick the full word.',
    fields: [
      { key: 'videoUrl', label: 'Video', kind: 'media', mediaKind: 'video', hint: 'Clip shown alongside the exercise.' },
      { key: 'word', label: 'Word', kind: 'text', placeholder: 'house', hint: 'The full word, partly hidden per the index below.' },
      {
        key: 'hiddenFrom',
        label: 'Hide from index',
        kind: 'number',
        hint: 'Letters from this zero-based index onward are hidden.',
      },
      { key: 'options', label: 'Options', kind: 'list', hint: 'Answer choices shown to the learner.' },
      { key: 'answer', label: 'Correct option', kind: 'answerIndex', optionsKey: 'options', hint: 'Which of the options above is correct.' },
    ],
  },
  {
    type: 'tap_words_order',
    label: 'Tap words in order',
    description: 'Tap words in sequence to build the translation.',
    fields: [{ key: 'words', label: 'Words (correct order)', kind: 'list', hint: 'The words in correct order; the app shuffles them for the learner.' }],
  },
  {
    type: 'chat_simulation',
    label: 'Chat simulation',
    description: 'A short scripted conversation with a choice at each turn.',
    fields: [{ key: 'steps', label: 'Conversation steps', kind: 'chatSteps', hint: 'Each step shows one message and reply options for the learner to choose from.' }],
  },
];

// Types once used but since merged into another (same fields, same widget).
// Old exercise rows keep their original `type` string in the database; this
// maps that string to the type whose builder should edit them. Saving such a
// row rewrites its `type` to the current value, completing the migration.
const MERGED_EXERCISE_TYPES: Record<string, string> = {
  arrange_lines: 'arrange_sentence',
};

/** The type to use for the builder, following any merge above. */
export function currentExerciseType(type: string): string {
  return MERGED_EXERCISE_TYPES[type] ?? type;
}

export function findType(type: string): ExerciseTypeSpec | undefined {
  return EXERCISE_TYPES.find((t) => t.type === currentExerciseType(type));
}

export interface ChatStep {
  message: string;
  options: string[];
  answer: number;
}

/** Blank form state for a type: every field seeded with an empty value. */
export function emptyValues(spec: ExerciseTypeSpec): Record<string, unknown> {
  const values: Record<string, unknown> = {};
  for (const field of spec.fields) {
    switch (field.kind) {
      case 'list':
      case 'mediaList':
        values[field.key] = ['', ''];
        break;
      case 'pattern':
        // Starts with one row, not two — an untouched `pattern` field must
        // not silently save as a real blank slot once empty rows are kept.
        values[field.key] = [''];
        break;
      case 'numberList':
        values[field.key] = [''];
        break;
      case 'number':
      case 'answerIndex':
        values[field.key] = 0;
        break;
      case 'chatSteps':
        values[field.key] = [{ message: '', options: ['', ''], answer: 0 }] as ChatStep[];
        break;
      default:
        values[field.key] = '';
    }
  }
  return values;
}

/**
 * Turn form state into the `data` payload the API stores, dropping empty rows
 * so a half-filled list never reaches the app. Returns validation errors too.
 */
export function buildData(
  spec: ExerciseTypeSpec,
  values: Record<string, unknown>
): { data: Record<string, unknown>; errors: string[] } {
  const data: Record<string, unknown> = {};
  const errors: string[] = [];

  for (const field of spec.fields) {
    const raw = values[field.key];

    switch (field.kind) {
      case 'list':
      case 'mediaList': {
        const items = (raw as string[]).map((s) => s.trim()).filter(Boolean);
        if (!items.length && !field.optional) {
          errors.push(`${field.label} needs at least one entry.`);
        }
        data[field.key] = items;
        break;
      }
      case 'pattern': {
        // Empty rows are meaningful here: they become the null slots, wherever
        // they fall — including the last row, so a blank can end the sentence.
        // Delete a row with its ✕ button if it wasn't meant to be there.
        const items = (raw as string[]).map((s) => (s.trim() ? s.trim() : null));
        if (!items.some((x) => x !== null) && !field.optional) {
          errors.push(`${field.label} needs at least one non-blank token.`);
        }
        data[field.key] = items;
        break;
      }
      case 'numberList': {
        const items = (raw as string[])
          .map((s) => s.trim())
          .filter(Boolean)
          .map((s) => Number(s));
        if (items.some((n) => !Number.isInteger(n) || n < 0)) {
          errors.push(`${field.label} must be whole numbers of 0 or more.`);
        }
        if (!items.length && !field.optional) {
          errors.push(`${field.label} needs at least one value.`);
        }
        data[field.key] = items;
        break;
      }
      case 'number': {
        const n = Number(raw);
        if (!Number.isFinite(n)) errors.push(`${field.label} must be a number.`);
        data[field.key] = n;
        break;
      }
      case 'answerIndex': {
        const options = ((values[field.optionsKey!] as string[]) ?? [])
          .map((s) => s.trim())
          .filter(Boolean);
        const n = Number(raw);
        if (!options.length || n < 0 || n >= options.length) {
          errors.push(`${field.label} must point at one of the ${field.optionsKey} entries.`);
        }
        data[field.key] = n;
        break;
      }
      case 'chatSteps': {
        const steps = (raw as ChatStep[])
          .map((step) => ({
            message: step.message.trim(),
            options: step.options.map((o) => o.trim()).filter(Boolean),
            answer: Number(step.answer),
          }))
          .filter((step) => step.message || step.options.length);

        if (!steps.length) errors.push('Add at least one conversation step.');
        steps.forEach((step, i) => {
          if (!step.message) errors.push(`Step ${i + 1} needs a message.`);
          if (step.options.length < 2) errors.push(`Step ${i + 1} needs at least two options.`);
          if (step.answer < 0 || step.answer >= step.options.length) {
            errors.push(`Step ${i + 1} has an answer that is not one of its options.`);
          }
        });
        data[field.key] = steps;
        break;
      }
      default: {
        const s = String(raw ?? '').trim();
        if (!s && !field.optional) errors.push(`${field.label} is required.`);
        if (s) data[field.key] = s;
        break;
      }
    }
  }

  return { data, errors };
}
