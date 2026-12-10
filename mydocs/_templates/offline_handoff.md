# task-NNN 오프라인 병합 인계서

받는 사람이 이 문서 순서대로 검증하고 병합한다. 에이전트 없이 Git 명령만으로 할 수 있게 쓴다.  
각 단계의 기대 결과와 다를 때는 멈추고 작업지시자에게 알린다.

저장 위치: 묶음 폴더의 `HANDOFF.md`. 저장소에 커밋하지 않는다.  
묶음 폴더는 저장소 밖에 둔다. 아래 `{묶음 폴더}`는 그 경로다. 파일을 저장소 안에 복사하면 작업 트리 확인이 실패한다.  
절차의 근거는 [오프라인 병합 인계 매뉴얼](../manual/offline_handoff_guide.md)이다.

## 승인과 범위

- 환경 판정: `NETWORK={true|false}`, `PLATFORM={true|false|보지 않음}`, `AGENT={true|false|보지 않음}`
- task: `task-NNN` {REQ 제목}
- 인계 승인: {ITK-NNN-ANN, 승인 기록 시각}
- 인계 사유: {원격 작업 전 점검의 실패 결과}
- source: `task-NNN` / `{head SHA}`
- target: `{기본 브랜치}` / `{base SHA}`
- 허용: 검토, 재검증, `--no-ff` 병합, 원격에 닿으면 정상 push
- 금지: force push, 이력 재작성, 충돌 자동 해결, 승인 범위 밖 파일 포함

## 전달 파일

| 파일              | SHA-256    | 용도             |
| ----------------- | ---------- | ---------------- |
| `task-NNN.bundle` | `{sha256}` | 커밋 이력 전달   |
| `task-NNN.patch`  | `{sha256}` | 사람이 변경 검토 |
| `SHA256SUMS`      | 없음       | 위 두 값의 목록  |

## 적용 전 확인

```sh
(cd {묶음 폴더} && shasum -a 256 -c SHA256SUMS)   # Linux는 sha256sum -c, 두 파일 모두 OK여야 한다
git status --porcelain                             # 저장소에서 실행, 0행이어야 한다
git rev-parse {기본 브랜치}                        # {base SHA}와 같아야 한다
git bundle verify {묶음 폴더}/task-NNN.bundle      # 종료 코드 0이어야 한다. 필요한 참조로 나오는 SHA가 {base SHA}와 같아야 한다
```

```powershell
Get-FileHash {묶음 폴더}\task-NNN.bundle, {묶음 폴더}\task-NNN.patch -Algorithm SHA256   # 위 표의 값과 같아야 한다
git status --porcelain
git rev-parse {기본 브랜치}
git bundle verify {묶음 폴더}\task-NNN.bundle
```

하나라도 다르면 멈춘다. 작업 트리가 깨끗하지 않으면 기존 변경을 정리하지 말고 멈춘다.

## 가져오기와 검토

```sh
git fetch {묶음 폴더}/task-NNN.bundle task-NNN:refs/remotes/offline/task-NNN
git rev-parse offline/task-NNN                 # {head SHA}와 같아야 한다
git log --oneline {기본 브랜치}..offline/task-NNN
git diff --stat {기본 브랜치}...offline/task-NNN
git diff --check {기본 브랜치}...offline/task-NNN
```

PowerShell에서도 같은 명령을 쓴다. 경로는 `{묶음 폴더}\task-NNN.bundle`로 적는다.  
커밋 목록과 변경 파일이 결과서와 다르면 멈춘다.

## 재검증

```sh
{프로젝트 검증 명령. 예: 문서 형식 검사, 빌드, 테스트}
```

실행할 수 없는 검증은 이유와 담당자를 적고 작업지시자에게 병합 여부를 다시 묻는다.

## 병합

```sh
git switch {기본 브랜치}
git merge --no-ff offline/task-NNN -m "Merge offline task-NNN: {REQ 제목}"
git log -1 --format=%P              # 부모 SHA가 두 개여야 한다
```

충돌이 나면 해결하지 말고 되돌린 뒤 멈춘다.

```sh
git merge --abort
git status --porcelain              # 0행이어야 한다
```

원격에 닿으면 정상 push만 한다. `--force`는 쓰지 않는다.

## 결과 기록

- 적용한 사람과 시각: {이름, YYYY-MM-DD HH:mm:ss KST}
- 재검증 결과: {명령과 결과}
- 병합 커밋: {SHA 또는 보류}
- push·PR·이슈 상태: {확인한 사실만}
- 남은 일: {원격 복구 뒤 대조, 이슈 닫기 등}

이 기록을 작업지시자에게 전달한다. 에이전트는 원격이 복구되면 이 기록과 실제 원격 상태를 대조한다.

## 감사로그

새 문서에서는 아래 템플릿 정비 기록을 [감사로그 작성 규칙](../manual/README.md#감사로그-작성)에 따라 해당 문서의 실제 사용 기록으로 바꾼다.

| 기록 시각 (KST)     | 스킬                | 확인 방식               | 적용 내용·한계                                                                                                                                                                                                                         |
| ------------------- | ------------------- | ----------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| 2026-11-21 01:00:17 | `technical-writing` | 앞서 호출한 지침 재사용 | 하이퍼-워터폴 인계서 양식을 REDD 식별자와 sh·PowerShell 병기로 다시 썼다. 명령마다 기대 결과를 주석으로 붙였다.                                                                                                                        |
| 2026-11-21 01:00:17 | `eli5`              | 앞서 호출한 지침 재사용 | 받는 사람이 멈춰야 할 때를 단계마다 한 줄로 적었다.                                                                                                                                                                                    |
| 2026-11-21 01:04:57 | `technical-writing` | 앞서 호출한 지침 재사용 | task-012 Stage 002 시험 보정. 묶음을 저장소 안에 복사하면 작업 트리 확인이 실패하므로 묶음 폴더를 저장소 밖 경로로 지정하게 했다. `git bundle verify`의 출력 문구는 언어 설정에 따라 달라 종료 코드와 필요한 참조 SHA로 판단하게 했다. |
