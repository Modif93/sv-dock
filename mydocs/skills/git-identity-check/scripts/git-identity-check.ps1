# git-identity-check.ps1: 커밋 작성자(Git user.name, user.email)와 원격 플랫폼 토큰 소유자가 같은 계정인지 감사한다.
# 기본은 읽기 전용이다. -Apply는 작업지시자 승인 뒤에만 쓰며 저장소 로컬 설정(git config --local)만 바꾼다.
# 토큰은 환경변수에서 읽고 출력하지 않는다.
#   Gitea: GITEA_TOKEN, 헤더 "Authorization: token", {주소}/api/v1/user
#   GitHub: GH_TOKEN, 헤더 "Authorization: Bearer", https://api.github.com/user
# 사용: powershell -NoProfile -File git-identity-check.ps1 [-Apply] [-Platform gitea|github]
[CmdletBinding()]
param(
  [switch]$Apply,
  [ValidateSet('', 'gitea', 'github')][string]$Platform = ''
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

function Stop-Check([string]$Message) {
  Write-Error "중단: $Message"
  exit 2
}

function Get-GitValue([string[]]$Arguments) {
  $output = @(& git @Arguments 2>$null)
  if ($LASTEXITCODE -ne 0) { return '' }
  return ([string]($output | Select-Object -Last 1)).Trim()
}

& git rev-parse --is-inside-work-tree *> $null
if ($LASTEXITCODE -ne 0) { Stop-Check 'Git 저장소 안에서 실행해야 한다.' }
$originUrl = Get-GitValue @('remote', 'get-url', 'origin')
if (-not $originUrl) { Stop-Check 'origin 원격이 없다.' }
$origin = [Uri]$originUrl
if ($origin.Scheme -notin @('http', 'https')) { Stop-Check 'origin이 HTTP 또는 HTTPS 주소가 아니다.' }
$hostBase = "$($origin.Scheme)://$($origin.Authority)"

if (-not $Platform) {
  $Platform = if ($hostBase -eq 'https://github.com') { 'github' } else { 'gitea' }
}
if ($Platform -eq 'github') {
  $tokenName = 'GH_TOKEN'; $scheme = 'Bearer'; $userUrl = 'https://api.github.com/user'; $nameField = 'name'
} else {
  $tokenName = 'GITEA_TOKEN'; $scheme = 'token'; $userUrl = "$hostBase/api/v1/user"; $nameField = 'full_name'
}

$token = [Environment]::GetEnvironmentVariable($tokenName)
if ([string]::IsNullOrWhiteSpace($token)) { Stop-Check "$tokenName 환경변수가 없다." }

$headers = @{ Authorization = "$scheme $token"; Accept = 'application/json' }
try {
  $user = Invoke-RestMethod -Method Get -Uri $userUrl -Headers $headers -TimeoutSec 5
} catch {
  Stop-Check '토큰 소유자 조회가 실패했다(401·403 인증·권한, 404 주소, 연결).'
} finally {
  $headers = $null
}

$login = ([string]$user.login).Trim()
$name = ([string]$user.$nameField).Trim()
$email = ([string]$user.email).Trim()
if (-not $login) { Stop-Check '응답에 login이 없다.' }
if (-not $email) { Stop-Check '토큰 소유자의 이메일이 비어 있다. 추정하지 않는다. 작업지시자에게 쓸 이메일을 확인한다.' }
$expectedName = if ($name) { $name } else { $login }

function Get-Identity {
  [ordered]@{
    Name = Get-GitValue @('config', '--get', 'user.name')
    Email = Get-GitValue @('config', '--get', 'user.email')
    NameFrom = (Get-GitValue @('config', '--show-origin', '--get', 'user.name')).Split("`t")[0]
    EmailFrom = (Get-GitValue @('config', '--show-origin', '--get', 'user.email')).Split("`t")[0]
  }
}

function Test-Match($identity) {
  [string]::Equals($identity.Name, $expectedName, [StringComparison]::Ordinal) -and
  [string]::Equals($identity.Email, $email, [StringComparison]::OrdinalIgnoreCase)
}

function Write-Report($identity, [string]$status, [string]$applied) {
  [pscustomobject][ordered]@{
    Status = $status
    Platform = $Platform
    TokenLogin = $login
    ExpectedName = $expectedName
    ExpectedEmail = $email
    CurrentName = "$($identity.Name) [$($identity.NameFrom)]"
    CurrentEmail = "$($identity.Email) [$($identity.EmailFrom)]"
    Applied = $applied
  }
}

$identity = Get-Identity
if (Test-Match $identity) {
  Write-Report $identity '일치' '하지 않음(이미 일치)'
  exit 0
}

if (-not $Apply) {
  Write-Report $identity '불일치' '하지 않음(감사 모드). 작업지시자 승인 뒤 -Apply로 다시 실행한다.'
  Write-Output "계획: git config --local user.name `"$expectedName`""
  Write-Output "계획: git config --local user.email `"$email`""
  exit 0
}

& git config --local user.name $expectedName
if ($LASTEXITCODE -ne 0) { Stop-Check 'user.name을 쓰지 못했다.' }
& git config --local user.email $email
if ($LASTEXITCODE -ne 0) { Stop-Check 'user.email을 쓰지 못했다.' }

$identity = Get-Identity
if (-not (Test-Match $identity)) { Stop-Check '적용 뒤 값이 기대값과 다르다. 더 높은 우선순위의 설정이 있는지 확인한다.' }

$configPath = Get-GitValue @('rev-parse', '--git-path', 'config')
$configText = [IO.File]::ReadAllText((Resolve-Path $configPath))
if ($configText.Contains($token)) { Stop-Check '저장소 설정 파일에 토큰 값이 있다. 작업을 멈추고 작업지시자에게 알린다.' }
$token = $null

Write-Report $identity '일치' 'git config --local 두 값을 썼다.'
