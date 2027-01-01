FROM python:3.12-slim

# 避免生成 .pyc 缓存并实时输出日志
ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=1

# 安装 nanobot-ai（优先使用预编译包，加快构建并省内存）
RUN pip install --no-cache-dir --prefer-binary -U nanobot-ai

# 默认端口（DeployVera 若注入 PORT 环境变量会自动覆盖）
ENV PORT=8765
EXPOSE 8765

# 启动时自动写入 WebSocket 端口与访问密码，然后前台运行网关
CMD ["sh", "-c", "python3 -c \"import json, os, secrets; \
p = '/root/.nanobot/config.json'; \
os.makedirs(os.path.dirname(p), exist_ok=True); \
d = json.load(open(p)) if os.path.exists(p) else {}; \
ws = d.setdefault('channels', {}).setdefault('websocket', {}); \
sec = os.environ.get('NANOBOT_SECRET') or ws.get('tokenIssueSecret') or secrets.token_urlsafe(16); \
ws.update({'enabled': True, 'host': '0.0.0.0', 'port': int(os.environ.get('PORT', 8765)), 'tokenIssueSecret': sec}); \
json.dump(d, open(p, 'w'), indent=2); \
print(f'[nanobot] WebUI Port: {ws[\\\"port\\\"]} | Secret: {sec}', flush=True)\" && exec nanobot gateway"]
