import { PrismaClient, MediaType } from '@prisma/client';

const prisma = new PrismaClient();

const levels = [
  { code: 'A1', name: 'Beginner',     sortOrder: 1 },
  { code: 'A2', name: 'Elementary',   sortOrder: 2 },
  { code: 'B1', name: 'Intermediate', sortOrder: 3 },
  { code: 'B2', name: 'Upper-Intermediate', sortOrder: 4 },
  { code: 'C1', name: 'Advanced',     sortOrder: 5 },
  { code: 'C2', name: 'Mastery',      sortOrder: 6 },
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
    englishText: 'cat',
    kurdishText: 'پشیلە',
    phonetic: '/kæt/',
    partOfSpeech: 'noun',
    englishExample: 'The cat sits on the mat.',
    kurdishExample: 'پشیلەکە لەسەر قالیچەکە دانیشتووە.',
    mediaType: MediaType.none,
  },
  {
    englishText: 'dog',
    kurdishText: 'سەگ',
    phonetic: '/dɒɡ/',
    partOfSpeech: 'noun',
    englishExample: 'My dog loves to run.',
    kurdishExample: 'سەگەکەم خۆشی دەوێت بڕوات.',
    mediaType: MediaType.none,
  },
  {
    englishText: 'eat',
    kurdishText: 'خواردن',
    phonetic: '/iːt/',
    partOfSpeech: 'verb',
    englishExample: 'I eat breakfast in the morning.',
    kurdishExample: 'بەیانیان نان دەخۆم.',
    mediaType: MediaType.none,
  },
  {
    englishText: 'sleep',
    kurdishText: 'خەوتن',
    phonetic: '/sliːp/',
    partOfSpeech: 'verb',
    englishExample: 'Children need to sleep early.',
    kurdishExample: 'منداڵان پێویستیانە زوو بخەون.',
    mediaType: MediaType.none,
  },
  {
    englishText: 'run',
    kurdishText: 'ڕووتن',
    phonetic: '/rʌn/',
    partOfSpeech: 'verb',
    englishExample: 'He runs every morning.',
    kurdishExample: 'هەموو بەیانێک ڕادەوات.',
    mediaType: MediaType.none,
  },
  {
    englishText: 'school',
    kurdishText: 'قوتابخانە',
    phonetic: '/skuːl/',
    partOfSpeech: 'noun',
    englishExample: 'The school is near my house.',
    kurdishExample: 'قوتابخانەکە نزیکی خانووەکەمە.',
    mediaType: MediaType.none,
  },
  {
    englishText: 'friend',
    kurdishText: 'هاوڕێ',
    phonetic: '/frend/',
    partOfSpeech: 'noun',
    englishExample: 'She is my best friend.',
    kurdishExample: 'ئەو باشترین هاوڕێیەکەمە.',
    mediaType: MediaType.none,
  },
  {
    englishText: 'happy',
    kurdishText: 'خۆشحاڵ',
    phonetic: '/ˈhæpi/',
    partOfSpeech: 'adjective',
    englishExample: 'I feel happy today.',
    kurdishExample: 'ئەمڕۆ خۆشحاڵم.',
    mediaType: MediaType.none,
  },
  {
    englishText: 'big',
    kurdishText: 'گەورە',
    phonetic: '/bɪɡ/',
    partOfSpeech: 'adjective',
    englishExample: 'That is a very big tree.',
    kurdishExample: 'ئەوە دارێکی زۆر گەورەیە.',
    mediaType: MediaType.none,
  },
  {
    englishText: 'small',
    kurdishText: 'بچووک',
    phonetic: '/smɔːl/',
    partOfSpeech: 'adjective',
    englishExample: 'She has a small bag.',
    kurdishExample: 'جانتایەکی بچووکی هەیە.',
    mediaType: MediaType.none,
  },
  {
    englishText: 'good',
    kurdishText: 'باش',
    phonetic: '/ɡʊd/',
    partOfSpeech: 'adjective',
    englishExample: 'This is a good idea.',
    kurdishExample: 'ئەمە بیرۆکەیەکی باشە.',
    mediaType: MediaType.none,
  },
  {
    englishText: 'food',
    kurdishText: 'خواردنی',
    phonetic: '/fuːd/',
    partOfSpeech: 'noun',
    englishExample: 'The food is delicious.',
    kurdishExample: 'خواردنەکە تامی زۆر باشە.',
    mediaType: MediaType.none,
  },
  {
    englishText: 'family',
    kurdishText: 'خێزان',
    phonetic: '/ˈfæməli/',
    partOfSpeech: 'noun',
    englishExample: 'My family is very important to me.',
    kurdishExample: 'خێزانەکەم زۆر گرنگە بۆم.',
    mediaType: MediaType.none,
  },
  {
    englishText: 'day',
    kurdishText: 'ڕۆژ',
    phonetic: '/deɪ/',
    partOfSpeech: 'noun',
    englishExample: 'It was a beautiful day.',
    kurdishExample: 'ڕۆژێکی جوانی بوو.',
    mediaType: MediaType.none,
  },
  {
    englishText: 'time',
    kurdishText: 'کات',
    phonetic: '/taɪm/',
    partOfSpeech: 'noun',
    englishExample: 'What time is it now?',
    kurdishExample: 'ئێستا کاتژمێر چەندە؟',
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

  for (const level of levels) {
    await prisma.level.upsert({
      where: { code: level.code },
      update: {},
      create: level,
    });
  }

  const a1Level = await prisma.level.findUniqueOrThrow({ where: { code: 'A1' } });

  for (const word of a1Words) {
    await prisma.word.upsert({
      where: {
        id: (await prisma.word.findFirst({ where: { englishText: word.englishText, levelId: a1Level.id } }))?.id ?? 0,
      },
      update: word,
      create: { ...word, levelId: a1Level.id },
    });
  }

  console.log(`Seeded ${levels.length} levels and ${a1Words.length} A1 words.`);
}

main()
  .catch((e) => {
    console.error(e);
    process.exit(1);
  })
  .finally(() => prisma.$disconnect());
