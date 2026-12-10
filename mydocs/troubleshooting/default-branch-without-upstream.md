# 추적 원격이 없는 기본 브랜치에서 PR 병합 뒤 정리가 실패함

방법론과 함께 배포하는 일반 사례다. 이 방법론을 운영하다 겪은 사건을 교훈과 절차만 남겨 다시 썼으며, 적용 저장소에서 실행한 결과가 아니다.

저장 위치: `mydocs/troubleshooting/default-branch-without-upstream.md`.  
사용 방법은 [문제 기록 안내](./README.md)를 따른다.

## 문서 정보

- 출처: 방법론 일반 사례
- 기록 시각 (KST): 2026-12-04 11:25:52
- 관련 task·단계 문서: 없음
- 분류: Git·원격

## 증상

- PR을 병합한 뒤 정리 절차에서 `git pull --ff-only`가 "현재 브랜치에 추적 정보가 없습니다"(no tracking information)로 실패했다.
- 이어서 `git branch -d task-NNN`이 "not fully merged"로 거부됐다. 로컬 기본 브랜치가 병합 커밋을 아직 받지 못했기 때문이다.

## 재현 조건

```sh
git branch --unset-upstream main      # 기본 브랜치의 추적 원격이 없는 상태
# 원격에서 task-NNN PR이 병합된 뒤
git fetch origin --prune
git switch main
git pull --ff-only                    # 추적 정보가 없어 실패한다
git branch -d task-NNN                # main이 갱신되지 않아 거부된다
```

- 환경: 기본 브랜치를 원격 추적 없이 만들었거나(`git init` 뒤 원격을 나중에 붙임) 추적 설정을 지운 저장소.
- 입력: 원격에서 병합 커밋으로 병합된 task 브랜치.

## 원인

`git pull`은 현재 브랜치의 추적 원격(upstream) 설정을 보고 어디서 가져올지 정한다. 설정이 없으면 가져오지 않고 실패한다.  
정리 절차의 다른 명령과 달리 이 한 줄만 추적 설정에 기대고 있었다.

## 해결

추적 설정에 기대지 않는 명령으로 바꿨다. `-D`(강제 삭제)는 쓰지 않았다.

```sh
git fetch origin --prune
git switch main
git merge --ff-only origin/main
git branch -d task-NNN
```

## 재발 방지

- 기본 브랜치 갱신은 `git fetch` 뒤 `git merge --ff-only origin/{기본 브랜치}`로 한다. 추적 설정 여부와 관계없이 같은 명령이다.
- 빨리 감기가 안 되면(로컬 기본 브랜치에 원격에 없는 커밋이 있으면) 멈추고 보고한다.
- `git branch -d`가 거부되면 `-D`로 넘어가지 말고, 먼저 기본 브랜치가 원격과 맞는지 확인한다.

## 검증

```sh
git fetch origin --prune && git switch main && git merge --ff-only origin/main; echo "exit=$?"
git branch -d task-NNN; echo "exit=$?"
git branch --list task-NNN
```

- 통과 조건: 두 종료 코드가 0이고 마지막 명령이 빈 출력이다. 추적 원격 설정이 없는 기본 브랜치에서도 같다.

## 참고

- [Git 절차 매뉴얼의 이슈 닫기와 정리](../manual/git_workflow_guide.md#이슈-닫기와-정리)
- [원격 플랫폼 접속 불가](./remote-unreachable.md)

## 감사로그

| 기록 시각 (KST)     | 스킬                | 확인 방식               | 적용 내용·한계                                                                                  |
| ------------------- | ------------------- | ----------------------- | ----------------------------------------------------------------------------------------------- |
| 2026-12-04 11:25:52 | `technical-writing` | 앞서 호출한 지침 재사용 | 저장소 스킬 `pr-merge-cleanup`을 처음 쓸 때 겪은 실패를 저장소 특정 값 없이 일반 사례로 적었다. |
| 2026-12-04 11:25:52 | `eli5`              | 앞서 호출한 지침 재사용 | 실패한 두 명령이 왜 연달아 실패했는지 원인 두 문장으로 적었다.                                  |
