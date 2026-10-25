-- Marks accounts allowed to reach the /admin content routes.
-- Defaults to false so every existing and future learner account is non-admin
-- unless explicitly promoted by the admin seed script.
ALTER TABLE "users" ADD COLUMN "isAdmin" BOOLEAN NOT NULL DEFAULT false;

-- The admin guard looks users up by this flag on every /admin request.
CREATE INDEX "users_isAdmin_idx" ON "users"("isAdmin");
