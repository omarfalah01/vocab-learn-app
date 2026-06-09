-- Puzzle review modes reuse existing tables (words / user_progress) and added
-- no schema changes. The original migration file was lost; this no-op keeps the
-- migration history intact so later migrations can be applied.
SELECT 1;
