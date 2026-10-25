/**
 * Creates or promotes the admin account.
 *
 *   npm run admin:create
 *
 * The password is read from ADMIN_PASSWORD in backend/.env, hashed with bcrypt,
 * and only the hash is stored. Nothing writes the plaintext to the database, to
 * a log, or to any file — so once you have run this and cleared ADMIN_PASSWORD
 * from .env, the password exists nowhere on disk.
 *
 * Re-running is safe: it updates the existing account's password and re-asserts
 * the admin flag rather than creating a duplicate.
 */
import 'dotenv/config';
import bcrypt from 'bcryptjs';
import { prisma } from '../src/lib/prisma';

// Rejects the passwords that actually get broken: short ones and the handful
// of predictable strings people reach for first.
const WEAK = [
  'password', 'admin', '12345678', 'qwerty', 'letmein',
  'changeme', 'admin123', 'password123', 'welcome',
];

function validatePassword(password: string): string[] {
  const problems: string[] = [];
  if (password.length < 12) problems.push('must be at least 12 characters');
  if (!/[a-z]/.test(password)) problems.push('needs a lowercase letter');
  if (!/[A-Z]/.test(password)) problems.push('needs an uppercase letter');
  if (!/[0-9]/.test(password)) problems.push('needs a digit');
  if (!/[^A-Za-z0-9]/.test(password)) problems.push('needs a symbol');
  if (WEAK.some((w) => password.toLowerCase().includes(w))) {
    problems.push('contains a common, easily-guessed word');
  }
  return problems;
}

async function main(): Promise<void> {
  const name = process.env.ADMIN_NAME?.trim() || 'Administrator';
  const email = process.env.ADMIN_EMAIL?.trim().toLowerCase();
  const password = process.env.ADMIN_PASSWORD;

  if (!email || !password) {
    console.error('\n✗ ADMIN_EMAIL and ADMIN_PASSWORD must both be set in backend/.env\n');
    console.error('  Add them, run this script, then delete ADMIN_PASSWORD from .env.\n');
    process.exit(1);
  }

  if (!/^[^@\s]+@[^@\s]+\.[^@\s]+$/.test(email)) {
    console.error(`\n✗ "${email}" is not a valid email address\n`);
    process.exit(1);
  }

  const problems = validatePassword(password);
  if (problems.length) {
    console.error('\n✗ ADMIN_PASSWORD is too weak. It:');
    for (const p of problems) console.error(`    · ${p}`);
    console.error('\n  This account can edit all lesson content — use a strong, unique password.\n');
    process.exit(1);
  }

  // Cost 12 keeps offline cracking expensive even if the database leaks.
  const passwordHash = await bcrypt.hash(password, 12);

  const existing = await prisma.user.findUnique({ where: { email } });

  const user = await prisma.user.upsert({
    where: { email },
    create: { name, email, passwordHash, isAdmin: true },
    update: { passwordHash, isAdmin: true },
    select: { id: true, name: true, email: true, isAdmin: true },
  });

  console.log(
    existing
      ? `\n✓ Updated admin account (id ${user.id})`
      : `\n✓ Created admin account (id ${user.id})`
  );
  console.log(`    name:    ${user.name}`);
  console.log(`    email:   ${user.email}`);
  console.log(`    isAdmin: ${user.isAdmin}`);

  const others = await prisma.user.count({ where: { isAdmin: true, id: { not: user.id } } });
  if (others > 0) {
    console.log(`\n  Note: ${others} other account(s) also hold admin rights.`);
    console.log('        Run "npm run admin:list" to review them.');
  }

  console.log('\n  Now remove ADMIN_PASSWORD from backend/.env — it is no longer needed.\n');
}

main()
  .catch((err) => {
    console.error('\n✗ Failed to create admin account:', err instanceof Error ? err.message : err);
    process.exit(1);
  })
  .finally(() => void prisma.$disconnect());
