import { PrismaClient } from '@prisma/client';
import { PrismaPg } from '@prisma/adapter-pg';
import { dev } from '$app/environment';
import { env } from '$env/dynamic/private';

// Prisma 7 dropped the Rust query engine binary in favor of driver adapters —
// PrismaClient no longer reads DATABASE_URL on its own the way it did in
// Prisma 6 and earlier. The adapter is what actually knows how to connect.
const adapter = new PrismaPg({ connectionString: env.DATABASE_URL });

// Vite's dev server re-executes modules on every file change, which would
// normally spin up a brand-new PrismaClient (and DB connection pool) each
// time. Stashing it on `globalThis` in dev keeps us to a single instance.
const globalForPrisma = globalThis as unknown as { prisma?: PrismaClient };

export const prisma = globalForPrisma.prisma ?? new PrismaClient({ adapter });

if (dev) {
	globalForPrisma.prisma = prisma;
}
