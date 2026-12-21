#!/usr/bin/env sh

export PATH="$HOME/.bun/bin:$PATH"

# 确保脚本抛出遇到的错误
set -e

# 设置工作目录和分支
WORK_DIR=/data/smbx-world-homepage
BRANCH=main # 根据需要修改分支名

# 进入工作目录
cd $WORK_DIR || exit

# 拉取最新代码
git pull origin $BRANCH

# 依赖文件变化或依赖缺失时才安装
STATE_DIR="${XDG_CACHE_HOME:-$HOME/.cache}/deploy-deps"
STATE_FILE="$STATE_DIR/$(basename "$WORK_DIR").sha256"
DEPENDENCY_FINGERPRINT=$(sha256sum package.json bun.lock | sha256sum | cut -d' ' -f1)
mkdir -p "$STATE_DIR"
if [ ! -d node_modules ] || [ ! -f "$STATE_FILE" ] || [ "$(cat "$STATE_FILE")" != "$DEPENDENCY_FINGERPRINT" ]; then
  echo "安装依赖..."
  bun install
  printf '%s\n' "$DEPENDENCY_FINGERPRINT" > "$STATE_FILE"
else
  echo "依赖文件未变化，跳过 bun install。"
fi

# 构建
bun run build

# 将构建结果复制到目标路径
echo "**************************** 本地部署 *************************"
rsync -av --checksum --delete dist/ /data/wwwroot/www.smbx.world/
chown -R www-data:www-data /data/wwwroot/www.smbx.world/
echo "**************************** 部署成功 *************************"
