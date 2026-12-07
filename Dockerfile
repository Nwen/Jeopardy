FROM node:24-alpine AS base
RUN apk add --no-cache openssl
WORKDIR /app

# Install dependencies (postinstall : prisma generate)
FROM base AS deps
COPY package*.json prisma.config.ts ./
COPY prisma ./prisma
RUN npm ci

# CLI Prisma seul, avec ses dépendances, pour « migrate deploy » au démarrage :
# la sortie standalone de Next ne contient que ce que l'appli importe, et le
# CLI de Prisma 7 dépend de plusieurs paquets en plus de prisma et @prisma.
# Même version que celle installée par npm ci.
FROM base AS prisma-cli
COPY --from=deps /app/node_modules/prisma/package.json /tmp/prisma-package.json
RUN npm install --prefix /prisma-cli --omit=dev --no-audit --no-fund \
      "prisma@$(node -p "require('/tmp/prisma-package.json').version")"

# Build
FROM base AS builder
COPY --from=deps /app/node_modules ./node_modules
COPY . .
ENV DATABASE_URL="file:/tmp/build.db"
RUN npx prisma generate
RUN npm run build

# Production image
FROM base AS runner
ENV NODE_ENV=production

# Le client Prisma généré est inclus dans le build de Next ; better-sqlite3
# (module natif) et le runtime @prisma/client sont dans la sortie standalone.
COPY --from=builder /app/public ./public
COPY --from=builder /app/.next/standalone ./
COPY --from=builder /app/.next/static ./.next/static
COPY --from=builder /app/prisma ./prisma
COPY --from=builder /app/prisma.config.ts ./
COPY --from=prisma-cli /prisma-cli/node_modules ./prisma-cli/node_modules

COPY start.sh ./
RUN chmod +x start.sh

EXPOSE 3000
ENV PORT=3000
ENV HOSTNAME="0.0.0.0"

CMD ["./start.sh"]
