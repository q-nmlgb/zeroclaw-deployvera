FROM ghcr.io/zeroclaw-labs/zeroclaw:latest

COPY config.toml /root/.zeroclaw/config.toml

ENV ZEROCLAW_ALLOW_PUBLIC_BIND=true
ENV ZEROCLAW_GATEWAY_PORT=42617

EXPOSE 42617
