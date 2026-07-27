# --- builder --------------------------------------------------------------
FROM node:22-alpine AS builder
WORKDIR /app

COPY package.json package-lock.json ./
COPY prisma ./prisma
COPY prisma.config.js ./
RUN npm ci

# needed so the build step can type/compile against @prisma/client's
# generated output — schema.prisma is already copied in above
RUN npx prisma generate

COPY . .

# SvelteKit's build prerenders the fallback error page, which loads
# hooks.server.ts and instantiates PrismaClient — both need DATABASE_URL
# and AUTH_SECRET to exist (not to actually connect to anything) just to
# get through the build. These are build-time-only placeholders; real
# values are injected at container start via docker-compose's
# `environment:` block and completely replace these.
ENV DATABASE_URL="postgresql://neondb_owner:npg_Oio45GKrxnBQ@ep-snowy-forest-azye699i-pooler.c-3.ap-southeast-1.aws.neon.tech/neondb?sslmode=require&channel_binding=require"
ENV AUTH_SECRET="build-time-placeholder-never-used-at-runtime"

RUN npm run build

# --- runner -----------------------------------------------------------------
FROM node:22-alpine AS runner
WORKDIR /app
ENV NODE_ENV=production

COPY --from=builder /app/package.json /app/package-lock.json ./
COPY --from=builder /app/prisma ./prisma
COPY --from=builder /app/prisma.config.js ./

# fresh prod-only install, then regenerate the Prisma client against it —
# the builder stage's generated engine binary isn't reused here on purpose,
# since it must match this exact final install, not the builder's
RUN npm ci --omit=dev
RUN npx prisma generate

COPY --from=builder /app/build ./build
COPY docker-entrypoint.sh ./
RUN chmod +x docker-entrypoint.sh

EXPOSE 3000
ENTRYPOINT ["./docker-entrypoint.sh"]
