# API 본문의 비ASCII 문자 손상과 변형

방법론과 함께 배포하는 일반 사례다. 특정 저장소의 사건을 교훈과 절차만 남겨 다시 썼으며, 이 저장소에서 실행한 결과가 아니다.  
사례가 두 가지다. 사례 1은 일부 글자가 U+FFFD로 깨진 것이고, 사례 2는 글자가 `\uXXXX` 문자열로 바뀐 것이다. 두 사례 모두 쓰기 응답은 성공(2xx)이었고, 다시 조회한 본문을 보낸 원본과 비교해야 찾을 수 있었다.

저장 위치: `mydocs/troubleshooting/non-ascii-json-corruption.md`.  
사용 방법은 [문제 기록 안내](./README.md)를 따른다.

## 문서 정보

- 출처: 방법론 일반 사례
- 기록 시각 (KST): 2026-11-21 00:11:34 (사례 1), 2026-12-09 15:06:16 (사례 2)
- 관련 task·단계 문서: 없음
- 분류: 인코딩·원격

## 증상

### 사례 1: U+FFFD로 깨짐

- REST API로 이슈를 만든 뒤 본문 한글 대부분은 정상인데 일부 글자가 `���`(U+FFFD)로 저장됐다.
- 화면 문제가 아니었다. 생성 직후 API로 다시 조회한 응답에도 U+FFFD가 있었다.
- 같은 방식의 다른 요청에서도 다른 위치의 글자가 손상되어 재발했다.

### 사례 2: `\uXXXX` 문자열로 바뀜

- 사례 1의 해결대로 비ASCII를 모두 escape한 ASCII JSON으로 PR을 만들었다. 보낸 파일의 비ASCII 바이트는 0개였다.
- 다시 조회한 본문에서 한 곳이 바뀌어 있었다. 바로 앞 글자 하나(공백이나 괄호)와 한글 한 글자가 사라지고, 그 자리에 그 한글의 escape 문자열 여섯 글자가 그대로 들어갔다. 예: `전체를 출력해` → `전체를\ucd9c력해`, `않는지)과` → `않는지\uacfc`.
- U+FFFD는 없었다. U+FFFD와 핵심 문구만 확인하는 방법으로는 찾지 못했다.
- PR 네 개를 만들 때마다 한 곳씩 생겼다. 그중 셋은 같은 escape JSON을 PATCH로 다시 보내 고쳐졌다.
- 다른 하나는 escape JSON으로 PATCH하자 고치려던 곳은 고쳐졌지만 다른 한 곳이 같은 모양으로 바뀌었다. 같은 JSON으로 한 번 더 보내도 같은 자리가 똑같이 바뀌었다. 같은 요청이면 같은 결과가 나왔다.
- 같은 본문을 escape하지 않은 UTF-8 JSON 파일로 PATCH하자 원본과 같아졌다.

## 재현 조건

```sh
# 사례 1: 한글을 명령 문자열에 직접 넣는다
printf '%s' '{"title":"제목","body":"한글 본문"}' > body.json
curl -sS -X POST "$API/issues" -H "Authorization: token $GITEA_TOKEN" \
  -H "Content-Type: application/json; charset=utf-8" --data-binary @body.json

# 사례 2: 한글이 많은 긴 본문을 escape한 ASCII JSON으로 보낸다
python3 -c 'import json,sys; print(json.dumps({"body": open(sys.argv[1], encoding="utf-8").read()}, ensure_ascii=True))' \
  body.md > body.json
curl -sS -X PATCH "$API/pulls/{번호}" -H "Authorization: token $GITEA_TOKEN" \
  -H "Content-Type: application/json" --data-binary @body.json
```

- 환경: 사례 1은 에이전트 도구 입력 → 셸 명령 문자열 → JSON → HTTP 본문으로 이어지는 경로. 사례 2는 스크립트가 만든 JSON 파일 → `curl --data-binary` → Gitea REST API.
- 입력: 사례 1은 한글이 든 이슈 제목과 본문. 사례 2는 한글이 많은 2,000자 이상의 PR 본문. 바뀌는 자리는 본문마다 다르고, 바이트 위치에서 규칙(1,024·4,096 경계 등)은 찾지 못했다.

## 원인

- 사례 1: 서버가 한글 전체를 잘못 읽은 것이 아니다. 같은 요청의 다른 한글은 정상이었다. 비ASCII 문자열이 여러 경계를 지나는 동안 요청 전에 일부가 손상됐다. 어느 한 계층인지는 확정하지 못했다. `charset`만 붙여서는 해결되지 않았다.
- 사례 2: 확정하지 못했다. 보낸 파일에는 문제가 없었고, 같은 내용을 UTF-8로 보내면 바뀌지 않았다. escape 문자열(`\uXXXX`)을 해석하는 쪽 어딘가에서 일부를 글자로 바꾸지 못하고 앞 글자까지 먹은 것으로 추정한다.
- 관련 관찰(원인 미확정): 에이전트의 파일 쓰기 도구에 `\uXXXX` 문자열이 든 글을 넘기자, 도구가 그 문자열을 한글 한 글자로 바꿔 저장했다. 방향이 반대라 사례 2와 원인이 같은지는 모른다. escape 문자열을 문서에 그대로 남기려면 스크립트로 쓰고 `grep`으로 남았는지 확인한다.

