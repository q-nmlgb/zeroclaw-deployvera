FROM ghcr.io/zeroclaw-labs/zeroclaw:latest

ENV ZEROCLAW_HEADLESS=true
ENV ZEROCLAW_ALLOW_PUBLIC_BIND=true
ENV ZEROCLAW_GATEWAY_PORT=42617

# 将本地配置打包进镜像
COPY config.toml /root/.zeroclaw/config.toml

EXPOSE 42617
