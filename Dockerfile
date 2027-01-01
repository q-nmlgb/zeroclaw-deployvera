FROM ghcr.io/zeroclaw-labs/zeroclaw:latest AS source

FROM debian:bookworm-slim

RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates curl bash procps net-tools \
    && rm -rf /var/lib/apt/lists/*

COPY --from=source /usr/local/bin/zeroclaw /usr/local/bin/zeroclaw

RUN mkdir -p /root/.zeroclaw
COPY config.toml /root/.zeroclaw/config.toml

ENV ZEROCLAW_ALLOW_PUBLIC_BIND=true
ENV ZEROCLAW_GATEWAY_PORT=42617

EXPOSE 42617
CMD ["zeroclaw", "daemon"]
