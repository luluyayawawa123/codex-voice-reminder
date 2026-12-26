# Silent Windows integration test. No global installation or user conversations involved.
$ErrorActionPreference = 'Stop'
$source = [IO.File]::ReadAllText((Join-Path $PSScriptRoot '..\README.md')).Replace([string][char]13,'')
function Get-ReminderBlock($heading) {
    $body = $source.Substring($source.IndexOf("## $heading"))
    $fence = ([string][char]96) * 3
    $body = $body.Substring($body.IndexOf($fence) + 3)
    $body.Substring($body.IndexOf([char]10) + 1, $body.IndexOf($fence) - $body.IndexOf([char]10) - 1)
}
$id = [guid]::NewGuid().ToString('N')
$root = Join-Path ([IO.Path]::GetTempPath()) "voice-test-$id"
$prefix = "Local\VoiceTest.$id."
$scriptFile = Join-Path $root 'remind.ps1'
$code = (Get-ReminderBlock 'remind.ps1').Replace('Local\CodexVoiceReminder.v1.', $prefix)
$code = $code.Replace('$firstDelay = 60','$firstDelay = 0').Replace('$interval = 30','$interval = 7')
# Keep the normal TTS, effects, duration and SoundPlayer. Zero just the PCM samples.
$code = $code.Replace('$stream = [IO.MemoryStream]::new($bytes)', @'
$offset = [Text.Encoding]::ASCII.GetString($bytes).IndexOf('data') + 8
if ($offset -lt 44 -or $offset -gt 1024) { throw 'Unexpected WAV header' }
[Array]::Clear($bytes,$offset,$bytes.Length - $offset)
$stream = [IO.MemoryStream]::new($bytes)
'@)
if (!$code.Contains($prefix) -or !$code.Contains('[Array]::Clear(') -or $code.Contains('CodexVoiceReminder.v1.')) {
    throw 'Test isolation failed'
}
$workers = @{}
function Start-TestWorker([string]$key, [int]$limit = 80000) {
    $path = Join-Path $root "$key.ps1"
    $body = $code.Replace('$limitMs = 1800000',('$limitMs = ' + $limit))
    [IO.File]::WriteAllText($path,$body,[Text.UTF8Encoding]::new($true))
    $params = @('-NoProfile','-NonInteractive','-File',('"' + $path + '"'),'Worker','-ThreadId',$key,
        '-Label','Test','-Progress','Ready','-Request','Check','-Tail','OK')
    $workers[$key] = Start-Process powershell.exe -WindowStyle Hidden -PassThru -ArgumentList $params -RedirectStandardError "$root\$key.err"
}
function Get-TestTrace($key) {
    $log = Join-Path $root "trace-$($workers[$key].Id).log"
    if (Test-Path -LiteralPath $log) { Get-Content -LiteralPath $log }
}
function Wait-TestStage($key,$stage,$count = 1) {
    $end = [DateTime]::UtcNow.AddSeconds(55)
    while (@(Get-TestTrace $key | Where-Object { $_ -like "* $stage" }).Count -lt $count) {
        if ($workers[$key].HasExited -or [DateTime]::UtcNow -gt $end) {
            throw "$key failed waiting for $stage ($count): $(Get-Content -LiteralPath "$root\$key.err")"
        }
        Start-Sleep -Milliseconds 60
    }
}
$oldTrace = $env:CODEX_VOICE_TRACE
$env:CODEX_VOICE_TRACE = '1'
$gate = [Threading.Mutex]::new($true,($prefix + 'speaker'))
$held = $true
try {
    [void][IO.Directory]::CreateDirectory($root)
    [IO.File]::WriteAllText($scriptFile,$code,[Text.UTF8Encoding]::new($true))
    [IO.File]::WriteAllText("$root\arcade.txt",(Get-ReminderBlock 'arcade.txt'))
    $live = @('A','B','C')
    foreach ($key in $live + 'Cancelled') { Start-TestWorker $key }
    foreach ($key in $live + 'Cancelled') { Wait-TestStage $key 'queued' }
    if ((& $scriptFile Status -ThreadId A) -ne 'running') { throw 'Missing queued worker' }
    if ((& $scriptFile Stop -ThreadId Cancelled) -ne 'stopped') { throw 'Stop failed' }
    if (!$workers.Cancelled.WaitForExit(1500)) { throw 'Stop blocked on speaker' }
    Start-TestWorker 'Expired' 4000
    Wait-TestStage 'Expired' 'queued'
    if (!$workers.Expired.WaitForExit(5000)) { throw 'Deadline ignored' }
    foreach ($key in $workers.Keys) {
        if ((Get-TestTrace $key) -match ' playing$') { throw "$key played while blocked" }
    }
    'PASS: waiting, cancel and expiry'
    $gate.ReleaseMutex()
    $held = $false
    foreach ($key in $live) { Wait-TestStage $key 'completed' 2 }
    $timeline = foreach ($key in $live) {
        foreach ($line in (Get-TestTrace $key)) { "$line $key" }
    }
    $playing = $null
    $last = @{}
    foreach ($line in ($timeline | Sort-Object)) {
        $stamp,$stage,$key = $line.Split(' ')
        if ($stage -eq 'playing') {
            if ($playing) { throw "$key overlaps $playing" }
            $playing = $key
            $now = [DateTimeOffset]::Parse($stamp)
            if ($last[$key] -and ($now - $last[$key]).TotalSeconds -lt 6.9) { throw 'Catch-up burst' }
            $last[$key] = $now
            $line
        } elseif ($stage -eq 'completed') {
            if ($playing -ne $key) { throw 'Unmatched completion' }
            $playing = $null
        }
    }
    'PASS: each of three workers completed twice, no overlap or catch-up burst'
} finally {
    foreach ($key in $workers.Keys) { $null = & $scriptFile Stop -ThreadId $key }
    if ($held) { $gate.ReleaseMutex() }
    $gate.Dispose()
    $env:CODEX_VOICE_TRACE = $oldTrace
    foreach ($worker in $workers.Values) {
        if (!$worker.WaitForExit(5000)) { throw 'Test worker did not stop' }
        $worker.Dispose()
    }
    if (Test-Path -LiteralPath $root) {
        Get-ChildItem -LiteralPath $root -File | ForEach-Object { Remove-Item -LiteralPath $_.FullName }
        Remove-Item -LiteralPath $root
    }
}
