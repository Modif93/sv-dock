# 문제 기록

troubleshooting은 실패·장애·어려운 문제의 원인과 해결을 재발 방지 기록으로 보존하는 영역이다.  
다음 작업의 에이전트가 같은 함정에 빠지지 않도록, 무엇을 확인해야 하는지를 남긴다.

## 언제 읽나

요구사항, 분석서, 계획서, 수행보고서, 결과보고서를 쓰기 전에 아래 색인에서 관련 기록을 찾는다.  
찾는 순서와 단계 문서에 남길 내용은 [문제 기록 참조 방법](../manual/troubleshooting_reference_guide.md)을 따른다.

## 기록 대상

- 같은 실패가 다른 task에서도 반복될 수 있는 문제.
- 해결 과정 자체가 이후 작업의 중요한 맥락인 문제.
- 승인 절차를 어긴 일처럼 모든 작업에 적용되는 교훈.

다음은 기록하지 않는다.

- 원인을 밝히지 않은 실패 로그.
- 원인 없는 추측. 추정이면 추정이라고 밝힌다.
- 검증하지 않은 해결 선언.

한 task 안에서 끝나는 분석과 보정은 그 task의 단계 문서에 남긴다. 다른 task에서도 쓸 교훈만 이 영역에 옮긴다.

## 파일과 양식

- 파일명: `{주제}.md`. 주제는 영문 소문자와 하이픈으로 쓴다. 예: `remote-unreachable.md`.
- 날짜와 task 번호는 파일명에 넣지 않고 `문서 정보`에 적는다.
- 새 파일을 만들기 전에 이 폴더의 파일 목록과 색인을 확인한다. 같은 주제가 이미 있으면 그 파일에 사례를 덧붙인다.
- 양식: [문제 기록 양식](../_templates/troubleshooting.md).
- 필수 절: 증상, 재현 조건, 원인, 해결, 재발 방지, 검증, 참고.

## 출처

| 출처             | 뜻                                                                                                          |
| ---------------- | ----------------------------------------------------------------------------------------------------------- |
| 방법론 일반 사례 | 방법론과 함께 배포한 사례다. 특정 저장소의 사건을 일반화해 다시 썼으며, 이 저장소에서 실행한 결과가 아니다. |
| 이 저장소 기록   | 이 저장소의 task에서 실제로 겪고 확인한 기록이다. `문서 정보`에 관련 task와 단계 문서를 연결한다.           |

## 기록 절차

1. 문제를 발견한 task의 단계 문서에 먼저 원인·조치·재검사를 적는다.
2. 다른 task에서도 쓸 교훈이면 이 영역에 기록하는 일을 그 task의 범위에 넣는다. 범위 밖이면 승인을 받는다.
3. 양식으로 기록하고 아래 색인에 행을 더한다.
4. 단계 문서의 `참고 트러블슈팅`에 이 기록을 연결한다.

## 색인

| 기록                                                                                 | 주제                                                         | 출처             |
| ------------------------------------------------------------------------------------ | ------------------------------------------------------------ | ---------------- |
| [worktree-document-location.md](./worktree-document-location.md)                     | 분리 worktree에 만든 문서가 작업지시자 화면에 보이지 않음    | 방법론 일반 사례 |
| [worktree-branch-occupation.md](./worktree-branch-occupation.md)                     | task 브랜치가 기본 작업 폴더를 점유함                        | 방법론 일반 사례 |
| [remote-unreachable.md](./remote-unreachable.md)                                     | 원격 플랫폼 접속 불가와 CLI 부재                             | 방법론 일반 사례 |
| [artifact-before-identifier.md](./artifact-before-identifier.md)                     | 번호 발급 전에 산출물을 먼저 씀                              | 방법론 일반 사례 |
| [approval-scope-overreach.md](./approval-scope-overreach.md)                         | "진행" 지시를 전체 단계 승인으로 해석함                      | 방법론 일반 사례 |
| [non-ascii-json-corruption.md](./non-ascii-json-corruption.md)                       | API 본문의 비ASCII 문자 손상과 변형                          | 방법론 일반 사례 |
| [git-profile-token-owner-mismatch.md](./git-profile-token-owner-mismatch.md)         | 커밋 작성자와 플랫폼 작성자가 다른 계정으로 기록됨           | 방법론 일반 사례 |
| [windows-powershell-encoding-read.md](./windows-powershell-encoding-read.md)         | Windows PowerShell 5.1에서 BOM 없는 UTF-8 문서의 한글이 깨짐 | 방법론 일반 사례 |
| [human-correction-not-recorded.md](./human-correction-not-recorded.md)               | 작업지시자의 교정이 원천 문서에 기록되지 않음                | 방법론 일반 사례 |
| [default-branch-without-upstream.md](./default-branch-without-upstream.md)           | 추적 원격이 없는 기본 브랜치에서 PR 병합 뒤 정리가 실패함    | 방법론 일반 사례 |
| [secret-config-file-printed.md](./secret-config-file-printed.md)                     | 설정 파일 전체를 출력해 토큰 값이 노출됨                     | 방법론 일반 사례 |
| [file-emptied-by-write-before-read.md](./file-emptied-by-write-before-read.md)       | 읽기 전에 쓰기 모드로 열어 파일이 비워짐                     | 방법론 일반 사례 |
| [check-without-input-reported-as-pass.md](./check-without-input-reported-as-pass.md) | 검사 대상 없이 실행한 검사를 통과로 보고함                   | 방법론 일반 사례 |
| [uncommitted-intake-across-sessions.md](./uncommitted-intake-across-sessions.md)     | 다른 세션의 접수 기록이 커밋되지 않고 공용 파일에 섞임       | 방법론 일반 사례 |

## 감사로그

| 기록 시각 (KST)     | 스킬                | 확인 방식               | 적용 내용·한계                                                                                   |
| ------------------- | ------------------- | ----------------------- | ------------------------------------------------------------------------------------------------ |
| 2026-11-21 00:00:32 | `technical-writing` | 앞서 호출한 지침 재사용 | 다른 영역 안내(reviews)의 구성을 따라 목적, 기록 대상과 제외, 파일 규칙, 절차, 색인 순서로 썼다. |
| 2026-11-21 00:00:32 | `eli5`              | 앞서 호출한 지침 재사용 | task 문서에 남길 것과 이 영역에 옮길 것의 경계를 한 문장으로 먼저 적었다.                        |
| 2026-11-21 00:11:48 | `technical-writing` | 앞서 호출한 지침 재사용 | 색인에 방법론 일반 사례 9행을 더했다.                                                            |
| 2026-12-04 11:25:52 | `technical-writing` | 앞서 호출한 지침 재사용 | task-015에서 색인에 방법론 일반 사례 1행을 더했다.                                               |
| 2026-12-07 19:40:47 | `technical-writing` | 앞서 호출한 지침 재사용 | 색인에 `secret-config-file-printed.md` 행을 더했다.                                              |
| 2026-12-07 20:24:05 | `technical-writing` | 앞서 호출한 지침 재사용 | 색인에 `uncommitted-intake-across-sessions.md` 행을 더했다.                                      |
| 2026-12-09 15:07:13 | `technical-writing` | 앞서 호출한 지침 재사용 | `non-ascii-json-corruption.md` 행의 주제를 고치고 새 기록 두 행을 더했다. 두 벌을 같이 고쳤다.   |
