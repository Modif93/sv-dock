# 분리 worktree에 만든 문서가 작업지시자 화면에 보이지 않음

방법론과 함께 배포하는 일반 사례다. 특정 저장소의 사건을 교훈과 절차만 남겨 다시 썼으며, 이 저장소에서 실행한 결과가 아니다.

저장 위치: `mydocs/troubleshooting/worktree-document-location.md`.  
사용 방법은 [문제 기록 안내](./README.md)를 따른다.

## 문서 정보

- 출처: 방법론 일반 사례
- 기록 시각 (KST): 2026-11-21 00:11:34
- 관련 task·단계 문서: 없음
- 분류: Git·작업 위치

## 증상

- 작업지시자가 편집기에서 열어 둔 저장소의 `mydocs/`에 새 분석서·계획서가 보이지 않는다.
- 문서가 저장소 옆의 다른 폴더(분리한 worktree)에 만들어져 있다.
- 새 worktree에는 원래 작업 폴더에 있던 양식이나 스킬 파일 일부가 없다.

## 재현 조건

```sh
git status --short
git worktree add ../{저장소 이름}-task-NNN -b task-NNN main
cd ../{저장소 이름}-task-NNN
test -e mydocs/_templates/task_order.md || echo "양식 없음"
```

- 환경: 원래 작업 폴더에 커밋하지 않은 변경과 추적하지 않은 파일이 있다.
- 입력: 기존 변경을 보호하려고 task를 새 worktree에서 시작한다. 편집기는 원래 폴더만 열고 있다.

## 원인

- 직접 원인: worktree를 분리하면서, 작업지시자가 보는 폴더와 에이전트가 문서를 쓰는 폴더가 달라진다는 점을 착수 전에 합의하지 않았다. worktree는 브랜치를 공유하지만 파일 시스템은 따로다.
- 구조적 원인: 방법론 양식과 스킬이 Git에 추적되지 않아, 커밋된 파일만 꺼내는 새 worktree에 없었다.

## 해결

- 작업지시자가 보는 폴더에 문서를 옮기지 않고, 정본 worktree를 하나로 정해 작업지시자에게 알렸다.
- 방법론 파일을 먼저 커밋하고 나서 worktree를 다시 만들었다.
- 같은 task 문서를 두 worktree에 복제하지 않았다.

## 재발 방지

- 문서를 만들기 전에 작업 위치를 확인한다: `pwd`, `git rev-parse --show-toplevel`, `git worktree list --porcelain`.
- 작업지시자가 보는 경로와 실제 작업 경로가 다르면 파일을 만들기 전에 알리고, 어느 쪽을 정본으로 할지 정한다.
- worktree를 분리하기 전에 방법론 파일이 추적되는지 확인한다(`git ls-files --error-unmatch mydocs/_templates/task_order.md`). 실패하면 분리하지 않고 보고한다.
- 원래 폴더의 추적되지 않은 양식을 새 worktree에서 읽어 결과물만 만드는 혼합 경로를 쓰지 않는다.
- 커밋 전에 `git rev-parse --show-toplevel`이 합의한 정본 경로와 같은지 확인한다.

## 검증

```sh
pwd
git rev-parse --show-toplevel
git worktree list --porcelain
git ls-files --error-unmatch mydocs/_templates/task_order.md
```

- 통과 조건: 작업 루트가 합의한 정본 경로와 같다. 방법론 양식이 Git에 추적된다. 같은 task 문서가 한 worktree에만 있다.

## 참고

- [Git 절차 매뉴얼의 브랜치와 worktree](../manual/git_workflow_guide.md#브랜치와-worktree)
- [task 브랜치가 기본 작업 폴더를 점유](./worktree-branch-occupation.md)

## 감사로그

| 기록 시각 (KST)     | 스킬                | 확인 방식               | 적용 내용·한계                                                                                                                           |
| ------------------- | ------------------- | ----------------------- | ---------------------------------------------------------------------------------------------------------------------------------------- |
| 2026-11-21 00:11:34 | `technical-writing` | 앞서 호출한 지침 재사용 | 하이퍼-워터폴 운영 기록 한 건을 원본 저장소를 특정하는 값 없이 REDD 용어로 다시 썼다. 원본의 실제 결과는 옮기지 않고 통과 조건만 적었다. |
| 2026-11-21 00:11:34 | `eli5`              | 앞서 호출한 지침 재사용 | 증상을 에이전트가 실제로 보게 되는 장면으로 먼저 적고, 재발 방지를 행동 단위 목록으로 적었다.                                            |
