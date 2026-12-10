---
name: offline-handoff
description: 원격 플랫폼과 원격 Git에 모두 닿지 않을 때, 완료 승인된 task를 Git bundle·patch와 SHA-256 묶음으로 만들어 검증하고 인계서를 채운다. 인계 항목을 포함한 완료 승인을 받은 뒤에만 쓴다.
---

# 오프라인 병합 인계

세 조건을 확인하고, 범위를 SHA로 고정한 묶음을 저장소 밖에 만들어 검증한 뒤 인계서를 채운다.  
규칙은 [오프라인 병합 인계 매뉴얼](../../manual/offline_handoff_guide.md)에 있다.

## 언제 쓰나

- 완료 승인 단계의 task가 있는데 원격 플랫폼 API와 원격 Git이 모두 실패할 때.

원격 Git만 되면 이 스킬을 쓰지 않는다. 브랜치를 push하고 PR은 복구 뒤 재개한다.

## 사전 조건

- 매뉴얼의 [언제 쓰나](../../manual/offline_handoff_guide.md#언제-쓰나) 세 조건이 모두 맞다.
- ITK `승인 이력`의 완료 승인에 [인계 승인](../../manual/offline_handoff_guide.md#인계-승인) 항목(source·target 브랜치와 SHA, 사유, 받는 쪽 검증, `--no-ff` 허용)이 모두 있다.
- 종결 커밋을 만들었고 `git status --porcelain`이 0행이다.

## 절차

1. [원격 작업 전 점검](../../manual/git_workflow_guide.md#원격-작업-전-점검)을 지금 다시 해 결과를 적는다. 하나라도 통과하면 멈추고 정상 절차로 돌아간다.
2. [환경 판정](../../manual/offline_handoff_guide.md#환경-판정)의 `NETWORK`·`PLATFORM`·`AGENT`를 판정한다.
3. `git rev-parse task-NNN`과 `git rev-parse main`이 승인 질문의 head·base SHA와 같은지 확인한다. 다르면 멈추고 다시 승인받는다.
4. [묶음 만들기](../../manual/offline_handoff_guide.md#묶음-만들기)의 명령으로 저장소 밖에 bundle, patch, `SHA256SUMS`를 만들고 `git bundle verify`의 종료 코드가 0인지 확인한다.
5. [인계서 양식](../../_templates/offline_handoff.md)을 묶음 폴더의 `HANDOFF.md`로 복사해 실제 SHA, 검증 명령, 중단 조건을 채운다.
6. 최종 작업결과서 `남은 일`에 파일 목록, SHA-256, 환경 판정, 받는 쪽 결과를 아직 확인하지 못했다는 사실을 적는다.
7. 판정 결과에 따라 묶음과 인계서를 전달하고 작업지시자에게 보고한다.

## 완료 조건

- 묶음 폴더에 bundle, patch, `SHA256SUMS`, `HANDOFF.md`가 있고 `shasum -a 256 -c SHA256SUMS`가 통과한다.
- `HANDOFF.md`의 head·base SHA가 승인 질문의 값과 같다.
- 결과서 `남은 일`에 인계 상태가 있고, 어디에도 PR 병합·이슈 닫기로 기록되어 있지 않다.

## 금지

- 인계 승인 항목이 빠진 승인으로 인계하는 것.
- base SHA가 승인 때와 달라졌는데 묶음을 만들거나 전달하는 것.
- 커밋하지 않은 변경, 다른 작업자의 변경, 자격 증명을 묶음에 넣는 것. 묶음을 저장소에 커밋하는 것.
- 인계 완료를 병합·종결·이슈 닫기로 기록하는 것. 병합 확인은 복구 뒤 `pr-merge-cleanup`으로 한다.

## 근거 매뉴얼

- [오프라인 병합 인계 매뉴얼](../../manual/offline_handoff_guide.md)
- [Git 절차 매뉴얼의 원격 작업 전 점검](../../manual/git_workflow_guide.md#원격-작업-전-점검)
- [원격 플랫폼 접속 불가](../../troubleshooting/remote-unreachable.md)

## 감사로그

| 기록 시각 (KST)     | 스킬                 | 확인 방식 | 적용 내용·한계                                                                                 |
| ------------------- | -------------------- | --------- | ---------------------------------------------------------------------------------------------- |
| 2026-11-23 15:56:15 | `technical-writing`  | 호출 성공 | 매뉴얼의 판정 표와 명령은 옮기지 않고 절 링크로 두었다. 이 파일에는 순서와 완료 조건만 적었다. |
| 2026-11-23 15:56:15 | `writing-for-agents` | 호출 성공 | 다시 점검해 하나라도 통과하면 멈추는 분기를 첫 단계에 두어 조건이 틀린 인계를 막았다.          |
