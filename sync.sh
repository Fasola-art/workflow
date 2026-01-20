#!/bin/bash

# GitHub 동기화 스크립트
# 사용법: ./sync.sh "커밋 메시지"

MESSAGE=$1
if [ -z "$MESSAGE" ]; then
  MESSAGE="Update: $(date '+%Y-%m-%d %H:%M:%S')"
fi

echo "--- 동기화 시작 ---"

# 1. 변경 사항 추가
git add .

# 2. 커밋
git commit -m "$MESSAGE"

# 3. 푸시 (main 브랜치 기준)
git push origin main

echo "--- 동기화 완료 ---"
