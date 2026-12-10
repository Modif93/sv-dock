#!/usr/bin/env bash
# git-identity-check.sh: 커밋 작성자(Git user.name, user.email)와 원격 플랫폼 토큰 소유자가 같은 계정인지 감사한다.
# 기본은 읽기 전용이다. --apply는 작업지시자 승인 뒤에만 쓰며 저장소 로컬 설정(git config --local)만 바꾼다.
# 토큰은 환경변수에서 읽어 curl 표준 입력으로만 넘기고 출력하지 않는다.
#   Gitea: GITEA_TOKEN, 헤더 "Authorization: token", {주소}/api/v1/user
#   GitHub: GH_TOKEN, 헤더 "Authorization: Bearer", https://api.github.com/user
# 사용: bash git-identity-check.sh [--apply] [--platform gitea|github]
set -euo pipefail

APPLY=0
PLATFORM=""
while [ $# -gt 0 ]; do
  case "$1" in
    --apply) APPLY=1 ;;
    --platform) PLATFORM="${2:-}"; shift ;;
    -h|--help) sed -n '2,8p' "$0"; exit 0 ;;
    *) echo "알 수 없는 옵션: $1" >&2; exit 2 ;;
  esac
  shift
done

fail() { echo "중단: $1" >&2; exit 2; }

git rev-parse --is-inside-work-tree >/dev/null 2>&1 || fail "Git 저장소 안에서 실행해야 한다."
ORIGIN="$(git remote get-url origin 2>/dev/null)" || fail "origin 원격이 없다."
case "$ORIGIN" in
  http://*|https://*) ;;
  *) fail "origin이 HTTP 또는 HTTPS 주소가 아니다." ;;
esac
HOST_PART="$(printf '%s' "$ORIGIN" | sed -E 's#^(https?://)([^@/]*@)?([^/]+)/.*#\1\3#')"

if [ -z "$PLATFORM" ]; then
  case "$HOST_PART" in
    https://github.com) PLATFORM=github ;;
    *) PLATFORM=gitea ;;
  esac
fi

case "$PLATFORM" in
  gitea)
    TOKEN_NAME=GITEA_TOKEN; SCHEME=token; USER_URL="$HOST_PART/api/v1/user"; NAME_FIELD=full_name ;;
  github)
    TOKEN_NAME=GH_TOKEN; SCHEME=Bearer; USER_URL="https://api.github.com/user"; NAME_FIELD=name ;;
  *) fail "--platform은 gitea 또는 github이어야 한다." ;;
esac

TOKEN="${!TOKEN_NAME:-}"
[ -n "$TOKEN" ] || fail "$TOKEN_NAME 환경변수가 없다."

RESP="$(printf 'Authorization: %s %s\n' "$SCHEME" "$TOKEN" \
  | curl -sS --max-time 5 -H @- -H 'Accept: application/json' -w '\n%{http_code}' "$USER_URL")" \
  || fail "토큰 소유자 조회 요청이 실패했다(연결)."
CODE="$(printf '%s' "$RESP" | tail -n 1)"
BODY="$(printf '%s' "$RESP" | sed '$d')"
[ "$CODE" = "200" ] || fail "토큰 소유자 조회 응답이 $CODE이다(401·403 인증·권한, 404 주소)."

read_field() {
  printf '%s' "$BODY" | python3 -c 'import json,sys; v=json.load(sys.stdin).get(sys.argv[1]); print((v or "").strip())' "$1"
}
LOGIN="$(read_field login)"
NAME="$(read_field "$NAME_FIELD")"
EMAIL="$(read_field email)"
[ -n "$LOGIN" ] || fail "응답에 login이 없다."
[ -n "$EMAIL" ] || fail "토큰 소유자의 이메일이 비어 있다. 추정하지 않는다. 작업지시자에게 쓸 이메일을 확인한다."
EXPECTED_NAME="${NAME:-$LOGIN}"

CUR_NAME="$(git config --get user.name || true)"
CUR_EMAIL="$(git config --get user.email || true)"
CUR_NAME_FROM="$(git config --show-origin --get user.name 2>/dev/null | cut -f1 || true)"
CUR_EMAIL_FROM="$(git config --show-origin --get user.email 2>/dev/null | cut -f1 || true)"

lower() { printf '%s' "$1" | tr '[:upper:]' '[:lower:]'; }
if [ "$CUR_NAME" = "$EXPECTED_NAME" ] && [ "$(lower "$CUR_EMAIL")" = "$(lower "$EMAIL")" ]; then
  STATUS=일치
else
  STATUS=불일치
fi

report() {
  echo "상태: $STATUS"
  echo "플랫폼: $PLATFORM"
  echo "토큰 소유자 login: $LOGIN"
  echo "기대 user.name: $EXPECTED_NAME"
  echo "기대 user.email: $EMAIL"
  echo "현재 user.name: ${CUR_NAME:-(없음)} [${CUR_NAME_FROM:-설정 없음}]"
  echo "현재 user.email: ${CUR_EMAIL:-(없음)} [${CUR_EMAIL_FROM:-설정 없음}]"
}

if [ "$STATUS" = 일치 ]; then
  report
  echo "적용: 하지 않음(이미 일치)"
  exit 0
fi

if [ "$APPLY" -eq 0 ]; then
  report
  echo "계획: git config --local user.name \"$EXPECTED_NAME\""
  echo "계획: git config --local user.email \"$EMAIL\""
  echo "적용: 하지 않음(감사 모드). 작업지시자 승인 뒤 --apply로 다시 실행한다."
  exit 0
fi

git config --local user.name "$EXPECTED_NAME"
git config --local user.email "$EMAIL"
CUR_NAME="$(git config --get user.name)"
CUR_EMAIL="$(git config --get user.email)"
CUR_NAME_FROM="$(git config --show-origin --get user.name | cut -f1)"
CUR_EMAIL_FROM="$(git config --show-origin --get user.email | cut -f1)"
[ "$CUR_NAME" = "$EXPECTED_NAME" ] || fail "적용 뒤 user.name이 기대값과 다르다. 더 높은 우선순위의 설정이 있는지 확인한다."
[ "$(lower "$CUR_EMAIL")" = "$(lower "$EMAIL")" ] || fail "적용 뒤 user.email이 기대값과 다르다."
CONFIG_FILE="$(git rev-parse --git-path config)"
if printf '%s\n' "$TOKEN" | grep -qF -f - "$CONFIG_FILE"; then
  fail "저장소 설정 파일에 토큰 값이 있다. 작업을 멈추고 작업지시자에게 알린다."
fi
STATUS=일치
report
echo "적용: git config --local 두 값을 썼다."