## 해결

사례 1: 손상된 글을 고친 뒤, JSON의 비ASCII 문자를 모두 `\uXXXX`로 escape해 ASCII만 담은 본문으로 보냈다. JSON 해석기가 원래 문자로 되돌린다.

```sh
python3 -c 'import json,sys; print(json.dumps({"title":sys.argv[1],"body":open(sys.argv[2], encoding="utf-8").read()}, ensure_ascii=True))' \
  "$TITLE" body.md > body.json
LC_ALL=C grep -c '[^ -~]' body.json   # 0이어야 한다
curl -sS -X POST "$API/issues" -H "Authorization: token $GITEA_TOKEN" \
  -H "Content-Type: application/json" --data-binary @body.json
```

사례 2: 다시 조회한 본문과 원본의 차이를 찾고, 같은 원본을 escape하지 않은 UTF-8 JSON 파일로 PATCH했다. 한글은 명령 인수가 아니라 스크립트가 쓴 파일로만 넘겼다.

```sh
python3 -c 'import json,sys; open(sys.argv[2],"w",encoding="utf-8").write(json.dumps({"body": open(sys.argv[1], encoding="utf-8").read()}, ensure_ascii=False))' \
  body.md body.json
curl -sS -X PATCH "$API/pulls/{번호}" -H "Authorization: token $GITEA_TOKEN" \
  -H "Content-Type: application/json; charset=utf-8" --data-binary @body.json
```

## 재발 방지

- 한글이 든 제목·본문은 명령 인수에 넣지 않고, 스크립트로 JSON 파일을 만들어 보낸다. 기본은 비ASCII를 escape한 ASCII JSON이다.
- 쓰기 응답만 믿지 않는다. 보낸 뒤 번호로 다시 조회해 제목·본문이 보낸 원본 전체와 같은지 비교한다. U+FFFD와 핵심 문구만 보면 사례 2를 놓친다.
- 다르면 차이 위치를 확인하고, 같은 원본을 다른 형식(escape JSON ↔ UTF-8 JSON 파일)으로 한 번 PATCH한 뒤 다시 비교한다. 그래도 다르면 멈추고 보고한다.
- 손상을 확인하기 전에 같은 POST를 다시 보내지 않는다. 조회로 중복 생성을 막는다.
- 인증 헤더와 토큰은 본문 파일이나 로그에 넣지 않는다.

## 검증

```sh
curl -sS "$API/pulls/{번호}" -H "Authorization: token $GITEA_TOKEN" > got.json
python3 - got.json body.md <<'EOF'
import json, re, sys, difflib
got = json.load(open(sys.argv[1]))["body"]
src = open(sys.argv[2], encoding="utf-8").read()
print("same", got == src, "fffd", got.count("\ufffd"), "escape", len(re.findall(r"\\u[0-9a-fA-F]{4}", got)))
for op in difflib.SequenceMatcher(None, src, got, autojunk=False).get_opcodes():
    if op[0] != "equal":
        print(op[0], repr(src[op[1]:op[2]]), "->", repr(got[op[3]:op[4]]))
EOF
```

- 통과 조건: `same True`이고 차이 줄이 없다. 원본에 escape 문자열이 없으면 `escape 0`이다.

## 참고

- [Git 절차 매뉴얼의 비ASCII 본문](../manual/git_workflow_guide.md#비ascii-본문)
- [Git 절차 매뉴얼의 Gitea REST API](../manual/git_workflow_guide.md#gitea-rest-api)

## 감사로그

| 기록 시각 (KST)     | 스킬                | 확인 방식               | 적용 내용·한계                                                                                                                                                                               |
| ------------------- | ------------------- | ----------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| 2026-11-21 00:11:34 | `technical-writing` | 앞서 호출한 지침 재사용 | 하이퍼-워터폴 운영 기록 한 건을 원본 저장소를 특정하는 값 없이 REDD 용어로 다시 썼다. 원본의 실제 결과는 옮기지 않고 통과 조건만 적었다.                                                     |
| 2026-11-21 00:11:34 | `eli5`              | 앞서 호출한 지침 재사용 | 증상을 에이전트가 실제로 보게 되는 장면으로 먼저 적고, 재발 방지를 행동 단위 목록으로 적었다.                                                                                                |
| 2026-12-09 15:06:16 | `technical-writing` | 앞서 호출한 지침 재사용 | 사례 2(escape 문자열로 바뀜)를 더하고 제목을 넓혔다. 재발 방지와 검증을 원본 전체 비교와 형식을 바꾼 재전송으로 고쳤다. 특정 저장소의 번호는 쓰지 않았다. escape 문자열은 스크립트로 넣었다. |
