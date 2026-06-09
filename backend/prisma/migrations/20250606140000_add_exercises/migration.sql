-- CreateTable
CREATE TABLE "exercises" (
    "id" SERIAL NOT NULL,
    "levelId" INTEGER NOT NULL,
    "wordId" INTEGER,
    "type" TEXT NOT NULL,
    "sortOrder" INTEGER NOT NULL DEFAULT 0,
    "data" JSONB NOT NULL,

    CONSTRAINT "exercises_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE INDEX "exercises_levelId_sortOrder_idx" ON "exercises"("levelId", "sortOrder");

-- AddForeignKey
ALTER TABLE "exercises" ADD CONSTRAINT "exercises_levelId_fkey" FOREIGN KEY ("levelId") REFERENCES "levels"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "exercises" ADD CONSTRAINT "exercises_wordId_fkey" FOREIGN KEY ("wordId") REFERENCES "words"("id") ON DELETE SET NULL ON UPDATE CASCADE;
