FROM node:22.20-bookworm-slim

RUN apt-get update && apt-get install -y --no-install-recommends \
    g++ make python3 bash curl \
    && rm -rf /var/lib/apt/lists/*

RUN npm --no-update-notifier --no-fund --global install pnpm@10.6.1

WORKDIR /app

COPY . /app

RUN NODE_OPTIONS="--max-old-space-size=4096" pnpm install --no-frozen-lockfile

RUN pnpm run build:backend

EXPOSE 3333

CMD ["/bin/sh", "-c", "npx prisma migrate deploy --schema=./libraries/nestjs-libraries/src/database/prisma/schema.prisma && node --experimental-require-module ./apps/backend/dist/apps/backend/src/main.js"]
