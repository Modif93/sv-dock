---
name: pr-merge-cleanup
description: task PR이 병합된 뒤 원격·로컬 브랜치와 worktree를 정리하고, 그 ITK의 마지막 task면 이슈 닫기를 진행한다. 완료 승인을 기록하고 PR을 병합 커밋으로 병합한 직후에 쓴다.
---

# PR 병합 뒤 정리

병합을 플랫폼에서 조회로 확인한 뒤에만 브랜치와 worktree를 지우고, 마지막 task면 이슈를 닫는다.  
규칙은 [Git 절차 매뉴얼의 이슈 닫기와 정리](../../manual/git_workflow_guide.md#이슈-닫기와-정리)에 있다.

## 언제 쓰나

- [PR과 병합](../../manual/git_workflow_guide.md#pr과-병합)의 완료 승인 뒤 순서 3(병합)을 마쳤을 때.
- 원격이 복구된 뒤 [오프라인 병합 인계](../../manual/offline_handoff_guide.md)로 넘긴 task의 병합을 확인할 때.

## 사전 조건

- 완료 승인이 ITK `승인 이력`에 있고, 종결 커밋이 push되어 있다.
- 리뷰를 요구하는 저장소면 [리뷰를 요구하는 저장소](../../manual/git_workflow_guide.md#리뷰를-요구하는-저장소)의 리뷰 확인을 마치고 병합했다.
- [원격 작업 전 점검](../../manual/git_workflow_guide.md#원격-작업-전-점검)이 통과한다.
- 정리할 task 번호(`task-NNN`)와 PR 번호를 안다.

## 절차

1. [플랫폼별 명령](../../manual/git_workflow_guide.md#플랫폼별-명령)의 PR 상태 확인 명령으로 PR이 병합됐는지 조회한다. 병합 전이면 멈추고 보고한다.
2. 원격 브랜치를 확인한다. `git ls-remote --heads origin task-NNN`이 비어 있으면 건너뛰고, 남아 있으면 `git push origin --delete task-NNN`으로 지운다.
3. 로컬 기본 브랜치를 갱신한다: `git fetch origin --prune`, `git switch main`, `git merge --ff-only origin/main`. 추적 원격 설정이 없어도 동작한다. 빨리 감기가 안 되면 멈추고 보고한다.
4. 이 task에 worktree를 썼으면 `git worktree remove ../{저장소 이름}-task-NNN` 뒤 `git worktree prune`을 실행한다.
5. `git branch -d task-NNN`으로 로컬 브랜치를 지운다. 거부되면 멈추고 병합되지 않은 커밋을 보고한다.
6. ITK의 task 목록을 [추적표](../../registry/traceability.md)에서 확인한다. 남은 task나 보류된 task가 있으면 이슈를 닫지 않고 끝낸다.
7. 마지막 task면 이슈에 ITK의 task 목록과 병합 결과를 댓글로 남기고 이슈를 닫는다. 본문은 [비ASCII 본문](../../manual/git_workflow_guide.md#비ascii-본문)대로 보내고, 다시 조회해 상태가 닫힘인지 확인한다.
8. 정리한 항목을 작업지시자에게 짧게 보고한다.

## 완료 조건

- PR 조회 결과가 병합됨이다.
- `git ls-remote --heads origin task-NNN`과 `git branch --list task-NNN`이 모두 비어 있다.
- `git worktree list`에 이 task의 worktree가 없다.
- `git branch --show-current`가 기본 브랜치다.
- 마지막 task였다면 이슈가 닫혀 있고 댓글이 깨지지 않았다. 아니면 이슈가 열려 있다.

## 금지

- 병합을 조회로 확인하기 전에 브랜치·worktree를 지우거나 이슈를 닫는 것.
- `git branch -D`를 작업지시자 승인 없이 쓰는 것.
- 다른 task의 브랜치와 worktree, 다른 작업자의 stash를 건드리는 것.

## 근거 매뉴얼

- [Git 절차 매뉴얼의 이슈 닫기와 정리](../../manual/git_workflow_guide.md#이슈-닫기와-정리)
- [Git 절차 매뉴얼의 PR과 병합](../../manual/git_workflow_guide.md#pr과-병합)
- [오프라인 병합 인계 매뉴얼의 기록과 복구 뒤 대조](../../manual/offline_handoff_guide.md#기록과-복구-뒤-대조)

## 감사로그

| 기록 시각 (KST)     | 스킬                 | 확인 방식               | 적용 내용·한계                                                                                                       |
| ------------------- | -------------------- | ----------------------- | -------------------------------------------------------------------------------------------------------------------- |
| 2026-11-23 15:56:15 | `technical-writing`  | 호출 성공               | 매뉴얼 절의 정리 규칙을 실행 순서로 옮기고 규칙 문장은 링크했다. 오늘할일 단계는 REDD에 없어 뺐다.                   |
| 2026-11-23 15:56:15 | `writing-for-agents` | 호출 성공               | 각 단계를 명령 결과로 끝나게 하고, 완료 조건을 조회 명령의 빈 출력으로 적었다.                                       |
| 2026-12-04 11:25:52 | `technical-writing`  | 앞서 호출한 지침 재사용 | task-015에서 절차 3의 `git pull --ff-only`를 추적 원격 없이도 동작하는 `git merge --ff-only origin/main`으로 바꿨다. |
| 2026-12-04 11:54:06 | `technical-writing`  | 앞서 호출한 지침 재사용 | 사전 조건에 리뷰 요구 저장소의 리뷰 확인 한 줄과 매뉴얼 링크를 더했다.                                               |
