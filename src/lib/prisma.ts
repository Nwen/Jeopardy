import { PrismaBetterSqlite3 } from '@prisma/adapter-better-sqlite3';
import { PrismaClient } from '@/generated/prisma/client';

// Prisma 7 passe par un adaptateur de pilote. « unixepoch-ms » : Prisma 5 a
// écrit les DateTime en millisecondes Unix (entiers) ; le format ISO par défaut
// de l'adaptateur mélangerait texte et entiers, et fausserait le tri par date.
function createClient() {
  const adapter = new PrismaBetterSqlite3(
    { url: process.env.DATABASE_URL ?? 'file:./dev.db' },
    { timestampFormat: 'unixepoch-ms' },
  );
  return new PrismaClient({ adapter });
}

const globalForPrisma = globalThis as unknown as { prisma?: PrismaClient };

export const prisma = globalForPrisma.prisma ?? createClient();

if (process.env.NODE_ENV !== 'production') globalForPrisma.prisma = prisma;
