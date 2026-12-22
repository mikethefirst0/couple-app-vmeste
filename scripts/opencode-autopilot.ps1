#Requires -Version 7.0
[CmdletBinding()]
param(
  [string]$PhasesFile = "prompts\phases.json",
  [string]$DefaultModel = "apiship/gpt-6.3-astra#high",
  [int]$MaxPhaseTries = 3,
  [int]$MaxContextRestarts = 5,
  [int]$MaxCallsPerRun = 10,
  [int]$DefaultTimeoutSec = 900,
  [switch]$AllowDirtyResume,
  [switch]$DryRun
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

$RepoRoot = (Get-Location).Path
$AutoDir = Join-Path $RepoRoot ".autopilot"
$LogDir = Join-Path $AutoDir "logs"
$LockFile = Join-Path $AutoDir "autopilot.lock"
$DiagFile = Join-Path $AutoDir "last_diag.txt"

New-Item -ItemType Directory -Force -Path $LogDir | Out-Null

if (Test-Path $LockFile) {
  $existingPid = (Get-Content $LockFile -Raw).Trim()
  if ($existingPid -match '^\d+$' -and (Get-Process -Id ([int]$existingPid) -ErrorAction SilentlyContinue)) {
    Write-Warning "[LOCK] Автопилот уже активен (PID $existingPid)."
    exit 0
  }
  Remove-Item $LockFile -Force -ErrorAction SilentlyContinue
}
Set-Content -Path $LockFile -Value $PID

function Invoke-WithTimeout {
  param([string]$FilePath, [string[]]$Arguments, [int]$TimeoutSec)
  $psi = [System.Diagnostics.ProcessStartInfo]::new()
  $psi.FileName = $FilePath
  $psi.WorkingDirectory = $RepoRoot
  foreach ($arg in $Arguments) { [void]$psi.ArgumentList.Add($arg) }
  $psi.RedirectStandardOutput = $true
  $psi.RedirectStandardError = $true
  $psi.UseShellExecute = $false
  $proc = [System.Diagnostics.Process]::Start($psi)
  $outTask = $proc.StandardOutput.ReadToEndAsync()
  $errTask = $proc.StandardError.ReadToEndAsync()
  if (-not $proc.WaitForExit($TimeoutSec * 1000)) {
    try { $proc.Kill($true) } catch {}
    return [PSCustomObject]@{ ExitCode = 124; StdOut = ""; StdErr = "Timeout ${TimeoutSec}s" }
  }
  return [PSCustomObject]@{
    ExitCode = $proc.ExitCode
    StdOut = $outTask.GetAwaiter().GetResult()
    StdErr = $errTask.GetAwaiter().GetResult()
  }
}

function Test-ContextLimitFailure {
  param([string]$StdOut, [string]$StdErr)
  $parts = @()
  if (-not [string]::IsNullOrWhiteSpace($StdErr)) {
    $parts += $StdErr
  }
  if (-not [string]::IsNullOrWhiteSpace($StdOut)) {
    $tailLength = [Math]::Min($StdOut.Length, 4000)
    $parts += $StdOut.Substring($StdOut.Length - $tailLength)
  }
  $text = $parts -join "`n"
  if ([string]::IsNullOrWhiteSpace($text)) { return $false }

  $patterns = @(
    'ContextOverflowError',
    'context_length_exceeded',
    'context_window_exceeded',
    'maximum context length',
    'context window exceeded',
    'context window exceeds',
    'context length exceeded',
    'prompt is too long',
    'input is too long',
    'request too large',
    'too many tokens',
    'token limit (exceeded|reached)'
  )
  foreach ($pattern in $patterns) {
    if ($text -match $pattern) { return $true }
  }
  return $false
}

try {
  $oc = (Get-Command opencode -ErrorAction Stop).Source
  $git = (Get-Command git -ErrorAction Stop).Source
  $bash = (Get-Command bash -ErrorAction Stop).Source

  $branch = (& $git rev-parse --abbrev-ref HEAD).Trim()
  if ($branch -in @("main", "master", "HEAD")) {
    throw "Запуск на ветке '$branch' запрещён. Переключитесь на autopilot/wave1-mvp."
  }
  if (-not $AllowDirtyResume -and -not [string]::IsNullOrWhiteSpace((& $git status --porcelain))) {
    throw "Рабочее дерево Git не чистое. Сделайте commit/stash или передайте -AllowDirtyResume."
  }

  $phases = Get-Content (Join-Path $RepoRoot $PhasesFile) -Raw | ConvertFrom-Json
  $callsMade = 0

  foreach ($phase in $phases) {
    $doneFile = Join-Path $AutoDir "$($phase.id).done"
    $triesFile = Join-Path $AutoDir "$($phase.id).tries"

    if (Test-Path $doneFile) {
      Write-Host "[SKIP] $($phase.id) уже завершена."
      continue
    }

    $tries = if (Test-Path $triesFile) { [int](Get-Content $triesFile -Raw) } else { 0 }
    $phaseModel = if ($phase.PSObject.Properties['model'] -and $phase.model) { $phase.model } else { $DefaultModel }
    $phaseAgent = if ($phase.PSObject.Properties['agent'] -and $phase.agent) { $phase.agent } else { "build" }
    $timeout = if ($phase.PSObject.Properties['timeout_sec'] -and $phase.timeout_sec) { [int]$phase.timeout_sec } else { $DefaultTimeoutSec }

    $verified = $false
    while ($tries -lt $MaxPhaseTries -and -not $verified) {
      if ($callsMade -ge $MaxCallsPerRun) {
        throw "[BUDGET STOP] Достигнут лимит вызовов за прогон ($MaxCallsPerRun). Прогресс сохранён в docs/STATE.md; перезапустите автопилот. Проверьте 'opencode stats'."
      }

      $tries++
      Set-Content -Path $triesFile -Value $tries

      $retryContext = ""
      if ($tries -gt 1 -and (Test-Path $DiagFile)) {
        $diagText = (Get-Content $DiagFile -Raw)
        if ($diagText.Length -gt 4000) { $diagText = $diagText.Substring($diagText.Length - 4000) }
        $retryContext = "`n`nПРЕДЫДУЩАЯ ПОПЫТКА ПРОВАЛИЛАСЬ. Исправь конкретную ошибку из диагностики:`n$diagText"
      }

      $prompt = @"
Выполни фазу '$($phase.id)' автономно (попытка $tries/$MaxPhaseTries).
Строго соблюдай AGENTS.md, docs/DECISIONS.md и docs/BLUEPRINT.md.
Перед началом прочитай docs/STATE.md и проверь, не выполнена ли часть фазы предыдущей сессией.
По ходу фазы после каждого завершённого логического шага обновляй docs/STATE.md (что сделано, какие файлы изменены, следующий шаг), чтобы новая сессия могла продолжить работу без потерь.
Задача: $($phase.prompt)$retryContext
"@

      if ($DryRun) {
        Write-Host "[DRY] $prompt"
        $verified = $true
        break
      }

      $contextRestarts = 0
      $sessionPrompt = $prompt
      $res = $null
      while ($true) {
        if ($callsMade -ge $MaxCallsPerRun) {
          throw "[BUDGET STOP] Достигнут лимит вызовов за прогон ($MaxCallsPerRun). Прогресс сохранён в docs/STATE.md; перезапустите автопилот. Проверьте 'opencode stats'."
        }
        $callsMade++

        $logSuffix = if ($contextRestarts -gt 0) { "-ctx$contextRestarts" } else { "" }
        $log = Join-Path $LogDir "$($phase.id)-try$tries$logSuffix-$(Get-Date -Format 'yyyyMMdd-HHmmss-fff').log"
        Write-Host "[RUN] $($phase.id) try $tries/$MaxPhaseTries ctx $contextRestarts/$MaxContextRestarts | agent=$phaseAgent | model=$phaseModel" -ForegroundColor Cyan

        $res = Invoke-WithTimeout -FilePath $oc -Arguments @(
          "run", "--standalone", "--auto", "--model", $phaseModel, "--agent", $phaseAgent, $sessionPrompt
        ) -TimeoutSec $timeout

        $res.StdOut | Set-Content $log -Encoding UTF8
        $res.StdErr | Add-Content $log -Encoding UTF8

        if ($res.ExitCode -eq 0) { break }

        if (Test-ContextLimitFailure -StdOut $res.StdOut -StdErr $res.StdErr) {
          if ($contextRestarts -lt $MaxContextRestarts) {
            $contextRestarts++
            Write-Warning "[CONTEXT] $($phase.id): контекст сессии исчерпан. Запускаю новую сессию ($contextRestarts/$MaxContextRestarts) с продолжением по docs/STATE.md..."
            $sessionPrompt = @"
Продолжи фазу '$($phase.id)' в новой сессии: контекст предыдущей сессии исчерпан (рестарт контекста $contextRestarts/$MaxContextRestarts, попытка $tries/$MaxPhaseTries).
Строго соблюдай AGENTS.md, docs/DECISIONS.md и docs/BLUEPRINT.md.
Сначала прочитай docs/STATE.md, затем проверь git status и git diff и продолжи с места остановки, не переделывая уже готовое.
Лог предыдущей сессии: $log (при необходимости посмотри его последние строки).
После каждого логического шага обновляй docs/STATE.md (что сделано, какие файлы изменены, следующий шаг), чтобы новая сессия могла продолжить работу.
Задача: $($phase.prompt)
"@
            continue
          }
          Write-Warning "[CONTEXT] $($phase.id): исчерпан лимит рестартов контекста ($MaxContextRestarts)."
        }

        $diag = "Phase: $($phase.id)`nExit: $($res.ExitCode)`nLog: $log`n$($res.StdErr)"
        Set-Content -Path $DiagFile -Value $diag -Encoding UTF8
        Write-Warning "[FAIL] OpenCode exit $($res.ExitCode). Повтор..."
        break
      }

      if ($res.ExitCode -ne 0) {
        continue
      }

      $verifyRes = Invoke-WithTimeout -FilePath $bash -Arguments @("-lc", $phase.verify_cmd) -TimeoutSec 300
      if ($verifyRes.ExitCode -ne 0) {
        $diag = "Phase: $($phase.id)`nVERIFY FAILED (exit $($verifyRes.ExitCode)):`n$($verifyRes.StdOut)`n$($verifyRes.StdErr)"
        Set-Content -Path $DiagFile -Value $diag -Encoding UTF8
        Write-Warning "[VERIFY FAIL] $($phase.id). Повтор..."
        continue
      }

      $verified = $true
    }

    if (-not $verified) {
      throw "[STOP] Фаза $($phase.id) провалилась после $MaxPhaseTries попыток. См. $DiagFile"
    }

    if (-not $DryRun) {
      Remove-Item $DiagFile -Force -ErrorAction SilentlyContinue
      Set-Content -Path $doneFile -Value (Get-Date -Format "o")
      & $git add -A
      & $git commit -m "feat($($phase.id)): autonomous build verified"
      & $git tag -f "phase-$($phase.id)-ok"
      Write-Host "[OK] $($phase.id) верифицирована и закоммичена." -ForegroundColor Green
      & $oc stats
    }
  }
} finally {
  Remove-Item $LockFile -Force -ErrorAction SilentlyContinue
}
