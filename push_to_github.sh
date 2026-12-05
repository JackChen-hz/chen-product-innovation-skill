#!/usr/bin/env bash
# 一键建仓并推送技能到 GitHub。
# 用法：GITHUB_TOKEN=ghp_xxx bash push_to_github.sh [仓库名]
# Token 需要 repo 权限（Fine-grained token 勾 Contents: read/write）。
set -euo pipefail

REPO="${1:-chen-product-innovation-skill}"
: "${GITHUB_TOKEN:?请先设置 GITHUB_TOKEN（带 repo 权限的 Personal Access Token）}"

OWNER="${GITHUB_OWNER:-$(curl -fsSL -H "Authorization: Bearer ${GITHUB_TOKEN}" \
  -H "Accept: application/vnd.github+json" https://api.github.com/user \
  | python -c 'import sys,json; print(json.load(sys.stdin)["login"])')}"

echo "目标：https://github.com/${OWNER}/${REPO}"

# 仓库已存在时忽略 422，继续推送
curl -fsS -X POST -H "Authorization: Bearer ${GITHUB_TOKEN}" \
  -H "Accept: application/vnd.github+json" https://api.github.com/user/repos \
  -d "{\"name\":\"${REPO}\",\"private\":false,\"description\":\"陈绛平《产品创新创意方法》结构化教学知识库 WorkBuddy Skill（作者本人授权）\"}" \
  >/dev/null 2>&1 || true

cd "$(dirname "$0")"
git init -q -b main
git add -A
git -c user.name="${GIT_AUTHOR_NAME:-Chen Jiangping}" \
    -c user.email="${GIT_AUTHOR_EMAIL:-author@users.noreply.github.com}" \
    commit -q -m "feat: 发布产品创新创意方法 WorkBuddy Skill v1.0.0"
git remote remove origin 2>/dev/null || true
git remote add origin "https://x-access-token:${GITHUB_TOKEN}@github.com/${OWNER}/${REPO}.git"
git push -q -u origin main

echo "完成：https://github.com/${OWNER}/${REPO}"
