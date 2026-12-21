FROM node:24-bookworm-slim AS frontend
WORKDIR /app
COPY package.json package-lock.json .npmrc ./
RUN npm ci --no-audit --no-fund
COPY tsconfig.json vite.config.ts ./
COPY resources/ resources/
COPY public/ public/
RUN npm run build

FROM rust:1.99.0-bookworm AS backend
WORKDIR /app
COPY Cargo.toml Cargo.lock build.rs ./
COPY src/ src/
COPY database/ database/
RUN --mount=type=cache,target=/usr/local/cargo/registry \
    --mount=type=cache,target=/app/target \
    cargo build --release --locked && cp target/release/laravel-rust-skeleton /usr/local/bin/app

FROM debian:bookworm-slim
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates curl \
    && rm -rf /var/lib/apt/lists/* \
    && useradd --system --uid 10001 --no-create-home app
WORKDIR /app
COPY --from=backend /usr/local/bin/app /usr/local/bin/app
COPY --from=frontend /app/public/ public/
COPY resources/views/ resources/views/
COPY LICENSE.md ./
COPY --chmod=755 docker/entrypoint.sh /usr/local/bin/entrypoint
RUN mkdir -p storage/app storage/logs && chown -R app:app storage
ENV APP_ENV=production APP_DEBUG=false APP_URL=http://localhost:8080 \
    APP_BASE_PATH=/app SERVER_HOST=0.0.0.0 SERVER_PORT=8000 \
    DB_CONNECTION=sqlite DATABASE_URL=sqlite://storage/app/database.sqlite?mode=rwc \
    SESSION_DRIVER=database CACHE_STORE=database QUEUE_CONNECTION=database
USER app
EXPOSE 8000
HEALTHCHECK --interval=10s --timeout=3s --start-period=5s --retries=3 \
    CMD curl -fsS -H "Host: ${APP_URL#*://}" http://127.0.0.1:8000/up || exit 1
ENTRYPOINT ["/usr/local/bin/entrypoint"]
