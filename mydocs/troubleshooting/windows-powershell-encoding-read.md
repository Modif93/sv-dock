# Windows PowerShell 5.1에서 BOM 없는 UTF-8 문서의 한글이 깨짐

방법론과 함께 배포하는 일반 사례다. 특정 저장소의 사건을 교훈과 절차만 남겨 다시 썼으며, 이 저장소에서 실행한 결과가 아니다.

저장 위치: `mydocs/troubleshooting/windows-powershell-encoding-read.md`.  
사용 방법은 [문제 기록 안내](./README.md)를 따른다.

## 문서 정보

- 출처: 방법론 일반 사례
- 기록 시각 (KST): 2026-11-21 00:11:34
- 관련 task·단계 문서: 없음
- 분류: 인코딩·도구 환경

## 증상

- Windows PowerShell에서 스킬·매뉴얼 Markdown을 `Get-Content`로 읽으면 한글이 알아볼 수 없는 문자로 깨져 나온다.
- 파일을 다른 편집기로 열면 정상이다.

## 재현 조건

```powershell
$PSVersionTable.PSVersion
Get-Content mydocs\manual\README.md -TotalCount 5
```

- 환경: Windows PowerShell Desktop 5.1.
- 입력: BOM 없이 저장한 UTF-8 한글 Markdown.

## 원인

- 파일은 EUC-KR이 아니라 BOM 없는 UTF-8이다.
- Windows PowerShell 5.1의 `Get-Content`는 BOM 없는 파일을 UTF-8로 자동 판별하지 못해, `-Encoding`을 생략하면 시스템 기본 문자 인코딩으로 읽는다.
- `$OutputEncoding`은 외부 프로그램으로 보내는 출력 설정이라 이 입력 문제와 관계없다.

## 해결

읽을 때 인코딩을 지정했다. 파일은 바꾸지 않았다.

```powershell
Get-Content -LiteralPath mydocs\manual\README.md -Raw -Encoding UTF8

Get-ChildItem -Path mydocs -Recurse -Filter *.md -File |
  ForEach-Object { Get-Content -LiteralPath $_.FullName -Raw -Encoding UTF8 }

# 세션에서 반복해 읽을 때
$PSDefaultParameterValues['Get-Content:Encoding'] = 'utf8'
```

## 재발 방지

- Windows PowerShell 5.1에서 저장소 문서를 읽을 때 `Get-Content -Encoding UTF8`을 쓴다. 파이프라인 안의 `Get-Content`에도 생략하지 않는다.
- 깨진 출력만 보고 원본을 EUC-KR로 바꾸거나 BOM을 더하지 않는다.
- 인코딩이 의심되면 파일을 고치기 전에 엄격한 UTF-8 디코딩과 기대 문구 복원을 먼저 검사한다.
- 화면 출력 인코딩과 파일 입력 디코딩을 같은 문제로 다루지 않는다.

## 검증

```powershell
$strict = New-Object System.Text.UTF8Encoding($false, $true)
$bytes = [IO.File]::ReadAllBytes((Resolve-Path mydocs\manual\README.md))
$text = $strict.GetString($bytes)   # 예외가 없으면 올바른 UTF-8
$text.Contains('기대 문구')
```

- 통과 조건: 엄격한 UTF-8 디코딩이 예외 없이 끝나고 기대 문구가 있다. `-Encoding UTF8`로 읽은 출력에 기대 문구가 있다.
- 다른 플랫폼에서는 `python3 -c 'open("파일", encoding="utf-8").read()'`로 같은 확인을 한다.

## 참고

- [문제 기록 안내](./README.md)

## 감사로그

| 기록 시각 (KST)     | 스킬                | 확인 방식               | 적용 내용·한계                                                                                                                           |
| ------------------- | ------------------- | ----------------------- | ---------------------------------------------------------------------------------------------------------------------------------------- |
| 2026-11-21 00:11:34 | `technical-writing` | 앞서 호출한 지침 재사용 | 하이퍼-워터폴 운영 기록 한 건을 원본 저장소를 특정하는 값 없이 REDD 용어로 다시 썼다. 원본의 실제 결과는 옮기지 않고 통과 조건만 적었다. |
| 2026-11-21 00:11:34 | `eli5`              | 앞서 호출한 지침 재사용 | 증상을 에이전트가 실제로 보게 되는 장면으로 먼저 적고, 재발 방지를 행동 단위 목록으로 적었다.                                            |
