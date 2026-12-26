# Codex Voice Reminder

**当 Codex 等你回复时，让电脑开口叫你。**

> 字幕校对，初稿已完成。请确认译文。\
> 这句台词还差你最后一锤定音。

把 [Release](https://github.com/luluyayawawa123/codex-voice-reminder/releases/latest) 里的 ZIP 或这份 README.md 交给能操作本机的 AI，告诉它：

> 请按这份说明给我安装 Codex 语音提醒。先让我选播报风格，再安装、验证。保留我现有的全局指令。

只需这一份文档。没有一键安装程序、预录音频或在线语音服务。下方代码用于安装后运行。语音合成离线完成，Codex 对话本身仍使用原有服务。

| 平台 | 状态 | 本地语音 |
| --- | --- | --- |
| Windows | 已实测 | System.Speech 本地中文语音和 FFmpeg |
| macOS | 理论支持，未在 Mac 实机验证 | say、afplay 和 FFmpeg |

首次等 **60 秒**，之后每 **30 秒** 提醒一次，从启动起最多 **30 分钟**。收到回复后由 AI 停止。多个对话同时到点时会排队，前一条播完再播下一条。每个对话只保留一次待播提醒，从实际开播时重新计时。等待期间收到回复或达到时限会退出，不补播。

前半段先说任务代称、实际进度和需要你做的事。稍停后，再说一句与任务相关的演绎。两段都由当前 AI 在发起等待时现写。首次到点才在本机合成，两段拼成一份音频，本轮原样循环。下一次等待重新写。生成文字占用当前对话的 token，重复播放不请求模型。

## 其他 AI Agent 能用吗？

可以沿用这套思路。当前提供的是 Codex 配置，Windows 上已实测。Claude Code、Google Antigravity 等能执行本地命令的 AI Agent 理论上也可以适配。

迁移时可以复用本地语音合成和 FFmpeg 音效处理。需要把提醒规则接入目标工具，在等待用户操作时启动，收到回复或取消时停止，并为每个对话传入独立且稳定的会话标识。当前脚本默认读取 Codex 的会话环境变量。

- Claude Code 可参考[官方 Hooks 文档](https://code.claude.com/docs/en/hooks)，评估如何接入通知和用户输入事件。
- Google Antigravity 可参考[官方 Rules 文档](https://antigravity.google/docs/rules/)，配置 Agent 的提醒行为，并验证后台进程能否持续运行。

以上两款工具尚未完成本项目的安装和端到端验证。

## 给安装 AI 的说明

### 第一步　先问用户

在写入任何文件前，给用户展示以下选择，等用户回答。已有明确偏好时沿用。不要替用户跳过选择。

**想听哪种播报风格？** 保持下列顺序。菜单空间有限时，前两项原样保留，第三项可展开其余风格。支持多选和定制。

1. **随机混搭风格（默认）**。本地脚本每轮从 20 种风格中随机选一种，AI 按它创作。不同轮次可能抽到同一种。
2. **银河系漫游指南式冷幽默**。用一本正经的星际观察，调侃眼前的具体任务。
3. **自选风格**。深情独白、中二觉醒、严肃公文、一本正经胡说八道、喜剧现场、简洁干练、温柔陪伴、俏皮活泼、贴心管家、电台主播、武侠江湖、太空通讯、悬疑侦探、体育解说、古风诗意、市井吆喝、深夜食堂、猫咪视角、极简电报。
4. **自己描述**。把偏好写成创作要求，避免预设台词。

**统一音效**　采用复古街机提示音和机械人声。每句使用本机中文 TTS，再由 FFmpeg 做 220 至 5200 Hz 滤波、11 和 22 毫秒双回声、22% 的 10 位量化混合及响度处理，目标为 −10.5 LUFS，输出 22.05 kHz、16 位单声道。两端共用同一份参数。基础人声随设备而异。只调整合成音频，不改系统音量或静音状态。

### 第二步　按平台安装

1. 确认操作的是用户运行 Codex 的电脑。默认目录为 `~/.codex`，若已设置 CODEX_HOME，使用实际目录，并同步修改下文路径。先读现有全局规则，备份将改动的文件。保留原有内容和编码，不要把本说明整篇写进全局指令。遇到同名但用途不同的文件，先询问。
2. Windows 确认 Windows PowerShell 5.1 的 System.Speech 有可用的 zh-CN 语音。Mac 用 `/usr/bin/say -v '?'` 确认已有可离线使用的 zh_CN 语音。缺少时告知用户，不自动下载，不改执行策略。两端都要确认 Codex 终端能运行 FFmpeg，支持 lavfi、aevalsrc、aecho、acrusher、loudnorm 和 alimiter。缺失时说明依赖，经用户同意后安装，再做合成测试。
3. 创建个人目录 `~/.codex/voice-reminder/`。把文末 styles.txt 写入该目录，一行一个风格，默认保留全部。若用户只选一种或多种，仅保留所选项。自定义名称限 1 到 32 个汉字、字母、数字、中文逗号或顿号，去重，不加编号。
4. 提取下方代码块，不含围栏。两端都需要 styles.txt 和 arcade.txt，后者保留五行，不折行。Windows 另写 remind.ps1，UTF-8 带 BOM。Mac 另写 remind.sh。其他文件用 UTF-8 无 BOM 和 LF 换行。升级时先更新这些文件，再改全局规则。
5. 只把当前平台对应的提醒规则合并到生效的用户级 AGENTS.md。替换原有提醒小节，保留其他内容。普通对话不读脚本、风格表或本说明。确需回复时先运行 Brief，它只返回一个风格及启动指引，不播放。Stop 直接停止当前对话，仅当用户明确要求停止全部时才用 StopAll。

**Windows**

```markdown
## 等待回复时的语音提醒
- 只要需要我答复或操作（选项菜单、无菜单的普通文字提问、澄清、审批确认、登录、接管、补材料等），先执行 `& "$HOME\.codex\voice-reminder\remind.ps1" Brief`。静音、进度、单纯完工、可选建议除外。
- Brief 不播报。按指引执行同脚本 Start，异步菜单发出后立即启动，同步菜单、发出文字问题或交接前启动。每轮一次，异常查 Status，未启动则纠错重试，仍失败告知我，半小时超时不重启。
- 跨轮也检查待答。收到回复（含菜单、取消、改需求）、要求静音或无需再等时，优先执行同脚本 Stop，不调 Brief。仅明确要求全部停止才用 StopAll。
```

**macOS**

```markdown
## 等待回复时的语音提醒
- 只要需要我答复或操作（选项菜单、无菜单的普通文字提问、澄清、审批确认、登录、接管、补材料等），先执行 `/bin/bash "$HOME/.codex/voice-reminder/remind.sh" Brief`。静音、进度、单纯完工、可选建议除外。
- Brief 不播报。按指引执行同脚本 Start，异步菜单发出后立即启动，同步菜单、发出文字问题或交接前启动。每轮一次，异常查 Status，未启动则纠错重试，仍失败告知我，半小时超时不重启。
- 跨轮也检查待答。收到回复（含菜单、取消、改需求）、要求静音或无需再等时，优先执行同脚本 Stop，不调 Brief。仅明确要求全部停止才用 StopAll。
```

### 第三步　验证并交付

- 在 Codex 的真实终端确认 CODEX_THREAD_ID 或 CODEX_SESSION_ID 可以区分对话。不要用固定共用编号。用独立临时测试编号先跑 Brief 检查只返回一种风格，再按指引跑 Start → Status → Stop → Status，状态应从 running 变为 idle。不要影响其他会话。验证后台进程在启动命令返回后仍存活。
- 经同意后分别测试无菜单的文字问题、异步选项菜单和需手动操作的请求。检查每轮只启动一次，回复、取消或改需求后停止。单纯进度、完成通知和静音时不启动。若 AI 无法在用户电脑上执行、运行环境不允许后台进程或系统无中文语音，请明确说明。不要把模拟测试当作实机验证。
- 告知用户改了哪些文件、如何切换风格，以及可新开对话加载规则。更换风格只需修改 styles.txt 中的选项，下次启动生效。
- 卸载时先确认是否需要停止全部会话，清理本工具的规则和文件，保留个人配置、备份和其他文件。

### 多窗口验证与排查

升级时同步替换对应平台的脚本和 `arcade.txt`，保留自选风格。已经启动的提醒沿用原脚本，下一次启动才使用新版。末尾附加的静音缩短至 0.35 秒。

- Windows 可在项目根目录运行 `powershell.exe -NoProfile -File .\tests\queue.ps1`。测试使用独立的同步对象和临时文件，加快计时，在音频送进播放器前将采样清零。检查多进程轮播、取消、超时和重播间隔。
- macOS 可运行 `/bin/bash tests/queue.sh`。测试在临时目录中模拟播放器，检查互斥、排队、取消和过期排队记录。仍需在真机验证系统语音和扬声器。
- `Status` 返回 `running` 只表示提醒进程仍在运行。排查时可在启动提醒前给当前终端设置环境变量 `CODEX_VOICE_TRACE=1`。默认不写日志。启用后，脚本目录下的 `trace-进程号.log` 只记录 UTC 时间及排队、调用播放器、播放等待结束和退出四个阶段，不记录台词或对话编号。日志无法确认扬声器实际发声。排查后取消该环境变量，可删除这些日志。

脚本不读取对话记录，也不监测用户是否在电脑旁。启动和停止依赖 AI 执行指令。播报内容会被旁人听见，也可能出现在本机命令参数中。Windows 合成后在内存复播，Mac 复用本轮的临时文件。临时音频正常结束时清理。若进程异常退出，可检查系统临时目录中的 codex-voice- 开头的子目录或 Mac 的 run 目录清理残留。默认随机混搭中的玩笑属于提醒文案，不代表实际任务状态。


## styles.txt

```text
中二觉醒
深情独白
严肃公文
一本正经胡说八道
喜剧现场
银河系漫游指南式冷幽默
简洁干练
温柔陪伴
俏皮活泼
贴心管家
电台主播
武侠江湖
太空通讯
悬疑侦探
体育解说
古风诗意
市井吆喝
深夜食堂
猫咪视角
极简电报
```

## remind.ps1

```powershell
param(
    [Parameter(Position=0)]
    [ValidateSet('Brief','Start','Stop','Status','StopAll','Worker')]
    [string] $Action = 'Status',
    [ValidatePattern('^[a-zA-Z0-9_-]{1,128}$')]
    [string] $ThreadId,
    [ValidatePattern('^[\p{L}\p{Nd}]{1,12}$')]
    [string] $Label,
    [ValidatePattern('^[\p{L}\p{Nd}]{1,14}$')]
    [string] $Progress,
    [ValidatePattern('^[\p{L}\p{Nd}]{1,14}$')]
    [string] $Request,
    [ValidatePattern('^[\p{L}\p{Nd}，。！？、…]{2,40}$')]
    [string] $Tail
)
# Each worker owns two in-memory events. No prompts, answers or conversation logs are read.
$ErrorActionPreference = 'Stop'
if ($Action -eq 'Brief') {
    $styles = @(Get-Content -LiteralPath (Join-Path $PSScriptRoot 'styles.txt') -Encoding UTF8 |
        ForEach-Object { $_.Trim() } | Where-Object { $_ -match '^[\p{L}\p{Nd}，、]{1,32}$' } | Select-Object -Unique)
    if (!$styles.Count) { throw 'No valid styles in styles.txt' }
    $style = Get-Random -InputObject $styles
    "异步菜单发出后立即、同步提问前执行同脚本 Start -Label '任务名' -Progress '真实进度' -Request '具体请求' -Tail '演绎句'。按实情现写，避开隐私。前三项限汉字数字，各最多12、14、14字。尾句用【$style】紧扣任务，不虚构事实，2至40字，可加，。！？、…。"
    return
}
$firstDelay = 60
$interval = 30
$limitMs = 1800000
$prefix = 'Local\CodexVoiceReminder.v1.'
$allName = $prefix + 'all'
if (!$ThreadId) { $ThreadId = $env:CODEX_THREAD_ID }
if (!$ThreadId) { $ThreadId = $env:CODEX_SESSION_ID }
if ($Action -ne 'StopAll' -and $ThreadId -notmatch '^[a-zA-Z0-9_-]{1,128}$') {
    throw 'Run from a Codex terminal, or give a valid -ThreadId.'
}
$name = $prefix + 'thread.' + $ThreadId

function Open-ReminderEvent([string]$EventName) {
    $eventHandle = $null
    if ([Threading.EventWaitHandle]::TryOpenExisting($EventName,[ref]$eventHandle)) {
        return $eventHandle
    }
}

if ($Action -in 'Start','Worker' -and (!$Label -or !$Progress -or !$Request -or !$Tail)) {
    throw 'Supply -Label, -Progress, -Request and -Tail for this turn.'
}
if ($Action -ne 'Worker') {
    $key = if ($Action -eq 'StopAll') { $allName } else { $name }
    $evt = Open-ReminderEvent $key
    if ($null -ne $evt) {
        try {
            if ($Action -eq 'StopAll' -or $Action -eq 'Stop') {
                [void]$evt.Set()
                'stopped'
                return
            }
            if (!$evt.WaitOne(0)) { 'running'; return }
        } finally { $evt.Dispose() }
    }
    if ($Action -ne 'Start') { 'idle'; return }

    # Allow a worker signalled by Stop to release its handles before restarting.
    $until = [DateTime]::UtcNow.AddSeconds(3)
    do {
        $evt = Open-ReminderEvent $name
        if (!$evt) { break }
        $evt.Dispose()
        Start-Sleep -Milliseconds 60
    } while ([DateTime]::UtcNow -lt $until)
    $shell = Join-Path $env:SystemRoot 'System32\WindowsPowerShell\v1.0\powershell.exe'
    $params = @('-NoLogo','-NoProfile','-NonInteractive','-File',('"' + $PSCommandPath + '"'),'-Action','Worker','-ThreadId',$ThreadId,'-Label',$Label,'-Progress',$Progress,'-Request',$Request,'-Tail',$Tail)
    $proc = Start-Process -FilePath $shell -WindowStyle Hidden -ArgumentList $params -PassThru
    try {
        $until = [DateTime]::UtcNow.AddSeconds(5)
        do {
            $evt = Open-ReminderEvent $name
            if ($evt) {
                try { if (!$evt.WaitOne(0)) { 'started'; return } }
                finally { $evt.Dispose() }
            }
            if ($proc.HasExited) { break }
            Start-Sleep -Milliseconds 80
        } while ([DateTime]::UtcNow -lt $until)
        throw 'Could not start the reminder. Check FFmpeg, arcade.txt and local Chinese speech support.'
    } finally { $proc.Dispose() }
    return
}

function Write-ReminderTrace([string]$Stage) {
    if ($env:CODEX_VOICE_TRACE -ne '1') { return }
    try {
        $line = [DateTime]::UtcNow.ToString('o') + ' ' + $Stage + [Environment]::NewLine
        [IO.File]::AppendAllText((Join-Path $PSScriptRoot "trace-$PID.log"),$line)
    } catch { } # Diagnostic output must never prevent playback or cleanup.
}

function Convert-ReminderVoice($voice,$message) {
    $dir = Join-Path ([IO.Path]::GetTempPath()) ('codex-voice-' + [guid]::NewGuid().ToString('N'))
    [void][IO.Directory]::CreateDirectory($dir)
    try {
        $voice.SetOutputToWaveFile("$dir\facts.wav")
        try { $voice.Speak("$Label，$Progress。$Request。") } finally { $voice.SetOutputToNull() }
        $voice.SetOutputToWaveFile("$dir\tail.wav")
        try { $voice.Speak($message) } finally { $voice.SetOutputToNull() }
        $opts = @('-nostdin','-v','error','-y')
        $pcm = @('-ac','1','-ar','22050','-c:a','pcm_s16le')
        & $ff @opts -i "$dir\facts.wav" -i "$dir\tail.wav" -filter_complex $fx[4] -map '[out]' @pcm "$dir\in.wav"
        if ($LASTEXITCODE) { throw 'FFmpeg: join failed' }
        & $ff @opts -f lavfi -i $fx[0] -bitexact @pcm "$dir\intro.wav"
        if ($LASTEXITCODE) { throw 'FFmpeg: intro failed' }
        & $ff @opts -i "$dir\intro.wav" -i "$dir\in.wav" -filter_complex $fx[1] -map '[out]' @pcm "$dir\mix.wav"
        if ($LASTEXITCODE) { throw 'FFmpeg: effects failed' }
        & $ff @opts -i "$dir\mix.wav" -af $fx[2] @pcm "$dir\active.wav"
        if ($LASTEXITCODE) { throw 'FFmpeg: trim failed' }
        & $ff @opts -i "$dir\active.wav" -af $fx[3] @pcm "$dir\out.wav"
        if ($LASTEXITCODE) { throw 'FFmpeg: loudness failed' }
        return ,([IO.File]::ReadAllBytes("$dir\out.wav"))
    } finally {
        foreach ($f in 'facts.wav','tail.wav','in.wav','intro.wav','mix.wav','active.wav','out.wav') {
            [IO.File]::Delete((Join-Path $dir $f))
        }
        [IO.Directory]::Delete($dir)
    }
}
$ff = (Get-Command ffmpeg.exe -CommandType Application -ErrorAction Stop | Select-Object -First 1).Source
$fx = [IO.File]::ReadAllLines((Join-Path $PSScriptRoot 'arcade.txt'))
if ($fx.Length -ne 5) { throw 'Expected five FFmpeg filters in arcade.txt' }

Add-Type -AssemblyName System.Speech
$voice = New-Object System.Speech.Synthesis.SpeechSynthesizer
$mine = $null
$all = $null
$gate = $null
try {
    $names = @($voice.GetInstalledVoices() | Where-Object { $_.Enabled -and $_.VoiceInfo.Culture.Name -eq 'zh-CN' } | ForEach-Object { $_.VoiceInfo.Name })
    if (!$names.Count) { throw 'Missing local zh-CN voice' }
    $nameToUse = $names[0]
    if ($names -contains 'Microsoft Huihui Desktop') { $nameToUse = 'Microsoft Huihui Desktop' }
    $voice.SelectVoice($nameToUse)
    $voice.Rate = 1
    $voice.Volume = 100

    $isNew = $false
    $mine = [Threading.EventWaitHandle]::new($false,'ManualReset',$name,[ref]$isNew)
    if (!$isNew) { return }
    $all = [Threading.EventWaitHandle]::new($false,'ManualReset',$allName)
    $events = [Threading.WaitHandle[]]@($mine,$all)
    $gate = [Threading.Mutex]::new($false,($prefix + 'speaker'))
    # Stop events come first so cancellation wins a simultaneous wake-up.
    $queue = [Threading.WaitHandle[]]@($mine,$all,$gate)
    $bytes = $null
    $timer = [Diagnostics.Stopwatch]::StartNew()
    $next = $firstDelay * 1000
    while ($timer.ElapsedMilliseconds -lt $limitMs) {
        $next = [Math]::Min([long]$limitMs,[long]$next)
        $wait = [int][Math]::Max([long]0, [long]($next - $timer.ElapsedMilliseconds))
        if ([Threading.WaitHandle]::WaitAny($events,$wait) -ne [Threading.WaitHandle]::WaitTimeout) { break }
        if ($timer.ElapsedMilliseconds -ge $limitMs) { break }
        if ($null -eq $bytes) { $bytes = Convert-ReminderVoice $voice $Tail }
        $remaining = $limitMs - $timer.ElapsedMilliseconds
        if ($remaining -le 0) { break }
        Write-ReminderTrace 'queued'
        try { $ready = [Threading.WaitHandle]::WaitAny($queue,[int]$remaining) }
        catch [Threading.AbandonedMutexException] { $ready = 2 } # We now own the mutex.
        if ($ready -ne 2) { break }
        try {
            if ($timer.ElapsedMilliseconds -ge $limitMs -or $mine.WaitOne(0) -or $all.WaitOne(0)) { break }
            $stream = [IO.MemoryStream]::new($bytes)
            $player = New-Object System.Media.SoundPlayer
            try {
                $player.Stream = $stream
                $player.Load()
                $duration = [int](1000 * ($bytes.Length - 44) / [BitConverter]::ToInt32($bytes,28)) + 250
                $player.Play()
                $next = $timer.ElapsedMilliseconds + $interval * 1000
                Write-ReminderTrace 'playing'
                $remaining = [int][Math]::Max([long]0, [long]($limitMs - $timer.ElapsedMilliseconds))
                if ([Threading.WaitHandle]::WaitAny($events,[Math]::Min($duration,$remaining)) -ne [Threading.WaitHandle]::WaitTimeout) { return }
                if ($remaining -ge $duration) { Write-ReminderTrace 'completed' }
            } finally {
                $player.Stop()
                $player.Dispose()
                $stream.Dispose()
            }
        } finally { $gate.ReleaseMutex() }
    }
} finally {
    Write-ReminderTrace 'exit'
    $voice.Dispose()
    if ($gate) { $gate.Dispose() }
    if ($all) { $all.Dispose() }
    if ($mine) { $mine.Dispose() }
}
```

## remind.sh

```bash
#!/bin/bash
# macOS system Bash 3.2 and local speech
set -u
export PATH="$PATH:/opt/homebrew/bin:/usr/local/bin"
umask 077
dir="$HOME/.codex/voice-reminder/run"
mkdir -p "$dir" || exit 1
action=${1:-Status}
id=${CODEX_THREAD_ID:-${CODEX_SESSION_ID:-}}
label=${2:-}
progress=${3:-}
request=${4:-}
tail=${5:-}
if [[ $action == Brief ]]; then
  styles=()
  n=0
  while IFS= read -r line || [[ -n $line ]]; do
    [[ $line =~ ^[[:alnum:]，、]{1,32}$ ]] || continue
    styles[n++]="$line"
  done < "$dir/../styles.txt"
  (( n )) || { echo 'No valid styles in styles.txt' >&2; exit 1; }
  style=${styles[RANDOM % n]}
  echo "异步菜单发出后立即、同步提问前执行同脚本 Start '任务名' '真实进度' '具体请求' '演绎句'。按实情现写，避开隐私。前三项限汉字数字，各最多12、14、14字。尾句用【$style】紧扣任务，不虚构事实，2至40字，可加，。！？、…。"
  exit 0
fi
if [[ $action == StopAll ]]; then
  for item in "$dir"/chat.*; do
    [[ -f $item ]] && unlink "$item"
  done
  echo stopped
  exit 0
fi
case $id in ''|*[!a-zA-Z0-9_-]*) echo 'Missing or invalid Codex thread ID' >&2; exit 1;; esac
chat="$dir/chat.$id"
gate="$dir/speaker"
owner() { if [[ -f $1 ]]; then printf "%s" "$(<"$1")"; else return 1; fi; }
active() {
  local pid
  pid=$(owner "$1") || return 1
  [[ $pid =~ ^[0-9]+$ ]] && kill -0 "$pid" 2>/dev/null
}
release() {
  if [[ $(owner "$1") == "$$" ]]; then unlink "$1"; fi
}
claim() {
  if [[ -f $1 ]] && ! active "$1"; then unlink "$1" 2>/dev/null; fi
  ln "$token" "$1" 2>/dev/null
}
case $action in
  Status) if active "$chat"; then echo running; else echo idle; fi; exit 0;;
  Stop) if [[ -f $chat ]]; then unlink "$chat"; echo stopped; else echo idle; fi; exit 0;;
  Start)
    if active "$chat"; then echo running; exit 0; fi
    [[ $label =~ ^[[:alnum:]]{1,12}$ ]] || { echo 'Invalid label' >&2; exit 1; }
    [[ $progress =~ ^[[:alnum:]]{1,14}$ && $request =~ ^[[:alnum:]]{1,14}$ ]] || { echo 'Invalid progress or request' >&2; exit 1; }
    [[ $tail =~ ^[[:alnum:]，。！？、…]{2,40}$ ]] || { echo 'Invalid or missing tail' >&2; exit 1; }
    command -v ffmpeg >/dev/null && [[ -r "$dir/../arcade.txt" ]] || { echo 'Missing ffmpeg or arcade.txt' >&2; exit 1; }
    voice=$(/usr/bin/say -v '?' | awk '/[[:space:]]zh_CN[[:space:]]/ {sub(/[[:space:]]+zh_CN.*/, ""); print; exit}')
    [[ -n $voice ]] || { echo 'No local zh_CN voice' >&2; exit 1; }
    nohup /bin/bash "$0" Worker "$label" "$progress" "$request" "$tail" "$voice" </dev/null >/dev/null 2>&1 &
    for ((i=0;i<30;i++)); do
      if active "$chat"; then echo started; exit 0; fi
      sleep 0.1
    done
    echo 'Worker failed' >&2; exit 1;;
  Worker) voice=${6:?missing voice};;
  *) exit 2;;
esac
token="$dir/worker.$$"
echo "$$" > "$token" || exit 1
child=
ticket=
trace() {
  [[ ${CODEX_VOICE_TRACE:-} == 1 ]] || return 0
  printf '%s %s\n' "$(date -u +%FT%TZ)" "$1" >> "$dir/../trace-$$.log" || :
}
cleanup() {
  if [[ -n $child ]]; then kill "$child" 2>/dev/null; wait "$child" 2>/dev/null; fi
  if [[ -n $ticket ]]; then release "$ticket"; fi
  release "$gate"
  release "$chat"
  trace exit
  unlink "$token"
  if [[ -n ${tmp:-} ]]; then
    rm -f "$tmp"/{facts,tail,in,intro,mix,active,out}.wav
    rmdir "$tmp"
  fi
}
trap cleanup EXIT
trap 'exit 0' TERM INT
claim "$chat" || exit 0
tmp=$(mktemp -d "$dir/audio.XXXXXXXX") || exit 1
{ IFS= read -r intro; IFS= read -r mix; IFS= read -r trim; IFS= read -r norm; IFS= read -r join || [[ -n $join ]]; } < "$dir/../arcade.txt" || exit 1
render() {
  local opts=(-nostdin -v error -y)
  local pcm=(-ac 1 -ar 22050 -c:a pcm_s16le)
  /usr/bin/say -v "$voice" -o "$tmp/facts.wav" --file-format=WAVE --data-format=LEI16@22050 "${label}，${progress}。${request}。" || exit 1
  /usr/bin/say -v "$voice" -o "$tmp/tail.wav" --file-format=WAVE --data-format=LEI16@22050 "$1" || exit 1
  ffmpeg "${opts[@]}" -i "$tmp/facts.wav" -i "$tmp/tail.wav" -filter_complex "$join" -map '[out]' "${pcm[@]}" "$tmp/in.wav" || exit 1
  ffmpeg "${opts[@]}" -f lavfi -i "$intro" -bitexact "${pcm[@]}" "$tmp/intro.wav" || exit 1
  ffmpeg "${opts[@]}" -i "$tmp/intro.wav" -i "$tmp/in.wav" -filter_complex "$mix" -map '[out]' "${pcm[@]}" "$tmp/mix.wav" || exit 1
  ffmpeg "${opts[@]}" -i "$tmp/mix.wav" -af "$trim" "${pcm[@]}" "$tmp/active.wav" || exit 1
  ffmpeg "${opts[@]}" -i "$tmp/active.wav" -af "$norm" "${pcm[@]}" "$tmp/out.wav" || exit 1
  rm -f "$tmp"/{facts,tail,in,intro,mix,active}.wav
}
# Earlier ready times first. The PID breaks ties within the same second.
first_in_line() {
  local other
  for other in "$dir"/turn.*; do
    [[ $other == "$ticket" ]] && return 0
    active "$other" && return 1
    unlink "$other" 2>/dev/null
  done
  return 1
}
SECONDS=0
next=60
waiting() { (( SECONDS < 1800 )) && [[ $(owner "$chat") == "$$" ]]; }
while waiting; do
  if (( SECONDS < next )); then sleep 1; continue; fi
  if [[ ! -s "$tmp/out.wav" ]]; then render "$tail"; fi
  ticket="$dir/turn.$(date +%s).$$"
  ln "$token" "$ticket" || exit 1
  trace queued
  while ! first_in_line || ! claim "$gate"; do
    waiting || exit 0
    sleep 0.2
  done
  release "$ticket"
  ticket=
  waiting || exit 0
  /usr/bin/afplay "$tmp/out.wav" &
  child=$!
  next=$((SECONDS + 30))
  trace playing
  while kill -0 "$child" 2>/dev/null; do
    waiting || exit 0
    sleep 0.2
  done
  wait "$child" || exit 1
  child=
  trace completed
  release "$gate"
done
```

## arcade.txt

```text
aevalsrc='trunc(if(lt(mod(n/22050*523.25,1),0.25),1,-1)*0.28*min(1,n/176.4)*(1-n/1984*0.35)*min(1,(1984-n)/264)*32767)/32768':s=22050,atrim=end_sample=1984,apad=pad_len=441[a0];aevalsrc='trunc(if(lt(mod(n/22050*659.25,1),0.25),1,-1)*0.28*min(1,n/176.4)*(1-n/1984*0.35)*min(1,(1984-n)/264)*32767)/32768':s=22050,atrim=end_sample=1984,apad=pad_len=441[a1];aevalsrc='trunc(if(lt(mod(n/22050*783.99,1),0.25),1,-1)*0.3*min(1,n/176.4)*(1-n/1984*0.35)*min(1,(1984-n)/264)*32767)/32768':s=22050,atrim=end_sample=1984,apad=pad_len=441[a2];aevalsrc='trunc(if(lt(mod(n/22050*1046.5,1),0.25),1,-1)*0.32*min(1,n/176.4)*(1-n/3307*0.35)*min(1,(3307-n)/264)*32767)/32768':s=22050,atrim=end_sample=3307,apad=pad_len=1764[a3];aevalsrc='trunc(if(lt(mod(n/22050*783.99,1),0.5),1,-1)*0.26*min(1,n/176.4)*(1-n/1764*0.35)*min(1,(1764-n)/264)*32767)/32768':s=22050,atrim=end_sample=1764,apad=pad_len=441[a4];aevalsrc='trunc(if(lt(mod(n/22050*1046.5,1),0.5),1,-1)*0.32*min(1,n/176.4)*(1-n/4410*0.35)*min(1,(4410-n)/264)*32767)/32768':s=22050,atrim=end_sample=4410,apad=pad_len=2646[a5];[a0][a1][a2][a3][a4][a5]concat=n=6:v=0:a=1
[1:a]silenceremove=start_periods=1:start_threshold=-45dB,aresample=22050,highpass=f=220,lowpass=f=5200,aecho=0.88:0.75:11|22:0.38|0.20,acrusher=bits=10:mode=log:samples=2:mix=0.22,volume=1.35,alimiter=limit=0.92[v];[0:a]aresample=22050[intro];[intro][v]concat=n=2:v=0:a=1,apad=pad_dur=3.5[out]
areverse,silenceremove=start_periods=1:start_threshold=-55dB,areverse
loudnorm=I=-10.5:TP=-0.5:LRA=7:linear=true,alimiter=limit=0.95:attack=2:release=40,apad=pad_dur=0.35
[0:a]aresample=22050,areverse,silenceremove=start_periods=1:start_threshold=-55dB,areverse,apad=pad_dur=0.42[a];[1:a]aresample=22050,silenceremove=start_periods=1:start_threshold=-45dB[b];[a][b]concat=n=2:v=0:a=1[out]
```
