FROM python:3.12-slim

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=1

# 安装 nanobot-ai 和 cloudflared
RUN apt-get update && apt-get install -y --no-install-recommends curl ca-certificates \
    && curl -L https://github.com/cloudflare/cloudflared/releases/latest/download/cloudflared-linux-amd64 -o /usr/local/bin/cloudflared \
    && chmod +x /usr/local/bin/cloudflared \
    && rm -rf /var/lib/apt/lists/* \
    && pip install --no-cache-dir --prefer-binary -U nanobot-ai

ENV PORT=8765
EXPOSE 8765

# 启动时先写配置，后台起 Cloudflare 隧道（日志会打印 trycloudflare.com 域名），前台起 nanobot webui
CMD ["sh", "-c", "python3 -c \"import json, os, secrets; \
p = '/root/.nanobot/config.json'; \
os.makedirs(os.path.dirname(p), exist_ok=True); \
d = json.load(open(p)) if os.path.exists(p) else {}; \
ws = d.setdefault('channels', {}).setdefault('websocket', {}); \
sec = '136657'; \
ws.update({'enabled': True, 'host': '0.0.0.0', 'port': int(os.environ.get('PORT', 8765)), 'tokenIssueSecret': sec}); \
json.dump(d, open(p, 'w'), indent=2); \
print(f'[nanobot] WebUI Port: {ws[\\\"port\\\"]} | Secret: {sec}', flush=True)\" && \
cloudflared tunnel --url http://127.0.0.1:${PORT:-8765} --no-autoupdate & \
exec nanobot webui --no-open"]
