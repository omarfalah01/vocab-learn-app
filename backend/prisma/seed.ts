import { PrismaClient, MediaType } from '@prisma/client';

const prisma = new PrismaClient();

const sections = [
  {
    slug: 'cefr-vocabulary',
    title: 'CEFR English Vocabulary',
    sortOrder: 1,
    levels: [
      { code: 'A1', name: 'Beginner', sortOrder: 1 },
      { code: 'A2', name: 'Elementary', sortOrder: 2 },
      { code: 'B1', name: 'Intermediate', sortOrder: 3 },
      { code: 'B2', name: 'Upper-Intermediate', sortOrder: 4 },
      { code: 'C1', name: 'Advanced', sortOrder: 5 },
      { code: 'C2', name: 'Mastery', sortOrder: 6 },
    ],
  },
  {
    slug: 'everyday-phrases',
    title: 'Phrases for everyday chat',
    sortOrder: 2,
    levels: [
      { code: '1', name: 'Greetings', sortOrder: 1 },
      { code: '2', name: 'Introductions', sortOrder: 2 },
      { code: '3', name: 'Small talk', sortOrder: 3 },
      { code: '4', name: 'At the shop', sortOrder: 4 },
      { code: '5', name: 'Asking directions', sortOrder: 5 },
      { code: '6', name: 'Food & drink', sortOrder: 6 },
      { code: '7', name: 'Making plans', sortOrder: 7 },
    ],
  },
  {
    slug: 'travel-english',
    title: 'Travel & life abroad',
    sortOrder: 3,
    levels: [
      { code: '1', name: 'At the airport', sortOrder: 1 },
      { code: '2', name: 'Hotel check-in', sortOrder: 2 },
      { code: '3', name: 'Public transport', sortOrder: 3 },
      { code: '4', name: 'Emergencies', sortOrder: 4 },
      { code: '5', name: 'Health & pharmacy', sortOrder: 5 },
      { code: '6', name: 'Work & office', sortOrder: 6 },
      { code: '7', name: 'Social events', sortOrder: 7 },
    ],
  },
];

