-- Drop legacy global unique on level code (replaced by sectionId + code)
DROP INDEX IF EXISTS "levels_code_key";
