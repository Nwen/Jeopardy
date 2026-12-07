// Configuration du CLI Prisma 7 (generate, migrate deploy).
//
// Aucun import exécuté : dans l'image, start.sh lance le CLI depuis
// /app/prisma-cli et ce fichier ne peut pas y résoudre « prisma/config ».
// Seul le type est importé (effacé à l'exécution).
import type { PrismaConfig } from 'prisma/config';
import { existsSync } from 'node:fs';

// Prisma 7 ne charge plus .env de lui-même : on le lit en développement.
// Dans l'image et en CI, DATABASE_URL vient de l'environnement.
if (!process.env.DATABASE_URL && existsSync('.env')) process.loadEnvFile('.env');

export default {
  schema: 'prisma/schema.prisma',
  migrations: { path: 'prisma/migrations' },
  datasource: { url: process.env.DATABASE_URL },
} satisfies PrismaConfig;