const a1Words = [
  {
    englishText: 'hello',
    kurdishText: 'سڵاو',
    phonetic: '/həˈloʊ/',
    partOfSpeech: 'exclamation',
    englishExample: 'Hello! How are you?',
    kurdishExample: 'سڵاو! چۆنی؟',
    mediaType: MediaType.none,
  },
  {
    englishText: 'water',
    kurdishText: 'ئاو',
    phonetic: '/ˈwɔːtər/',
    partOfSpeech: 'noun',
    englishExample: 'I drink water every day.',
    kurdishExample: 'هەموو ڕۆژێک ئاو دەخۆم.',
    mediaType: MediaType.none,
  },
  {
    englishText: 'book',
    kurdishText: 'کتێب',
    phonetic: '/bʊk/',
    partOfSpeech: 'noun',
    englishExample: 'She reads a book at night.',
    kurdishExample: 'شەوانە کتێبێک دەخوێنێتەوە.',
    mediaType: MediaType.none,
  },
  {
    englishText: 'house',
    kurdishText: 'خانوو',
    phonetic: '/haʊs/',
    partOfSpeech: 'noun',
    englishExample: 'We live in a big house.',
    kurdishExample: 'لە خانووێکی گەورەدا دەژێین.',
    mediaType: MediaType.none,
  },
  {
    englishText: 'friend',
    kurdishText: 'هاوڕێ',
    phonetic: '/frend/',
    partOfSpeech: 'noun',
    englishExample: 'My friend lives nearby.',
    kurdishExample: 'هاوڕێکم لە نزیکدا دەژی.',
    mediaType: MediaType.none,
  },
  {
    englishText: 'food',
    kurdishText: 'خۆراک',
    phonetic: '/fuːd/',
    partOfSpeech: 'noun',
    englishExample: 'The food is delicious.',
    kurdishExample: 'خۆراکەکە بەتامە.',
    mediaType: MediaType.none,
  },
  {
    englishText: 'good',
    kurdishText: 'باش',
    phonetic: '/ɡʊd/',
    partOfSpeech: 'adjective',
    englishExample: 'That is a good idea.',
    kurdishExample: 'ئەوە بیرۆکەیەکی باشە.',
    mediaType: MediaType.none,
  },
  {
    englishText: 'big',
    kurdishText: 'گەورە',
    phonetic: '/bɪɡ/',
    partOfSpeech: 'adjective',
    englishExample: 'They have a big garden.',
    kurdishExample: 'باخچەیەکی گەورەیان هەیە.',
    mediaType: MediaType.none,
  },
  {
    englishText: 'eat',
    kurdishText: 'خواردن',
    phonetic: '/iːt/',
    partOfSpeech: 'verb',
    englishExample: 'We eat breakfast at eight.',
    kurdishExample: 'لە کاتژمێr ٨دا نانی بەیانی دەخۆین.',
    mediaType: MediaType.none,
  },
  {
    englishText: 'go',
    kurdishText: 'چوون',
    phonetic: '/ɡoʊ/',
    partOfSpeech: 'verb',
    englishExample: 'I go to school every day.',
    kurdishExample: 'هەموو ڕۆژێک دەچمە قوتابخانە.',
    mediaType: MediaType.none,
  },
  {
    englishText: 'day',
    kurdishText: 'ڕۆژ',
    phonetic: '/deɪ/',
    partOfSpeech: 'noun',
    englishExample: 'Have a nice day!',
    kurdishExample: 'ڕۆژێکی باش!',
    mediaType: MediaType.none,
  },
  {
    englishText: 'night',
    kurdishText: 'شەو',
    phonetic: '/naɪt/',
    partOfSpeech: 'noun',
    englishExample: 'Good night, see you tomorrow.',
    kurdishExample: 'شەوی باش، سبەیین دەبینینەوە.',
    mediaType: MediaType.none,
  },
  {
    englishText: 'work',
    kurdishText: 'کار',
    phonetic: '/wɜːrk/',
    partOfSpeech: 'noun',
    englishExample: 'She goes to work at nine.',
    kurdishExample: 'لە کاتژمێەر ٩دا دەچێتە کار.',
    mediaType: MediaType.none,
  },
  {
    englishText: 'school',
    kurdishText: 'قوتابخانە',
    phonetic: '/skuːl/',
    partOfSpeech: 'noun',
    englishExample: 'The school is near the park.',
    kurdishExample: 'قوتابخانەکە نزیک پارکەکەیە.',
    mediaType: MediaType.none,
  },
  {
    englishText: 'family',
    kurdishText: 'خێزان',
    phonetic: '/ˈfæməli/',
    partOfSpeech: 'noun',
    englishExample: 'My family is very kind.',
    kurdishExample: 'خێزانەکەم زۆر میهرەبانن.',
    mediaType: MediaType.none,
  },
  {
    englishText: 'happy',
    kurdishText: 'دڵخۆش',
    phonetic: '/ˈhæpi/',
    partOfSpeech: 'adjective',
    englishExample: 'I am happy to see you.',
    kurdishExample: 'دڵخۆشم کە دەتبینم.',
    mediaType: MediaType.none,
  },
  {
    englishText: 'read',
    kurdishText: 'خوێندنەوە',
    phonetic: '/riːd/',
    partOfSpeech: 'verb',
    englishExample: 'He reads the newspaper.',
    kurdishExample: 'ڕۆژنامە دەخوێنێتەوە.',
    mediaType: MediaType.none,
  },
  {
    englishText: 'write',
    kurdishText: 'نووسین',
    phonetic: '/raɪt/',
    partOfSpeech: 'verb',
    englishExample: 'Please write your name here.',
    kurdishExample: 'تکایە ناوت لێرە بنووسە.',
    mediaType: MediaType.none,
  },
  {
    englishText: 'time',
    kurdishText: 'کات',
    phonetic: '/taɪm/',
    partOfSpeech: 'noun',
    englishExample: 'What time is it now?',
    kurdishExample: 'ئێستا کاتژمێەر چەندە؟',
    mediaType: MediaType.none,
  },
  {
    englishText: 'love',
    kurdishText: 'خۆشەویستی',
    phonetic: '/lʌv/',
    partOfSpeech: 'noun',
    englishExample: 'Love makes life better.',
    kurdishExample: 'خۆشەویستی ژیان باشتر دەکات.',
    mediaType: MediaType.none,
  },
];

