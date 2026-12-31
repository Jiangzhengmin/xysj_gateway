#!/usr/bin/env bash
# 打包 Linux 演示包
# 用法： bash scripts/package-demo.sh /opt/xysj/gateway 0.1.0
# 输出： dist/xysj-gateway-demo-<ver>-linux-x64.tar.gz
set -euo pipefail

SRC="${1:-/opt/xysj/gateway}"
VER="${2:-0.1.0}"
OUT="dist"

[ -d "$SRC" ] || { echo "源目录不存在：$SRC" >&2; exit 1; }
mkdir -p "$OUT"
STAGE="$(mktemp -d)"
PKG="$STAGE/gateway"
mkdir -p "$PKG"

echo "复制文件（排除 logs / ai-cap-test / *.pdb）…"
# 运行残留不进包；日志目录留空壳
tar -C "$SRC" \
    --exclude='./logs/*' \
    --exclude='./ai-cap-test/*' \
    --exclude='*.pdb' \
    -cf - . | tar -C "$PKG" -xf -
# 老版本 SDK 不支持 --exclude 时用 rsync 兜底：
#   rsync -a --exclude logs/ --exclude ai-cap-test/ --exclude '*.pdb' "$SRC"/ "$PKG"/

for d in logs data media uploads AI_Inference Vision_Inspect zutai-upload; do
  mkdir -p "$PKG/$d"
done

echo "清理配置中的本机私有信息…"
CFG="$PKG/appsettings.json"
if [ -f "$CFG" ]; then
  sed -i -E \
    -e 's/("NodeName": *")[^"]*"/\1信优演示网关"/' \
    -e 's/("NodeID": *")[^"]*"/\1XYSJ_DEMO"/' \
    -e 's/("ApiKey": *")[^"]*"/\1"/' \
    -e 's/("ExternalUrl": *")[^"]*"/\1"/' \
    -e 's/("ServerAddr": *")[^"]*"/\1"/' \
    -e 's/("AuthToken": *")[^"]*"/\1"/' \
    -e 's/("ServerUrl": *")[^"]*"/\1http:\/\/127.0.0.1:8086\/"/' \
    -e 's/("Token": *")[^"]*"/\1"/' \
    "$CFG"
  rm -f "$PKG/appsettings.json.bak"
fi

cat > "$PKG/start.sh" <<'EOF'
#!/usr/bin/env bash
cd "$(dirname "$0")"
chmod +x ./XYSJ_Task_Center ./media/mediamtx 2>/dev/null || true
exec ./XYSJ_Task_Center
EOF
chmod +x "$PKG/start.sh"

TAR="$OUT/xysj-gateway-demo-$VER-linux-x64.tar.gz"
echo "打包到 $TAR …"
tar -C "$STAGE" -czf "$TAR" gateway
rm -rf "$STAGE"

echo "完成：$TAR（$(du -h "$TAR" | cut -f1)）"
