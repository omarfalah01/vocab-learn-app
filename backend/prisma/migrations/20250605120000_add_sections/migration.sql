-- CreateTable
CREATE TABLE "sections" (
    "id" SERIAL NOT NULL,
    "slug" TEXT NOT NULL,
    "title" TEXT NOT NULL,
    "subtitle" TEXT,
    "sortOrder" INTEGER NOT NULL DEFAULT 0,

    CONSTRAINT "sections_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE UNIQUE INDEX "sections_slug_key" ON "sections"("slug");

-- Insert default section for existing levels
INSERT INTO "sections" ("slug", "title", "subtitle", "sortOrder")
VALUES ('cefr-vocabulary', 'CEFR English Vocabulary', 'Build your foundation from A1 to C2', 1);

-- AlterTable
ALTER TABLE "levels" ADD COLUMN "sectionId" INTEGER;

UPDATE "levels" SET "sectionId" = 1;

ALTER TABLE "levels" ALTER COLUMN "sectionId" SET NOT NULL;

-- DropIndex
ALTER TABLE "levels" DROP CONSTRAINT IF EXISTS "levels_code_key";

-- CreateIndex
CREATE UNIQUE INDEX "levels_sectionId_code_key" ON "levels"("sectionId", "code");

-- AddForeignKey
ALTER TABLE "levels" ADD CONSTRAINT "levels_sectionId_fkey" FOREIGN KEY ("sectionId") REFERENCES "sections"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- Update word/level FK to cascade (optional, may already exist)
ALTER TABLE "words" DROP CONSTRAINT IF EXISTS "words_levelId_fkey";
ALTER TABLE "words" ADD CONSTRAINT "words_levelId_fkey" FOREIGN KEY ("levelId") REFERENCES "levels"("id") ON DELETE CASCADE ON UPDATE CASCADE;
