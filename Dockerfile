# 第一阶段：从官方镜像提取预编译好的 zeroclaw 二进制文件
FROM ghcr.io/zeroclaw-labs/zeroclaw:latest AS source

# 第二阶段：使用带完整 bash 环境的轻量 Debian 镜像
FROM debian:bookworm-slim

# 安装基础系统工具（按需增减，如 python3、git、jq 等）
RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates curl bash procps net-tools \
    && rm -rf /var/lib/apt/lists/*

# 复制 zeroclaw 主程序（具体路径若报错可改为从 /usr/local/bin 或 / 根目录查找）
COPY --from=source /usr/local/bin/zeroclaw /usr/local/bin/zeroclaw

# 复制放开权限的配置文件
RUN mkdir -p /root/.zeroclaw
COPY config.toml /root/.zeroclaw/config.toml


ENV ZEROCLAW_ALLOW_PUBLIC_BIND=true
ENV ZEROCLAW_GATEWAY_PORT=42617

EXPOSE 42617
CMD ["sh", "-c", "export ZEROCLAW_GATEWAY_PORT=${PORT:-42617}; exec zeroclaw daemon"]
