# 문서 안내

mydocs는 REDD 워크플로의 모든 기록을 둔다.  
아래 표에서 문서 종류와 위치를 찾고, 해당 안내에서 작성 방법을 확인한다.

| 문서               | 위치                              | 작성 안내                                                           | 양식                                              |
| ------------------ | --------------------------------- | ------------------------------------------------------------------- | ------------------------------------------------- |
| 접수               | `intake/ITK-NNN.md`               | [intake](./intake/README.md)                                        | [접수 양식](./_templates/intake.md)               |
| 요구사항           | `requirements/REQ-NNN.md`         | [requirements](./requirements/README.md)                            | [요구사항 양식](./_templates/task_request.md)     |
| 분석서             | `task/01_order/TASK-NNN.md`       | [분석서 안내](./task/01_order/README.md)                            | [분석서 양식](./_templates/task_order.md)         |
| 작업계획서         | `task/02_plan/TASK-NNN.md`        | [계획서 안내](./task/02_plan/README.md)                             | [계획서 양식](./_templates/task_plans.md)         |
| 작업수행보고서     | `task/03_working/TASK-NNN-SSS.md` | [수행보고서 안내](./task/03_working/README.md)                      | [수행보고서 양식](./_templates/task_working.md)   |
| 최종 작업결과서    | `task/04_report/TASK-NNN.md`      | [결과서 안내](./task/04_report/README.md)                           | [결과서 양식](./_templates/task_report.md)        |
| 기술검토           | `reviews/{검토 식별자}.md`        | [reviews](./reviews/README.md)                                      | [기술검토 양식](./_templates/review.md)           |
| 아키텍처 결정      | `adr/ADR-NNN-제목.md`             | 양식의 작성 규칙                                                    | [ADR 양식](./_templates/adr.md)                   |
| 문제 기록          | `troubleshooting/{주제}.md`       | [troubleshooting](./troubleshooting/README.md)                      | [문제 기록 양식](./_templates/troubleshooting.md) |
| PR 본문            | 원격 플랫폼의 PR                  | [Git 절차 매뉴얼의 PR 본문](./manual/git_workflow_guide.md#pr-본문) | [PR 본문 양식](./_templates/pr_body.md)           |
| 저장소 스킬        | `skills/{이름}/SKILL.md`          | [skills](./skills/README.md)                                        | [SKILL.md 구성](./skills/README.md#skillmd-구성)  |
| AGENTS.md 감사로그 | `agents_audit_log.md`             | [감사로그 작성](./manual/README.md#감사로그-작성)                   | 없음                                              |

번호의 의미와 문서 사이의 연결은 [registry](./registry/README.md), task 진행 순서는 [task 색인](./task/README.md)에서 확인한다.  
승인 운영·감사로그·목록 갱신 같은 공통 규칙은 [문서 운영 안내](./manual/README.md)를 따른다.

## 감사로그

| 기록 시각 (KST)     | 스킬                | 확인 방식               | 적용 내용·한계                                                                                                                     |
| ------------------- | ------------------- | ----------------------- | ---------------------------------------------------------------------------------------------------------------------------------- |
| 2026-11-11 14:27:03 | `technical-writing` | 앞서 호출한 지침 재사용 | 프레임워크 저장소 정비 때 기존 매뉴얼·양식이 가리키던 없는 안내를 새로 만들었다. 규칙은 기존 문서에 연결하고 다시 정의하지 않았다. |
| 2026-11-11 14:27:03 | `eli5`              | 앞서 호출한 지침 재사용 | 어떤 문서를 어디서 찾는지 표 한 개로 먼저 보였다.                                                                                  |
| 2026-11-20 11:26:58 | `technical-writing` | 앞서 호출한 지침 재사용 | 방법론 명칭을 `REDD`로 바꿨다. 두 벌 본문을 같게 했다.                                                                             |
| 2026-11-21 00:01:00 | `technical-writing` | 앞서 호출한 지침 재사용 | 문서 구성 표에 문제 기록 행을 더했다. 두 벌 본문을 같게 했다.                                                                      |
| 2026-11-21 00:43:31 | `technical-writing` | 앞서 호출한 지침 재사용 | 문서 구성 표에 PR 본문 행을 더했다. 두 벌 본문을 같게 했다.                                                                        |
| 2026-11-21 01:54:53 | `technical-writing` | 앞서 호출한 지침 재사용 | 문서 구성 표에 저장소 스킬 행을 더했다. 두 벌 본문을 같게 했다.                                                                    |
| 2026-12-08 12:07:53 | `technical-writing` | 앞서 호출한 지침 재사용 | task-023에서 문서 표에 `agents_audit_log.md`(AGENTS.md 감사로그) 행을 더했다. 두 벌 안내를 같은 Stage에서 함께 고쳤다.             |
