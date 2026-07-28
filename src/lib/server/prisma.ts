import { PrismaClient } from "@prisma/client";
import { PrismaPg } from "@prisma/adapter-pg";
import { Pool } from "pg";
import { env } from "$env/dynamic/private";

const globalForPrisma = globalThis as {
  prisma?: PrismaClient;
};

function createPrisma() {
  // if (!env.DATABASE_URL) {
  //   throw new Error("DATABASE_URL is required at runtime.");
  // }

  const pool = new Pool({
    connectionString: env.DATABASE_URL
  });

  const adapter = new PrismaPg(pool);

  return new PrismaClient({
    adapter
  });
}

export const prisma =
  globalForPrisma.prisma ?? createPrisma();

if (process.env.NODE_ENV !== "production") {
  globalForPrisma.prisma = prisma;
}