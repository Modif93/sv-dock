# Git 절차 매뉴얼

ITK 하나는 이슈 하나, task 하나는 브랜치 하나와 PR 하나다.  
커밋·push·PR·병합은 작업지시자 승인을 받은 뒤에 남기는 기록이다. 어느 것도 승인을 대신하지 않는다.  
규칙은 [AGENTS.md의 Git 절차](../../AGENTS.md#git-절차)에 있고, 이 매뉴얼은 그 규칙을 실행하는 순서와 명령을 적는다.

```text
ITK 접수 → 이슈 생성 → 기록 커밋(기본 브랜치) → task 착수 커밋 → task 브랜치 → 승인마다 커밋 → 결과서와 PR → 완료 승인 → 병합·종결 → (마지막 task면) 이슈 닫기
```

원격 작업(push, 이슈, PR, 병합) 전에는 [원격 작업 전 점검](#원격-작업-전-점검)부터 한다.  
절차는 플랫폼 이름 없이 쓰고, 플랫폼마다 다른 명령은 [플랫폼 대응 표](#플랫폼-대응-표)에서 찾는다.

## Git 작업과 승인

승인 원천은 intake의 `승인 이력`뿐이다.  
다음은 작업지시자 승인이 아니다.

- 이슈 댓글, PR 리뷰의 승인 표시, PR 병합 버튼을 누를 수 있는 상태.
- 커밋·push 성공, 원격의 자동 검사 통과.

플랫폼이 병합 전에 리뷰 승인을 요구하면 작업지시자의 리뷰 승인을 병합 조건으로 조회한다. 그래도 승인 원천은 `승인 이력`이다. 절차는 [리뷰를 요구하는 저장소](#리뷰를-요구하는-저장소)에 있다.

Git 작업은 해당 승인을 `승인 이력`에 기록한 뒤에 한다.  
승인받지 않은 단계의 결과는 커밋할 수 있어도 병합하지 않는다.
승인을 요청할 때 승인 후 행동에 그 승인 뒤 할 커밋·push·병합을 함께 적는다.  
그래서 [단계 전환](./approval_workflow.md#단계-전환)의 승인 후 허용되는 작업에는 그 단계의 Git 작업이 포함된다.

## 저장소 준비

방법론을 처음 적용할 때 한 번 한다.

| 저장소 상태                              | 할 일                                                                                                    |
| ---------------------------------------- | -------------------------------------------------------------------------------------------------------- |
| Git 저장소가 아니다                      | `git init -b main`, OS·편집기 파일을 무시하는 `.gitignore`, 템플릿을 담은 첫 커밋                        |
| Git 저장소이고 커밋하지 않은 작업이 있다 | `.gitignore`를 확인하고 기존 작업을 기준선 커밋 하나로 남긴다. 커밋 전후 경로 목록과 SHA-256을 비교한다. |
| 원격을 쓴다                              | 원격 저장소 생성과 권한 설정은 작업지시자가 한다. 에이전트는 `git remote -v`로 확인만 한다.              |

기본 브랜치 이름은 저장소의 설정을 따른다. 아래 예시는 `main`으로 적는다.

## 플랫폼 대응 표

공통 절차의 각 동작을 플랫폼별 명령으로 옮긴 표다.  
`{주소}`, `{소유자}`, `{저장소}`는 `git remote get-url origin`에서 얻는다. `$API`는 Gitea에서 `$GITEA_URL/api/v1/repos/{소유자}/{저장소}`다.

| 동작                        | Gitea                                                                                                                                                                                         | GitHub                                                                                                                           |
| --------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | -------------------------------------------------------------------------------------------------------------------------------- |
| 연결 점검                   | `curl -sS --max-time 5 -o /dev/null -w '%{http_code}' "$GITEA_URL/api/v1/version"`                                                                                                            | `gh api rate_limit --jq .rate.remaining`                                                                                         |
| 토큰 소유자 확인            | `curl -sS --max-time 5 "$GITEA_URL/api/v1/user" -H "Authorization: token $GITEA_TOKEN"`의 `login`                                                                                             | `gh api user --jq .login`                                                                                                        |
| 이슈 중복 조회              | `GET $API/issues?state=all&type=issues&limit=50`의 결과에서 제목이 `ITK-NNN`으로 시작하는 항목(50건이 넘으면 `page`로 이어서)                                                                 | `gh issue list --state all --limit 100 --json number,title`의 결과를 제목으로 거른다                                             |
| PR 중복 조회                | `GET $API/pulls?state=all`에서 `head.label`이 `task-NNN`인 항목(브랜치를 지운 PR은 `head.ref`가 `refs/pull/{번호}/head`로 바뀐다)                                                             | `gh pr list --state all --head task-NNN`                                                                                         |
| 생성 뒤 확인                | `GET $API/issues/{번호}` 또는 `GET $API/pulls/{번호}`                                                                                                                                         | `gh issue view {번호} --json title,body,state`, `gh pr view {번호} --json title,body,state`                                      |
| 본문 전달                   | JSON 파일을 `--data-binary @body.json`                                                                                                                                                        | `--body-file body.md`, REST는 같은 JSON 파일                                                                                     |
| 보호 규칙 조회              | `GET $API/branch_protections`에서 `branch_name`이 기본 브랜치인 규칙의 `required_approvals`, `dismiss_stale_approvals`, `block_on_rejected_reviews`. 권한이 없으면(403) 작업지시자에게 묻는다 | `gh pr view {번호} --json reviewDecision`. 값이 비어 있으면 리뷰를 요구하지 않는다. 보호 규칙 원문 조회는 관리자 권한이 필요하다 |
| 리뷰 상태 조회              | `GET $API/pulls/{번호}/reviews`에서 작업지시자 계정(`user.login`)의 마지막 리뷰가 `state: APPROVED`이고 `stale`·`dismissed`가 거짓인지                                                        | `gh pr view {번호} --json reviewDecision,latestReviews`에서 `reviewDecision`이 `APPROVED`인지                                    |
| 병합 커밋으로 병합          | `POST $API/pulls/{번호}/merge`에 `{"Do":"merge","delete_branch_after_merge":true}`                                                                                                            | `gh pr merge {번호} --merge --delete-branch`                                                                                     |
| 커밋 SHA로 고정한 문서 링크 | `{주소}/{소유자}/{저장소}/src/commit/{sha}/{경로}`                                                                                                                                            | `https://github.com/{소유자}/{저장소}/blob/{sha}/{경로}`                                                                         |
| 토큰 환경변수               | `GITEA_TOKEN`(예시 이름)                                                                                                                                                                      | `GH_TOKEN`(`gh` 규약)                                                                                                            |

GitHub에서 `gh` 없이 REST를 쓸 때는 `https://api.github.com`에 `Authorization: Bearer $GH_TOKEN` 헤더로 같은 동작을 한다(`/rate_limit`, `/user`, `/repos/{소유자}/{저장소}/issues`, `/pulls`).

## 원격 작업 전 점검

원격에 쓰기 전에 연결을 짧게 점검한다. 플랫폼 API와 `git ls-remote`가 둘 다 통과해야 쓰고, 하나라도 실패하면 쓰지 않는다.  
점검을 스크립트로 실행할 때는 실패한 명령에서 바로 멈추게 쓴다. 결과를 출력만 하고 다음 쓰기 명령으로 넘어가지 않는다.

```sh
# Git 원격: 10초 동안 거의 받지 못하면 중단한다
GIT_HTTP_LOW_SPEED_LIMIT=1000 GIT_HTTP_LOW_SPEED_TIME=10 git ls-remote --heads origin
# 플랫폼 API: 플랫폼 대응 표의 연결 점검 행을 쓴다(제한 시간 5초)
```

응답은 다음처럼 나눠 보고한다.

| 결과                | 분류      | 할 일                                                                         |
| ------------------- | --------- | ----------------------------------------------------------------------------- |
| 200                 | 정상      | 계속한다.                                                                     |
| 401, 403            | 인증·권한 | 다시 보내지 않는다. 토큰 설정과 권한 확인을 작업지시자에게 요청한다.          |
| 403(남은 요청 수 0) | 요청 한도 | 인증 문제와 따로 적는다. 한도가 다시 채워지는 시각 뒤에 재개한다.             |
| 404                 | 경로·번호 | 주소, 소유자, 저장소, 번호를 다시 확인한다. 새 항목을 만들어 대신하지 않는다. |
| timeout, 연결 거부  | 원격 불가 | 원격 작업을 보류하고 아래 장애 처리를 따른다.                                 |

쓰기 요청이 응답 없이 끝나면 같은 요청을 다시 보내지 않는다. 플랫폼 대응 표의 중복 조회 행으로 이미 만들어졌는지 먼저 확인한다.  
검색 기능은 색인이 늦게 반영되어 방금 만든 항목을 찾지 못할 수 있다. 중복 조회는 목록 조회로, 생성 뒤 확인은 번호 조회로 한다.

원격이 끊긴 동안에는 다음을 지킨다.

- 로컬 커밋과 승인 기록은 지우거나 되돌리지 않는다.
- push, PR 생성, 병합 확인, 이슈 닫기는 보류한다.
- 번호가 필요한 새 이슈는 임시 번호를 지어내지 않고, 등록할 수 없다는 사실과 준비한 초안만 보고한다.

복구되면 순서대로 재개한다.

1. 위 점검을 다시 한다.
2. 원격의 이슈·PR 상태와 로컬 기록을 대조한다.
3. 보류한 원격 작업을 원래 승인 게이트 순서로 재개한다.
4. 둘이 다르면 원격 값을 덮어쓰지 않고 작업지시자에게 보고한다.

원격이 오래 끊기면 [원격이 없을 때](#원격이-없을-때)의 로컬 규칙으로 바꿀지, 완료 승인된 task를 [오프라인 병합 인계](./offline_handoff_guide.md)로 넘길지 작업지시자에게 묻는다.  
관련 사례: [원격 플랫폼 접속 불가](../troubleshooting/remote-unreachable.md), [번호 발급 전에 산출물을 먼저 씀](../troubleshooting/artifact-before-identifier.md).

## 작성자와 인증 확인

새 커밋과 플랫폼 쓰기 작업 전에, 커밋 작성자와 플랫폼 작성자가 작업지시자가 정한 같은 계정인지 확인한다.

| 기록               | 정하는 설정                     | 확인 방법                                                         |
| ------------------ | ------------------------------- | ----------------------------------------------------------------- |
| 커밋 작성자·커미터 | Git의 `user.name`, `user.email` | `git config --show-origin --get-all user.name`, `user.email`      |
| 이슈·PR 작성자     | API 요청에 쓴 토큰의 소유자     | 플랫폼 대응 표의 토큰 소유자 확인 행                              |
| push 인증          | 자격 증명 도우미의 사용자       | 위 둘과 별개다. 그 사용자 이름을 토큰 소유자의 근거로 쓰지 않는다 |

- 출력은 계정 이름 같은 공개 식별자와 비교 결과만 남긴다. 토큰 값은 출력하지 않는다.
- 두 작성자가 다르면 작업지시자가 쓸 계정을 정한다. 그 뒤 저장소 로컬 프로필(`git config --local`)을 맞춘다. `user.email`은 확인된 값만 쓰고 추정하지 않는다.
- 리뷰를 요구하는 저장소에서는 작업지시자가 에이전트 전용 계정을 정한다. 커밋 작성자, push 자격 증명, 이슈·PR 작성자를 모두 그 계정으로 맞추고, 작업지시자 계정은 리뷰에만 쓴다. PR 작성자가 자기 PR을 승인할 수 없는 플랫폼이 있기 때문이다.
- 지난 커밋과 PR은 고치지 않는다. 이력 재작성은 별도 승인 없이는 하지 않는다.

관련 사례: [커밋 작성자와 플랫폼 작성자가 다른 계정](../troubleshooting/git-profile-token-owner-mismatch.md).

## 이슈

ITK를 접수하면 이슈를 하나 만든다.

- 제목: `ITK-NNN {지시 요약}`.
- 본문: ITK 문서 경로와 한두 줄 요약. 지시 원문 전체는 ITK 문서에 두고 이슈에 복사하지 않는다.
- 이슈 번호를 ITK `문서 정보`의 `이슈` 칸에 적는다.

ITK 하나에서 REQ·task가 여러 개 나와도 이슈는 하나다. task마다 PR이 그 이슈를 참조한다.

## 접수·요구사항 기록의 커밋

번호를 발급하거나 착수를 알리는 기록은 기본 브랜치에 먼저 커밋·push한다. 작업 브랜치는 그 커밋 뒤의 기본 브랜치에서 딴다.  
기본 브랜치가 번호의 단일 발급처가 되어, 동시에 진행하는 브랜치가 같은 번호를 고르지 않는다.

| 시점                               | 기본 브랜치에 커밋할 기록                                                      | 커밋 제목                          |
| ---------------------------------- | ------------------------------------------------------------------------------ | ---------------------------------- |
| 접수(이슈 번호를 ITK에 적은 뒤)    | ITK 문서, intake 색인 행, 등록부 행, 추적표 대기 행                            | `ITK-NNN 접수: {요약}`             |
| 확인 답변, 요구사항 도출·승인      | ITK 답변·`승인 이력` 행, REQ 문서, 요구사항 색인 행, 등록부 행, 추적표 체인 행 | `ITK-NNN 요구사항: REQ-NNN {요약}` |
| task 착수(분석서를 쓰기 시작할 때) | task 색인 행, 추적표 `현재 체인`의 task 칸                                     | `task-NNN 착수: REQ-NNN`           |
| 외부 PR 검토 접수                  | 등록부의 REV 행                                                                | `REV-NNN 접수: {요약}`             |

- 커밋 전에 기본 브랜치를 원격에 맞춘다([기본 브랜치가 앞서 있다](#기본-브랜치가-앞서-있다)). push가 거절되면 다른 쪽이 먼저 번호를 가져간 것이다. 기본 브랜치를 다시 맞추고 다음 빈 번호로 고쳐 커밋한다.
- task 번호는 착수 커밋을 push해 정한다. push가 된 뒤에 `task-NNN` 브랜치를 딴다.
- 접수 커밋은 승인이 필요 없는 기록이다. 요구사항 커밋은 요구사항 승인을 `승인 이력`에 기록한 뒤에 한다. 어느 커밋도 승인을 대신하지 않는다.
- 착수 뒤의 승인 이력·상태 갱신은 task 브랜치에 커밋한다([커밋 시점과 메시지](#커밋-시점과-메시지)).
- 기본 브랜치에 직접 push할 수 없는 저장소(보호 규칙)는 같은 기록을 `intake-ITK-NNN` 브랜치로 올리고 PR로 병합한 뒤 다음 단계로 간다. 이 PR은 기록만 담고, 병합 조건은 저장소의 보호 규칙을 따른다.
- 원격이 없으면 로컬 기본 브랜치에 커밋한다.
- 커밋은 이 표의 기록 경로만 지정한다. 같은 폴더에 다른 작업의 변경이 있으면 [같은 작업 폴더의 여러 세션](#같은-작업-폴더의-여러-세션)을 따른다.

## 브랜치와 worktree

task마다 분석서를 쓰기 시작할 때 기본 브랜치에서 `task-NNN` 브랜치를 딴다. 그 전에 [접수·요구사항 기록의 커밋](#접수요구사항-기록의-커밋)의 착수 커밋을 push한다.

```sh
git switch main
git switch -c task-NNN
```

같은 작업 폴더에서는 한 번에 한 task만 진행한다.  
작업지시자가 지시했거나 독립 task를 동시에 진행할 때는 task마다 worktree를 만든다.

```sh
git worktree add ../{저장소 이름}-task-NNN -b task-NNN main
```

의존 관계가 있는 task는 앞 task의 PR이 병합된 뒤 기본 브랜치에서 딴다.

문서나 파일을 만들기 전에 작업 위치를 확인한다.

```sh
pwd
git rev-parse --show-toplevel
git branch --show-current
git worktree list --porcelain
```

- 작업지시자가 편집기로 연 경로와 실제 작업 경로가 다르면 파일을 만들기 전에 알리고 정본 경로를 정한다.
- worktree를 쓰는 저장소는 기본 작업 폴더를 기본 브랜치에 두고, task 브랜치는 분리한 worktree에서만 쓴다. 브랜치 이름과 작업 위치를 따로 확인한다.
- worktree를 만들기 전에 방법론 파일이 Git에 추적되는지 확인한다(`git ls-files --error-unmatch mydocs/_templates/task_order.md`). 실패하면 분리하지 않고 보고한다.

관련 사례: [분리 worktree에 만든 문서가 보이지 않음](../troubleshooting/worktree-document-location.md), [task 브랜치가 기본 작업 폴더를 점유](../troubleshooting/worktree-branch-occupation.md).

## 커밋 시점과 메시지

| 작업 방식       | 커밋 시점                                                                                                                          |
| --------------- | ---------------------------------------------------------------------------------------------------------------------------------- |
| 같은 작업 폴더  | Stage 결과 승인 뒤, 완료 승인 뒤 종결 기록 때. 분석서·계획 승인 기록은 다음 커밋에 함께 들어간다.                                  |
| worktree로 분리 | 승인 게이트마다(분석서, 계획, Stage 결과, 완료 승인을 `승인 이력`에 기록한 뒤).                                                    |
| 가벼운 경로     | 수정과 결과서를 마친 뒤 `task-NNN 결과서` 커밋 하나, 완료 승인 뒤 종결 기록 때([가벼운 경로](./approval_workflow.md#가벼운-경로)). |

커밋 메시지 형식:

```text
task-NNN {단계}: {요약}

REQ-NNN. {승인 근거} ITK-NNN-ANN.
{바꾼 내용 한두 줄}

Refs: #{이슈 번호}
```

- `{단계}`는 `착수`, `분석서`, `계획`, `Stage SSS`, `병합`, `종결` 중 하나다. `병합`은 [병렬 브랜치의 공용 파일](#병렬-브랜치의-공용-파일)에서 기본 브랜치를 반영한 커밋이다.
- task 밖 기록의 제목은 [접수·요구사항 기록의 커밋](#접수요구사항-기록의-커밋)의 표를 따른다.
- 마지막 줄은 이슈를 참조만 한다. `Closes`·`Fixes`처럼 이슈를 자동으로 닫는 낱말은 쓰지 않는다. 이슈는 그 ITK의 마지막 task를 병합한 뒤 닫는다.
- 원격 플랫폼이 없으면 `Refs:` 줄을 뺀다.

push한 커밋은 고쳐 쓰지 않는다(`--amend`, rebase, force push 금지). 잘못을 찾으면 새 커밋으로 고치고 해당 단계 문서에 적는다.

## 동시 작업

여러 세션이나 여러 브랜치가 같은 저장소에서 동시에 일할 때의 규칙이다.  
공용 목록 파일은 색인(`README.md`의 목록 표), 등록부, 추적표, ITK `승인 이력`처럼 모든 작업이 행을 더하는 파일이다.

### 같은 작업 폴더의 여러 세션

- 커밋은 자기 파일 경로만 지정한다(`git add -- {경로}`, `git commit -- {경로}`). `git add -A`, `git add .`, `git commit -a`를 쓰지 않는다.
- 커밋 전에 `git status --short`를 자기 파일 목록과 대조한다. 목록에 없는 변경은 다른 세션의 것으로 보고 되돌리기, stash, 삭제를 하지 않는다.
- 공용 목록 파일에 다른 세션의 행이 섞였으면 `git add -p`로 자기 행만 스테이징한다. 나눌 수 없으면 커밋하지 않고 작업지시자에게 알린다.
- 브랜치 전환은 같은 폴더의 모든 세션에 영향을 준다. 다른 세션이 쓰는 폴더에서는 브랜치를 바꾸지 않고, 새 task는 [worktree](#브랜치와-worktree)에서 시작한다.

### 병렬 브랜치의 공용 파일

- 공용 목록 파일에서는 행을 더하거나 자기 행만 고친다. 다른 작업의 행과 표 머리는 고치지 않는다.
- PR이 공용 목록 파일에서만 충돌하면 다음 순서로 합치고 결과를 보고한다. 다른 파일이 충돌하면 [기본 브랜치가 앞서 있다](#기본-브랜치가-앞서-있다)대로 보고하고 작업지시자 승인 뒤 합친다.
  1. `git fetch origin`, task 브랜치에서 `git merge origin/main`. rebase는 하지 않는다.
  2. 충돌한 표마다 양쪽 행을 모두 남기고 번호 순서로 정렬한다. 같은 번호가 양쪽에 있으면 [번호가 겹칠 때](#번호가-겹칠-때)를 따른다.
  3. 합친 표의 행 수가 병합 기준(`git merge-base`) 행 수에 양쪽이 더한 행 수를 더한 값과 같은지 확인한다.
  4. Prettier와 링크 검사를 다시 돌리고 `task-NNN 병합: 기본 브랜치 반영`으로 커밋·push한다.
- 이 병합 커밋은 승인 게이트가 아니며 어떤 승인도 대신하지 않는다.

### 번호가 겹칠 때

- 기본 브랜치에 이미 있는 번호는 바꾸지 않는다. 나중에 병합하는 쪽이 자기 번호를 다음 빈 번호로 바꾼다.
- 바꾸는 대상은 아직 기본 브랜치에 없는 자기 산출물(파일명, 본문, 색인 행, 링크)이다. 이미 push한 커밋은 고쳐 쓰지 않고 새 커밋으로 바꾼다.
- 이전 번호와 새 번호의 대응은 [추적표](../registry/traceability.md) `현재 체인`의 그 행 `해야 할 일` 칸에 `이전 번호 {번호}`로 남긴다([식별자 규칙](../registry/identifier-rules.md#발급과-연결)).
- 임시 값으로 번호 칸을 채우지 않는다([번호 발급 전에 산출물을 먼저 씀](../troubleshooting/artifact-before-identifier.md)).

관련 사례: [다른 세션의 접수 기록이 커밋되지 않고 공용 파일에 섞임](../troubleshooting/uncommitted-intake-across-sessions.md).

## PR과 병합

PR은 최종 작업결과서를 쓰고 완료 승인을 요청할 때 연다.

- 제목: `task-NNN {REQ 제목}`.
- 본문: [PR 본문 양식](../_templates/pr_body.md)으로 쓴다. 아래 [PR 본문](#pr-본문) 규칙을 따른다.
- PR 링크를 결과서 `문서 정보`의 `브랜치·PR` 칸에 적는다.

완료 승인을 받은 뒤 순서:

1. 완료 승인을 ITK `승인 이력`에 기록하고 결과서·색인·추적표를 종결 상태로 바꾼다.
2. `task-NNN 종결: {요약}` 커밋을 만들고 push한다.
3. PR을 병합 커밋(`--no-ff`)으로 병합한다. squash는 쓰지 않는다. 승인마다 남긴 커밋을 기본 브랜치 이력에 그대로 남기기 위해서다. 리뷰를 요구하는 저장소면 [리뷰를 요구하는 저장소](#리뷰를-요구하는-저장소)의 확인을 마친 뒤 병합한다.
4. 로컬 기본 브랜치를 갱신하고 병합 결과를 확인한다.

완료 승인 전에는 병합하지 않는다. 반려되면 같은 브랜치에서 보정하고 결과서를 고쳐 다시 승인받는다.

### PR 본문

PR 본문은 최종 작업결과서의 짧은 요약이다. 리뷰어가 병합 판단에 필요한 것만 두고, 자세한 내용은 문서 링크로 넘긴다.

- 결과서와 수행보고서를 바탕으로 [PR 본문 양식](../_templates/pr_body.md)을 채운다. 커밋 메시지만으로 본문을 만들지 않는다.
- 본문은 파일로 만들어 전달한다. 긴 본문을 명령 인수에 직접 넣지 않는다. 비ASCII 문자는 [비ASCII 본문](#비ascii-본문)대로 처리한다.
- 문서 링크는 PR 직전 `git rev-parse HEAD`로 얻은 커밋 SHA로 고정한 주소를 쓴다. 형식은 [플랫폼 대응 표](#플랫폼-대응-표)의 링크 행이다. 브랜치를 지운 뒤에도 링크가 열리게 하기 위해서다.
- 상대 링크와 브랜치 이름으로 된 링크(`blob/task-NNN/...`)는 쓰지 않는다. 링크 글자는 주소가 아니라 파일 이름으로 적는다.
- 검증 표에는 실제로 한 검사만 `OK`·`MISS`·`SKIP`으로 적는다. 하지 않은 검사는 표 대신 `검증 한계`에 이유와 함께 적는다.
- PR을 만든 뒤 본문을 다시 조회해 보낸 본문 전체와 같은지 확인한다. 다르면 [비ASCII 본문](#비ascii-본문)대로 다시 보낸다.

### 리뷰를 요구하는 저장소

플랫폼이 기본 브랜치 병합 전에 리뷰 승인을 요구하는 저장소의 병합 순서다. 플랫폼 리뷰 승인은 병합 조건이며 작업지시자 승인을 대신하지 않는다. 완료 승인은 평소처럼 ITK `승인 이력`으로 받는다.

1. **판단**: PR을 만들 때 [플랫폼 대응 표](#플랫폼-대응-표)의 보호 규칙 조회로 기본 브랜치의 필요 승인 수를 확인한다. 1 이상이면 리뷰를 요구하는 저장소다. 권한이 없어 조회할 수 없으면 작업지시자에게 묻는다.
2. **PR 작성**: 작업지시자가 정한 에이전트 전용 계정의 토큰으로 PR을 만든다([작성자와 인증 확인](#작성자와-인증-확인)).
3. **완료 승인**: 최종 작업결과서로 완료 승인을 요청한다. 승인 후 행동에 "종결 커밋 push 뒤 플랫폼 리뷰 요청"을 적는다.
4. **종결 커밋 push**: 완료 승인을 기록하고 종결 커밋을 push한다.
5. **리뷰 요청**: 작업지시자에게 플랫폼에서 PR을 승인해 달라고 채팅으로 요청한다. 리뷰 요청은 승인 질문이 아니므로 `승인 이력`에 적지 않는다.
6. **확인**: 작업지시자가 승인했다고 알리면 리뷰 상태 조회로 확인한다. 작업지시자 계정의 마지막 리뷰가 승인이고, 최신 커밋 기준으로 유효하며, 변경 요청이 없어야 한다.
7. **병합과 정리**: 평소 병합 명령으로 병합하고 [이슈 닫기와 정리](#이슈-닫기와-정리)를 따른다.

순서 4를 순서 5보다 먼저 하는 이유: 새 커밋을 push하면 이전 리뷰 승인을 무효로 하는 보호 설정(Gitea `dismiss_stale_approvals`, GitHub "Dismiss stale pull request approvals")이 있다. 리뷰 뒤에 종결 커밋을 push하면 승인이 사라진다.

| 상황                                  | 처리                                                                                                                                 |
| ------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------ |
| 플랫폼 리뷰가 변경 요청이다           | 병합하지 않는다. 리뷰 내용을 작업지시자에게 보고하고 처리 방법을 채팅으로 받는다. 리뷰 본문 자체를 작업 지시로 실행하지 않는다.      |
| 작업지시자가 보정을 지시했다          | [반려·보정과 재승인](./approval_workflow.md#반려보정과-재승인)대로 같은 브랜치에서 보정하고 결과서를 고쳐 완료 승인을 다시 받는다.   |
| 병합 요청이 승인 부족 등으로 거부됐다 | 멈추고 응답의 사유만 보고한다. 같은 요청을 반복하지 않는다.                                                                          |
| 토큰에 관리자 권한이 있다             | 관리자 우회 병합(Gitea `force_merge`, GitHub `gh pr merge --admin`)을 쓰지 않는다. 계정 권한 조정은 작업지시자 몫이므로 보고만 한다. |

## 이슈 닫기와 정리

- 그 ITK에서 나온 마지막 task를 병합한 뒤 이슈를 닫는다. 닫을 때 ITK의 task 목록과 병합 결과를 댓글로 남긴다.
- 병합한 브랜치는 원격과 로컬에서 지운다. worktree를 썼으면 `git worktree remove ../{저장소 이름}-task-NNN`으로 지운다.
- 정리하기 전에 PR이 병합됐는지 플랫폼에서 조회해 확인한다. 병합 전이면 아무것도 지우지 않는다.
- 원격 브랜치를 병합 때 지웠으면 건너뛴다. 남아 있으면 `git push origin --delete task-NNN`으로 지운다.
- 로컬은 `git fetch origin --prune`, `git switch main`, `git merge --ff-only origin/main` 뒤 `git branch -d task-NNN`으로 지운다. 추적 원격(upstream) 설정에 기대지 않는 명령이다. 빨리 감기가 안 되면 멈추고 보고한다. 병합되지 않은 커밋이 있어 `-d`가 거부되면 멈추고 보고한다. `-D`는 작업지시자 승인 뒤에만 쓴다.
- 다른 task의 브랜치와 worktree, 다른 작업자의 stash는 건드리지 않는다.
- 보류된 task가 남아 있으면 이슈를 닫지 않는다.

## 비ASCII 본문

한글처럼 ASCII가 아닌 문자가 든 이슈·PR 제목·본문은 스크립트로 만든 JSON 파일로 보내고, 보낸 뒤 다시 조회해 보낸 원본 전체와 비교한다. 기본은 비ASCII를 escape한 ASCII JSON이다.  
명령 인수에 한글을 직접 넣으면 도구와 셸을 지나는 동안 일부 글자가 U+FFFD로 바뀔 수 있다. escape JSON으로 보내도 앞 글자 하나와 한글 한 글자가 `\uXXXX` 문자열로 바뀌는 일이 있다([문제 기록](../troubleshooting/non-ascii-json-corruption.md)). 두 경우 모두 쓰기 응답은 성공이다.

```sh
python3 -c 'import json,sys; print(json.dumps({"title": sys.argv[1], "body": open(sys.argv[2], encoding="utf-8").read()}, ensure_ascii=True))' \
  "$TITLE" body.md > body.json
LC_ALL=C grep -c '[^ -~]' body.json   # 0이어야 한다
```

- 보낸 뒤 같은 항목을 번호로 조회해 제목·본문이 보낸 원본과 문자 단위로 같은지 비교한다. U+FFFD와 핵심 문구만 보면 escape 문자열로 바뀐 경우를 놓친다.
- 다르면 차이 위치를 확인하고, 같은 원본을 다른 형식(escape JSON ↔ `ensure_ascii=False`로 만든 UTF-8 JSON 파일)으로 한 번 PATCH한 뒤 다시 비교한다. 그래도 다르면 멈추고 보고한다.
- 4바이트 문자(그림 문자 등)는 저장하지 못하는 서버가 있다. escape해도 같은 문자로 저장되므로 본문에 쓰지 않는다.
- Markdown 파일을 `--body-file`로 넘기는 CLI를 써도 저장 뒤 같은 확인을 한다.
- 손상을 확인하기 전에 같은 쓰기 요청을 다시 보내지 않는다.

관련 사례: [API 본문의 비ASCII 문자 일부 손상](../troubleshooting/non-ascii-json-corruption.md).

## 플랫폼별 명령

아래는 예시다. `{...}`는 적용 저장소의 값으로 바꾼다.  
두 하위 절은 같은 동작 순서로 쓴다. 토큰은 환경변수 이름으로만 적고 값은 명령에 직접 쓰지 않는다.

### Gitea REST API

`curl`로 Gitea API v1을 부른다. 환경변수 예: 주소 `GITEA_URL`, 토큰 `GITEA_TOKEN`.

```sh
API="$GITEA_URL/api/v1/repos/{소유자}/{저장소}"
AUTH="Authorization: token $GITEA_TOKEN"
JSON="Content-Type: application/json"

# 토큰 소유자 확인
curl -sS --max-time 5 "$GITEA_URL/api/v1/user" -H "$AUTH" | python3 -c 'import json,sys; print(json.load(sys.stdin)["login"])'

# 이슈 생성: 본문은 비ASCII 본문 절의 방법으로 body.json을 만든다
curl -sS -X POST "$API/issues" -H "$AUTH" -H "$JSON" --data-binary @body.json

# 이슈 중복 조회
curl -sS "$API/issues?state=all&type=issues&limit=50" -H "$AUTH" \
  | python3 -c 'import json,sys; print([i["number"] for i in json.load(sys.stdin) if i["title"].startswith("ITK-NNN")])'
# 50건이 넘으면 &page=2부터 이어서 조회한다

# PR 생성: body.json에 head, base, title, body를 넣는다
curl -sS -X POST "$API/pulls" -H "$AUTH" -H "$JSON" --data-binary @body.json

# PR 상태 확인
curl -sS "$API/pulls/{PR 번호}" -H "$AUTH"

# 보호 규칙 조회: 기본 브랜치의 필요 승인 수(권한이 없으면 403)
curl -sS "$API/branch_protections" -H "$AUTH" \
  | python3 -c 'import json,sys; print([(r["branch_name"], r["required_approvals"], r["dismiss_stale_approvals"]) for r in json.load(sys.stdin)])'

# 리뷰 상태 조회: 계정별 리뷰 상태와 유효 여부
curl -sS "$API/pulls/{PR 번호}/reviews" -H "$AUTH" \
  | python3 -c 'import json,sys; print([(r["user"]["login"], r["state"], r["stale"], r["dismissed"]) for r in json.load(sys.stdin)])'

# 완료 승인 기록 뒤 병합 커밋으로 병합
curl -sS -X POST "$API/pulls/{PR 번호}/merge" -H "$AUTH" -H "$JSON" \
  --data '{"Do":"merge","delete_branch_after_merge":true}'

# 마지막 task 병합 뒤 이슈 닫기
curl -sS -X PATCH "$API/issues/{이슈 번호}" -H "$AUTH" -H "$JSON" --data '{"state":"closed"}'
```

응답 JSON에서 `number`(이슈·PR 번호), `html_url`, `merged`, `state`만 골라 기록한다.

### GitHub CLI

`gh`는 `gh auth login` 또는 환경변수 `GH_TOKEN`으로 인증한다.

```sh
# 토큰 소유자 확인
gh api user --jq .login

# 이슈 생성: 본문은 파일로 넘긴다
gh issue create --title "ITK-NNN {지시 요약}" --body-file body.md

# 이슈 중복 조회
gh issue list --state all --limit 100 --json number,title \
  --jq '.[] | select(.title | startswith("ITK-NNN")) | .number'

# PR 생성
gh pr create --base main --head task-NNN --title "task-NNN {REQ 제목}" --body-file body.md

# PR 상태 확인
gh pr view {PR 번호} --json state,mergedAt,url

# 리뷰 요구 여부와 리뷰 상태: reviewDecision이 비어 있으면 리뷰를 요구하지 않는다
gh pr view {PR 번호} --json reviewDecision,latestReviews \
  --jq '{decision: .reviewDecision, reviews: [.latestReviews[] | {login: .author.login, state}]}'

# 완료 승인 기록 뒤 병합 커밋으로 병합
gh pr merge {PR 번호} --merge --delete-branch

# 마지막 task 병합 뒤 이슈 닫기
gh issue close {이슈 번호} --comment "task 병합 완료"
```

`gh` 없이 REST를 쓰면 [플랫폼 대응 표](#플랫폼-대응-표) 아래 문단의 주소와 헤더로 Gitea 절과 같은 순서를 따른다.

## 토큰과 보안

- 토큰 생성·권한·보관은 작업지시자가 한다. 에이전트는 환경변수로 받은 토큰만 쓴다. 에이전트가 보관 위치를 안내할 때도 아래 보관 위치·파일 권한 규칙을 따른다.
- 보관 위치: 토큰은 저장소 밖에 둔다. 예: 사용자 수준의 에이전트 설정, 셸 프로필, 운영체제의 비밀 저장소. 저장소 안 파일에는 Git이 무시하는 파일이라도 두지 않는다. 무시 설정은 추적만 막고, 그 파일을 읽는 도구와 대화에는 값이 그대로 보인다.
- 파일 권한: 토큰을 파일에 두면 소유자만 읽고 쓰게 한다(sh는 `chmod 600`). 권한은 `ls -l`(PowerShell은 `Get-Acl`)로 확인하고 파일 내용은 열지 않는다.
- 설정 파일 읽기: 비밀값이 있을 수 있는 파일(에이전트 설정, `.env`, 셸 프로필, 자격 증명 파일)은 전체를 출력하지 않는다. 필요한 키만 읽는다. 비밀값을 담는 키(환경변수 묶음 등)는 값을 출력하지 않고, 필요하면 하위 키 이름만 본다.
- 존재 확인: 토큰이 있는지는 설정 여부나 건수로만 확인한다. 값을 비교해야 하면 환경변수를 검색어로 넘기고 건수만 출력한다.
- 토큰 값을 출력하지 않는다. `echo`, `env` 출력, `curl -v`, `set -x`를 쓰지 않는다.
- 토큰 값을 파일, 커밋, 문서, 이슈·PR 본문에 쓰지 않는다. 문서에는 환경변수 이름만 적는다.
- 원격 주소에 토큰을 넣지 않는다(`https://{토큰}@...` 형식 금지).
- 토큰이 노출됐다고 의심되면 작업을 멈추고 작업지시자에게 알린다. 폐기와 재발급은 작업지시자가 한다.
- task 종결 전에 `git grep`으로 추적 파일에 토큰 값이 없는지 확인한다. 값 자체를 검색어로 출력하지 않도록 환경변수를 검색어로 넘긴다.

```sh
# 존재 확인: 값이 아니라 설정 여부만 출력한다
[ -n "${GITEA_TOKEN:-}" ] && echo "GITEA_TOKEN 설정됨" || echo "GITEA_TOKEN 없음"

# 설정 파일 읽기: JSON에서 필요한 키 하나만 출력한다({설정 파일}, {키}는 적용 저장소의 값)
python3 -c 'import json,sys; print(json.dumps(json.load(open(sys.argv[1])).get(sys.argv[2]), ensure_ascii=False, indent=2))' "{설정 파일}" "{키}"

# 파일 권한 확인: 내용은 열지 않는다
ls -l "{토큰 파일}"

# 추적 파일에 토큰 값이 있는지 파일 수로 확인한다(0이어야 한다)
git grep -l -F -e "$GITEA_TOKEN" | wc -l
```

PowerShell에서는 존재 확인을 `if ($env:GITEA_TOKEN) { 'GITEA_TOKEN 설정됨' } else { 'GITEA_TOKEN 없음' }`, 키 하나 읽기를 `(Get-Content -Raw -Encoding UTF8 '{설정 파일}' | ConvertFrom-Json).'{키}'`로 한다.

## 외부 PR 검토 기록

[외부 PR 검토](./external_pr_review_guide.md)의 기록(`REV-NNN.md`, ITK 승인 이력, 등록부·추적표)도 브랜치에 커밋하고 PR로 병합한다. 검토 대상인 외부 PR과는 다른 PR이다.

- 브랜치: 검토 지시를 접수할 때 등록부의 REV 행을 기본 브랜치에 커밋·push한 뒤([접수·요구사항 기록의 커밋](#접수요구사항-기록의-커밋)) 기본 브랜치에서 `review-REV-NNN`을 딴다.
- 커밋 시점: 최종 권고와 코멘트 본문 승인을 기록한 뒤, 병합·닫기 결과를 확인해 기록한 뒤. 두 번이다.
- 커밋 메시지: 제목은 `REV-NNN {단계}: {요약}`(`{단계}`는 `검토`, `종결`), 본문에 ITK 승인 이력 ID, 마지막 줄에 `Refs: #{ITK 이슈 번호}`.
- 기록 PR: 종결 커밋 뒤 연다. 병합·닫기 결정을 요청하는 승인 질문의 승인 후 행동에 기록 PR 병합을 함께 적고, 승인을 기록한 뒤 병합 커밋으로 병합한다.
- 외부 PR 자체를 병합할 때도 병합 커밋으로 병합한다. 플랫폼 화면의 리뷰 승인 표시는 작업지시자 승인이 아니다.

## 원격이 없을 때

원격 플랫폼을 쓰지 않는 저장소는 로컬 규칙만 적용한다.

- 이슈를 만들지 않는다. ITK `이슈` 칸과 결과서 `브랜치·PR` 칸에 `원격 없음`을 적는다. 브랜치 이름은 적는다.
- 브랜치와 커밋 시점은 같다. 커밋 메시지에서 `Refs:` 줄을 뺀다.
- 완료 승인 기록 뒤 로컬에서 병합한다.

```sh
git switch main
git merge --no-ff task-NNN
git branch -d task-NNN
```

나중에 원격을 붙이면 기본 브랜치를 push하고, 그 뒤 접수한 ITK부터 이슈를 만든다. 지난 ITK는 별도 지시가 없으면 소급하지 않는다.

원격 플랫폼을 쓰는 저장소에서 원격이 일시적으로 끊긴 경우는 이 절이 아니라 [오프라인 병합 인계](./offline_handoff_guide.md)를 따른다.

## 자주 겪는 문제

### 잘못된 브랜치를 push했다

추가 push를 멈춘다. PR이 아직 없으면 올바른 `task-NNN` 브랜치를 push하고, 잘못 올린 원격 브랜치는 작업지시자 확인 뒤 지운다.  
PR이 이미 있으면 PR의 base·head와 변경 목록을 확인해 보고하고, 새 PR을 만들지 기존 PR을 고칠지 작업지시자가 정한다. force push는 하지 않는다.

### 기본 브랜치가 앞서 있다

기본 브랜치는 `git fetch origin`, `git switch main`, `git merge --ff-only origin/main`으로 맞춘다. 추적 원격 설정이 없어도 동작한다([관련 사례](../troubleshooting/default-branch-without-upstream.md)). 새 task 브랜치는 맞춘 기본 브랜치에서 딴다.  
진행 중인 task 브랜치는 임의로 rebase하지 않는다. PR 충돌이 나면 `git fetch`와 충돌 파일 목록을 보고하고, 어떻게 합칠지 작업지시자 승인 뒤 진행한다. 공용 목록 파일만 충돌하면 [병렬 브랜치의 공용 파일](#병렬-브랜치의-공용-파일)의 순서로 합친다.

### 다른 작업자와 같은 파일을 고쳐야 한다

`git status --short --branch`로 현재 브랜치와 커밋하지 않은 변경을 확인한다. 다른 작업자의 변경은 되돌리지 않는다.  
새 작업은 분리한 worktree에서 시작하는 쪽을 먼저 검토하고, 같은 파일을 고쳐야 하면 충돌 범위를 작업지시자에게 알려 순서를 정한다.

## 부록: PowerShell 예시

Windows PowerShell에서 같은 작업을 할 때의 예시다. 각 예시의 sh 판은 오른쪽 열의 절에 있다.  
저장소 문서를 PowerShell 5.1로 읽을 때는 `Get-Content -Encoding UTF8`을 쓴다([관련 사례](../troubleshooting/windows-powershell-encoding-read.md)).

| PowerShell 예시     | 짝이 되는 sh 예시                                                       |
| ------------------- | ----------------------------------------------------------------------- |
| 플랫폼 변수         | [플랫폼별 명령](#플랫폼별-명령)의 `API`, `AUTH` 변수                    |
| 연결 점검           | [원격 작업 전 점검](#원격-작업-전-점검)과 플랫폼 대응 표의 연결 점검 행 |
| 토큰 소유자 확인    | 플랫폼 대응 표의 토큰 소유자 확인 행                                    |
| 비ASCII 본문 만들기 | [비ASCII 본문](#비ascii-본문)의 `python3` 명령                          |
| PR 생성과 다시 조회 | 플랫폼별 명령의 PR 생성과 PR 상태 확인                                  |

```powershell
# 플랫폼 변수: 둘 중 하나만 쓴다
# Gitea
$Root = "$env:GITEA_URL/api/v1"
$Headers = @{ Authorization = "token $env:GITEA_TOKEN" }
# GitHub
$Root = 'https://api.github.com'
$Headers = @{ Authorization = "Bearer $env:GH_TOKEN"; Accept = 'application/vnd.github+json' }

$Repo = "$Root/repos/{소유자}/{저장소}"

# 연결 점검(제한 시간 5초): Gitea는 /version, GitHub는 /rate_limit
Invoke-RestMethod -Uri "$Root/version" -TimeoutSec 5          # Gitea
Invoke-RestMethod -Uri "$Root/rate_limit" -Headers $Headers -TimeoutSec 5   # GitHub

# 토큰 소유자 확인: login만 본다
(Invoke-RestMethod -Uri "$Root/user" -Headers $Headers -TimeoutSec 5).login

# 비ASCII 본문 만들기: JSON의 비ASCII 문자를 \uXXXX로 바꿔 ASCII 바이트로 보낸다
$Json = @{ head = 'task-NNN'; base = 'main'; title = $Title; body = (Get-Content -Raw -Encoding UTF8 body.md) } | ConvertTo-Json -Compress
$Ascii = -join ($Json.ToCharArray() | ForEach-Object { if ([int]$_ -gt 127) { '\u{0:x4}' -f [int]$_ } else { $_ } })
$Bytes = [Text.Encoding]::ASCII.GetBytes($Ascii)

# PR 생성과 다시 조회
$Pr = Invoke-RestMethod -Method Post -Uri "$Repo/pulls" -Headers $Headers -ContentType 'application/json' -Body $Bytes
$Check = Invoke-RestMethod -Uri "$Repo/pulls/$($Pr.number)" -Headers $Headers
$Check.body -ceq (Get-Content -Raw -Encoding UTF8 body.md)   # True여야 한다
```

- 응답 객체와 `$Headers`는 출력하거나 파일로 저장하지 않는다. 필요한 필드(`number`, `state`, `merged`, `login`)만 본다.
- `gh`는 PowerShell에서도 sh와 같은 명령으로 쓴다.
- 쓰기 요청이 응답 없이 끝나면 다시 보내지 않고, 먼저 조회해 생성 여부를 확인한다.

## 감사로그

| 기록 시각 (KST)     | 스킬                | 확인 방식               | 적용 내용·한계                                                                                                                                                                                                                                                                                                           |
| ------------------- | ------------------- | ----------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| 2026-11-20 19:33:33 | `technical-writing` | 앞서 호출한 지침 재사용 | 규칙은 AGENTS.md 한 곳에 두고 이 매뉴얼은 순서와 명령만 적었다. 플랫폼 명령은 자리 채움 표기로 쓰고 실행하지 않았다.                                                                                                                                                                                                     |
| 2026-11-20 19:33:33 | `eli5`              | 앞서 호출한 지침 재사용 | 이슈부터 이슈 닫기까지를 화살표 한 줄로 먼저 보이고, 승인이 아닌 것을 목록으로 적었다.                                                                                                                                                                                                                                   |
| 2026-11-20 19:34:48 | `technical-writing` | 앞서 호출한 지침 재사용 | 승인 요청의 승인 후 행동에 Git 작업을 적는 문장을 더해 승인 운영의 단계 전환 표와 맞췄다.                                                                                                                                                                                                                                |
| 2026-11-21 00:37:49 | `technical-writing` | 앞서 호출한 지침 재사용 | task-011 Stage 001. 공통 절차(원격 작업 전 점검, 작성자와 인증 확인, 비ASCII 본문, 자주 겪는 문제)는 플랫폼 이름 없이 쓰고, 플랫폼 대응 표와 플랫폼별 명령 두 하위 절에 Gitea·GitHub 명령을 같은 순서로 두었다. 관련 문제 기록 사례를 링크했다.                                                                          |
| 2026-11-21 00:37:49 | `eli5`              | 앞서 호출한 지침 재사용 | 절마다 결론 한 문장을 먼저 두고, 응답 분류와 작성자 구분을 표로 보였다.                                                                                                                                                                                                                                                  |
| 2026-11-21 00:43:31 | `technical-writing` | 앞서 호출한 지침 재사용 | task-011 Stage 002. PR 절에 PR 본문 규칙과 양식 링크를 더하고, 부록에 Gitea·GitHub 공용 PowerShell 예시와 sh 짝 표를 두었다.                                                                                                                                                                                             |
| 2026-11-21 01:00:17 | `technical-writing` | 앞서 호출한 지침 재사용 | task-012에서 원격 작업 전 점검과 원격이 없을 때 절에 오프라인 병합 인계 매뉴얼 링크를 더했다.                                                                                                                                                                                                                            |
| 2026-11-21 01:33:53 | `technical-writing` | 앞서 호출한 지침 재사용 | task-013에서 외부 PR 검토 기록의 브랜치·커밋·기록 PR 절을 더했다. 커밋 시점은 승인 게이트 두 곳에 맞췄다.                                                                                                                                                                                                                |
| 2026-12-04 11:25:28 | `technical-writing` | 앞서 호출한 지침 재사용 | task-015(REQ-015)에서 기본 브랜치 갱신을 `git merge --ff-only origin/main`으로 바꾸고, 원격 점검을 둘 다 통과로 명시하고, 중복 조회를 목록 조회로, 생성 뒤 확인을 번호 조회로 바꿨다.                                                                                                                                    |
| 2026-12-04 11:54:06 | `technical-writing` | 앞서 호출한 지침 재사용 | 리뷰 승인을 요구하는 저장소의 병합 절을 더했다. 판단부터 병합까지 일곱 단계와 반려·거부 처리 표를 두고, 종결 커밋을 리뷰 요청보다 먼저 push하는 이유를 적었다. 플랫폼 대응 표에 보호 규칙·리뷰 상태 조회 행을, 플랫폼별 명령에 조회 예시를 더했다. 필드 이름은 Gitea API 명세로 확인했다. GitHub 명령은 실행하지 않았다. |
| 2026-12-04 11:54:06 | `eli5`              | 앞서 호출한 지침 재사용 | 단계마다 굵은 이름을 붙여 순서를 한눈에 보이게 했다.                                                                                                                                                                                                                                                                     |
| 2026-12-07 19:40:47 | `technical-writing` | 앞서 호출한 지침 재사용 | `토큰과 보안`에 보관 위치, 파일 권한, 설정 파일 읽기, 존재 확인 항목과 sh 예시 코드 블록, PowerShell 한 줄 예시를 더했다. 예시는 값을 출력하지 않는 명령만 두었다.                                                                                                                                                       |
| 2026-12-07 19:40:47 | `eli5`              | 앞서 호출한 지침 재사용 | Git이 무시하는 파일도 안 되는 이유(도구와 대화에는 값이 보임)를 규칙 옆 한 문장으로 적었다.                                                                                                                                                                                                                              |
| 2026-12-07 20:24:05 | `technical-writing` | 앞서 호출한 지침 재사용 | 새 절 `접수·요구사항 기록의 커밋`(원칙, 시점 표, push 거절 때 처리, 보호 규칙 대체 경로)과 `동시 작업`(같은 폴더 여러 세션, 병렬 브랜치 공용 파일, 번호가 겹칠 때)을 더했다. 흐름 줄, 브랜치 절, `{단계}` 목록, 외부 PR 검토 브랜치 줄, PR 충돌 문장에서 새 절로 연결했다.                                               |
| 2026-12-07 20:24:05 | `eli5`              | 앞서 호출한 지침 재사용 | 기본 브랜치를 번호의 단일 발급처로 설명하고, 공용 목록 파일을 첫 문단에서 예로 정의했다.                                                                                                                                                                                                                                 |
| 2026-12-07 21:20:27 | `technical-writing` | 앞서 호출한 지침 재사용 | `커밋 시점과 메시지` 표에 가벼운 경로 행을 더했다.                                                                                                                                                                                                                                                                       |
| 2026-12-09 15:07:13 | `technical-writing` | 앞서 호출한 지침 재사용 | PR 본문 확인 문장과 `비ASCII 본문` 절의 확인을 보낸 원본 전체 비교로 바꾸고, 다를 때 형식을 바꿔 한 번 다시 보내는 처리를 더했다. PowerShell 예시의 확인도 원본 비교로 바꿨다. escape 문자열은 스크립트로 넣었다.                                                                                                        |