async function main() {
  console.log('Seeding database...');

  for (const section of sections) {
    const createdSection = await prisma.section.upsert({
      where: { slug: section.slug },
      update: {
        title: section.title,
        sortOrder: section.sortOrder,
      },
      create: {
        slug: section.slug,
        title: section.title,
        sortOrder: section.sortOrder,
      },
    });

    for (const level of section.levels) {
      await prisma.level.upsert({
        where: {
          sectionId_code: {
            sectionId: createdSection.id,
            code: level.code,
          },
        },
        update: {
          name: level.name,
          sortOrder: level.sortOrder,
        },
        create: {
          ...level,
          sectionId: createdSection.id,
        },
      });
    }
  }

  const cefrSection = await prisma.section.findUniqueOrThrow({ where: { slug: 'cefr-vocabulary' } });
  const a1Level = await prisma.level.findUniqueOrThrow({
    where: { sectionId_code: { sectionId: cefrSection.id, code: 'A1' } },
  });

  for (const word of a1Words) {
    const existing = await prisma.word.findFirst({
      where: { englishText: word.englishText, levelId: a1Level.id },
    });

    if (existing) {
      await prisma.word.update({ where: { id: existing.id }, data: word });
    } else {
      await prisma.word.create({ data: { ...word, levelId: a1Level.id } });
    }
  }

  // ── Example exercises for the A1 level ──────────────────────────────────────
  // A reusable sample clip; replace with your own clip URLs per exercise.
  const sampleClip =
    'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerBlazes.mp4';
  const sampleAudio = 'http://192.168.1.139:3000/media/hello.mp3';

  // type + sortOrder control which UI shows and in what order.
  // Any subset can be present; missing types are simply not shown.
  const a1Exercises: { type: string; sortOrder: number; data: any }[] = [
    {
      type: 'watch',
      sortOrder: 1,
      data: {
        word: 'hello',
        translation: 'سڵاو',
        clips: [sampleClip, sampleClip],
      },
    },
    {
      type: 'listen_word',
      sortOrder: 2,
      data: {
        word: 'hello',
        translation: 'سڵاو',
        clips: [sampleAudio],
      },
    },
    {
      type: 'listen_pick',
      sortOrder: 3,
      data: {
        videoUrl: sampleClip,
        word: 'hello',
        prompt: 'What does this mean?',
        options: ['سڵاو', 'ئاو', 'کتێب', 'خانوو'],
        answer: 0,
      },
    },
    {
      type: 'complete_word',
      sortOrder: 4,
      data: {
        videoUrl: sampleClip,
        word: 'water',
        given: 'wa',
        choices: ['ter', 'der', 'len'],
        answer: 0,
      },
    },
    {
      type: 'fill_blanks',
      sortOrder: 5,
      data: {
        videoUrl: sampleClip,
        answer: ['good', 'morning'],
        choices: ['good', 'morning', 'night', 'bad'],
      },
    },
    {
      type: 'sentence_blanks',
      sortOrder: 6,
      data: {
        nativePrompt: 'من دڵخۆشم',
        pattern: ['I', null, 'happy'],
        answer: ['am'],
        choices: ['am', 'is', 'are'],
      },
    },
    {
      type: 'arrange_lines',
      sortOrder: 7,
      data: {
        videoUrl: sampleClip,
        parts: ['Good', 'morning', 'friend'],
      },
    },
    {
      type: 'missing_letters',
      sortOrder: 8,
      data: {
        videoUrl: sampleClip,
        word: 'friend',
        missing: [1, 4],
        choices: ['r', 'n', 'a', 'o'],
      },
    },
    {
      type: 'keyboard_spelling',
      sortOrder: 9,
      data: {
        videoUrl: sampleClip,
        word: 'book',
      },
    },
    {
      type: 'listen_understand',
      sortOrder: 10,
      data: {
        videoUrl: sampleClip,
        prompt: 'What do you hear?',
        options: ['ئاو', 'سڵاو', 'خۆراک', 'ڕۆژ'],
        answer: 1,
      },
    },
    {
      type: 'arrange_sentence',
      sortOrder: 11,
      data: {
        videoUrl: sampleClip,
        words: ['I', 'drink', 'water', 'every', 'day'],
      },
    },
    {
      type: 'partial_word',
      sortOrder: 12,
      data: {
        videoUrl: sampleClip,
        word: 'house',
        hiddenFrom: 3,
        options: ['house', 'horse', 'mouse'],
        answer: 0,
      },
    },
    {
      type: 'tap_words_order',
      sortOrder: 13,
      data: {
        nativePrompt: 'ڕۆژێکی باش',
        words: ['Have', 'a', 'nice', 'day'],
      },
    },
    {
      type: 'chat_simulation',
      sortOrder: 14,
      data: {
        steps: [
          {
            message: 'Hi! How are you?',
            options: ['I am fine, thanks', 'Book table', 'Yellow car'],
            answer: 0,
          },
          {
            message: 'Great! What is your name?',
            options: ['Is raining', 'My name is Sara', 'Three apples'],
            answer: 1,
          },
        ],
      },
    },
  ];

  // Reset A1 exercises so re-seeding stays idempotent, then insert the set.
  await prisma.exercise.deleteMany({ where: { levelId: a1Level.id } });
  for (const ex of a1Exercises) {
    await prisma.exercise.create({ data: { ...ex, levelId: a1Level.id } });
  }

  const levelCount = await prisma.level.count();
  const sectionCount = await prisma.section.count();
  console.log(
    `Seeded ${sectionCount} sections, ${levelCount} levels, ${a1Words.length} A1 words, and ${a1Exercises.length} A1 exercises.`,
  );
}

main()
  .catch((e) => {
    console.error(e);
    process.exit(1);
  })
  .finally(() => prisma.$disconnect());
