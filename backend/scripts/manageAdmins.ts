/**
 * Audit and revoke admin access.
 *
 *   npm run admin:list                     — show every account holding admin rights
 *   npm run admin:revoke -- user@mail.com  — remove admin rights from one account
 *
 * Revoking takes effect on the account's next request: `requireAdmin` reads the
 * flag from the database rather than trusting the JWT, so an already-issued
 * token stops working immediately instead of lasting until it expires.
 */
import 'dotenv/config';
import { prisma } from '../src/lib/prisma';

async function list(): Promise<void> {
  const admins = await prisma.user.findMany({
    where: { isAdmin: true },
    select: { id: true, name: true, email: true, createdAt: true },
    orderBy: { id: 'asc' },
  });

  if (!admins.length) {
    console.log('\n  No admin accounts exist. Run "npm run admin:create" to make one.\n');
    return;
  }

  console.log(`\n  ${admins.length} admin account(s):\n`);
  for (const a of admins) {
    console.log(`    #${a.id}  ${a.email}`);
    console.log(`         ${a.name} · created ${a.createdAt.toISOString().slice(0, 10)}`);
  }
  console.log();
}

async function revoke(email: string): Promise<void> {
  const target = email.trim().toLowerCase();
  const user = await prisma.user.findUnique({
    where: { email: target },
    select: { id: true, email: true, isAdmin: true },
  });

  if (!user) {
    console.error(`\n✗ No account found for ${target}\n`);
    process.exit(1);
  }

  if (!user.isAdmin) {
    console.log(`\n  ${target} does not have admin rights — nothing to do.\n`);
    return;
  }

  const remaining = await prisma.user.count({ where: { isAdmin: true, id: { not: user.id } } });
  if (remaining === 0) {
    console.error(`\n✗ ${target} is the only admin account.`);
    console.error('  Create another admin first, or you will lock yourself out of the dashboard.\n');
    process.exit(1);
  }

  await prisma.user.update({ where: { id: user.id }, data: { isAdmin: false } });
  console.log(`\n✓ Revoked admin rights from ${target}.`);
  console.log('  Any token they already hold stops working on their next request.\n');
}

async function main(): Promise<void> {
  const [command, arg] = process.argv.slice(2);

  switch (command) {
    case 'list':
      await list();
      break;
    case 'revoke':
      if (!arg) {
        console.error('\n✗ Usage: npm run admin:revoke -- user@example.com\n');
        process.exit(1);
      }
      await revoke(arg);
      break;
    default:
      console.error('\n✗ Usage: npm run admin:list | npm run admin:revoke -- <email>\n');
      process.exit(1);
  }
}

main()
  .catch((err) => {
    console.error('\n✗ Failed:', err instanceof Error ? err.message : err);
    process.exit(1);
  })
  .finally(() => void prisma.$disconnect());
