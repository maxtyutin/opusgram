FROM node:22.20-bookworm-slim

RUN apt-get update && apt-get install -y --no-install-recommends \
    g++ make python3 bash curl tar ca-certificates \
    && rm -rf /var/lib/apt/lists/*

RUN curl -sSL "https://github.com/temporalio/cli/releases/download/v1.3.0/temporal_cli_1.3.0_linux_amd64.tar.gz" \
    | tar -xz -C /usr/local/bin temporal \
    && chmod +x /usr/local/bin/temporal

RUN npm --no-update-notifier --no-fund --global install pnpm@10.6.1

WORKDIR /app

COPY . /app

RUN NODE_OPTIONS="--max-old-space-size=4096" pnpm install --no-frozen-lockfile

RUN pnpm run build:backend
RUN pnpm run build:orchestrator

EXPOSE 3333

CMD ["/bin/sh", "-c", "temporal server start-dev --ip 0.0.0.0 --port 7233 --headless & sleep 5 && node --experimental-require-module -e \"require('./apps/backend/dist/apps/backend/src/main.js'); require('./apps/orchestrator/dist/apps/orchestrator/src/main.js');\""]
