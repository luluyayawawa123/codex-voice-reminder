# Codex Voice Reminder

**当 Codex 等你回复时，让电脑开口叫你。**

> 字幕校对，初稿已完成。请确认译文。\
> 宇宙还在膨胀，我还在原地等你。

把 [Release](https://github.com/luluyayawawa123/codex-voice-reminder/releases/latest) 里的 ZIP 或这份 README.md 交给能操作本机的 AI，告诉它：

> 请按这份说明给我安装 Codex 语音提醒。先让我选播报风格，再安装、验证。保留我现有的全局指令。

只需这一份文档。没有一键安装程序、预录音频或在线语音服务。下方代码用于安装后运行。语音合成离线完成，Codex 对话本身仍使用原有服务。

| 平台 | 状态 | 本地语音 |
| --- | --- | --- |
| Windows | 已实测 | System.Speech 本地中文语音和 FFmpeg |
| macOS | 理论支持，未在 Mac 实机验证 | say、afplay 和 FFmpeg |

首次等 **60 秒**，之后每 **30 秒** 提醒一次，从启动起最多 **30 分钟**。收到回复后由 AI 停止。多个对话分别计时，撞在一起时只播放一条。前半段先说任务代称、实际进度和需要你做的事。稍停后，再用一句随机台词收尾。两段分别合成，只有后半段随机变化。同一轮等待中用完所选台词才重新洗牌。

## 给安装 AI 的说明

### 第一步　先问用户

在写入任何文件前，给用户展示以下选择，等用户回答。已有明确偏好时沿用。不要替用户跳过选择。

**想听哪种播报风格？** 保持下列顺序。菜单空间有限时，前两项原样保留，第三项可展开其余风格。支持多选和定制。

1. **随机混搭风格（默认）**。每次从全部 20 类、124 句中抽取，可能刚念完公文，下一句就开始拯救宇宙。
2. **银河系漫游指南式冷幽默**。24 句原创太空冷笑话。比如“我问过一颗行星，它只会绕圈子。”
3. **自选风格**。深情独白、中二觉醒、严肃公文、一本正经胡说八道、喜剧现场、简洁干练、温柔陪伴、俏皮活泼、贴心管家、电台主播、武侠江湖、太空通讯、悬疑侦探、体育解说、古风诗意、市井吆喝、深夜食堂、猫咪视角、极简电报。
4. **自己描述**。根据偏好编写一组简短原创台词，展示样例后再保存。

**统一音效**　采用复古街机提示音和机械人声。每句使用本机中文 TTS，再由 FFmpeg 做 220 至 5200 Hz 滤波、11 和 22 毫秒双回声、22% 的 10 位量化混合及响度处理，目标为 −10.5 LUFS，输出 22.05 kHz、16 位单声道。两端共用同一份参数。基础人声随设备而异。只调整合成音频，不改系统音量或静音状态。

### 第二步　按平台安装

1. 确认操作的是用户运行 Codex 的电脑。默认目录为 `~/.codex`，若已设置 CODEX_HOME，使用实际目录，并同步修改下文路径。先读现有全局规则，备份将改动的文件。保留原有内容和编码，不要把本说明整篇写进全局指令。遇到同名但用途不同的文件，先询问。
2. Windows 确认 Windows PowerShell 5.1 的 System.Speech 有可用的 zh-CN 语音。Mac 用 `/usr/bin/say -v '?'` 确认已有可离线使用的 zh_CN 语音。缺少时告知用户，不自动下载，不改执行策略。两端都要确认 Codex 终端能运行 FFmpeg，支持 lavfi、aevalsrc、aecho、acrusher、loudnorm 和 alimiter。缺失时说明依赖，经用户同意后安装，再做合成测试。
3. 创建个人目录 `~/.codex/voice-reminder/`。从“台词库”按行读取，以第一个竖线分隔类别和台词。默认保留所有类别，单选或多选只保留对应类别。将去掉类别前缀的台词去重后写到 `phrases.txt`，一行一句，UTF-8 无 BOM，LF 换行。每句只写收尾台词，2 到 32 字，不含任务占位符、虚构进度或私人内容。升级时沿用用户选择的风格，改用新版尾句。
4. 从文末按文件名提取代码块正文，不含围栏。两端都写 `arcade.txt`，保留五行，不折行，UTF-8 无 BOM，LF 换行。Windows 另写 `remind.ps1`，UTF-8 **带 BOM**。Mac 另写 `remind.sh`，UTF-8 **无 BOM**，LF 换行。Mac 可将脚本中自动选取的 voice 改成用户确认过的本地声音名称。无需管理员权限。
5. 将下面的规则合并进生效的用户级 AGENTS.md，更新时替换原有语音提醒小节，避免重复。把 START、STOP、STOPALL 换成本平台实际命令。不要同时放两套命令。

| 操作 | Windows PowerShell | macOS |
| --- | --- | --- |
| START | `& "$HOME\.codex\voice-reminder\remind.ps1" Start -Label '字幕校对' -Progress '初稿已完成' -Request '请确认译文'` | `/bin/bash "$HOME/.codex/voice-reminder/remind.sh" Start '字幕校对' '初稿已完成' '请确认译文'` |
| STOP | `& "$HOME\.codex\voice-reminder\remind.ps1" Stop` | `/bin/bash "$HOME/.codex/voice-reminder/remind.sh" Stop` |
| STOPALL | `& "$HOME\.codex\voice-reminder\remind.ps1" StopAll` | `/bin/bash "$HOME/.codex/voice-reminder/remind.sh" StopAll` |

```markdown
## 等待我回复时的语音提醒

- 仅在确实需要我回答问题、做选择、确认或手动操作时，执行 START。三个参数都要替换。依次为能区分窗口的任务代称、真实进度、我需要做的具体操作。只用汉字或数字，任务名建议 2 到 8 字，最多 12 字，后两项各最多 14 字。没有完成就不说完成，只陈述事实，随机收尾交给脚本。不要包含人名、隐私、完整标题、路径或原问题。敏感场景用“当前对话”。
- 异步菜单发出后立即启动，同步提问前启动。每次等待只启动一次。60 秒首播，此后每 30 秒一次，启动满 30 分钟自动结束，同一问题超时后不重新启动。
- 收到回复（含取消、改需求）时，若本对话有待答问题，先执行 STOP。跨轮次也检查上轮是否待答。问题自行解决或等待结束时立即停止。
- 各对话独立，仅在我明确要求停止全部提醒时执行 STOPALL。普通进度、完成通知、可选建议和要求静音时不提醒。只使用离线本机语音。
```

### 第三步　验证并交付

- 在 Codex 的真实终端确认 CODEX_THREAD_ID 或 CODEX_SESSION_ID 可以区分对话。不要用固定共用编号。用独立临时测试编号跑 Start → Status → Stop → Status，状态应从 running 变为 idle。不要影响其他会话。验证后台进程在启动命令返回后仍存活。
- 经同意后用真实问题测试，等待首播，再回复检查停止。若 AI 无法在用户电脑上执行、运行环境不允许后台进程或系统无中文语音，请明确说明。不要把模拟测试当作实机验证。
- 告知用户改了哪些文件、如何切换风格，以及可新开对话加载规则。更换风格只需重写 phrases.txt，下次启动生效。
- 卸载时先确认是否需要停止全部会话，清理本工具的规则和文件，保留个人配置、备份和其他文件。

脚本不读取对话记录，也不监测用户是否在电脑旁。启动和停止依赖 AI 执行指令。任务代称、进度和操作会被旁人听见，也可能出现在本机命令参数中。两端在临时目录处理单句音频，正常使用后清理。若进程异常退出，可检查系统临时目录中的 codex-voice- 开头的子目录或 Mac 的 run 目录清理残留。默认随机混搭中的玩笑属于提醒文案，不代表实际任务状态。


## 台词库

```text
银河系漫游指南式冷幽默|宇宙还在膨胀，我还在原地等你。
银河系漫游指南式冷幽默|银河议会同意，等你回来再表决。
银河系漫游指南式冷幽默|按银河标准，你来得非常早。
银河系漫游指南式冷幽默|我问过一颗行星，它只会绕圈子。
银河系漫游指南式冷幽默|附近的黑洞很会听，可惜从来不答。
银河系漫游指南式冷幽默|时间旅行部建议你昨天就来。
银河系漫游指南式冷幽默|未来的你建议，现在的你先看一眼。
银河系漫游指南式冷幽默|平行宇宙的答复，在这里不能报销。
银河系漫游指南式冷幽默|按光年来算，你离键盘近得惊人。
银河系漫游指南式冷幽默|全银河的智慧生命里，我只找到了你。
银河系漫游指南式冷幽默|宇宙没有中心，这条消息有。
银河系漫游指南式冷幽默|我试过心灵感应，看来你那边没开。
银河系漫游指南式冷幽默|银河邮局说，用嘴提醒比较快。
银河系漫游指南式冷幽默|这点等待，还用不上地质年表。
银河系漫游指南式冷幽默|请沿时间向前走，有空时左转。
银河系漫游指南式冷幽默|宇宙把这个问题，又转回了地球。
银河系漫游指南式冷幽默|附近的射电望远镜，已经下班了。
银河系漫游指南式冷幽默|星星倒是很多，会点鼠标的很少。
银河系漫游指南式冷幽默|整条银河都很忙，只有我专程来找你。
银河系漫游指南式冷幽默|银河办事处声明，不必邮寄整颗行星。
银河系漫游指南式冷幽默|如果你在火星，回程路费另算。
银河系漫游指南式冷幽默|宇宙大体正常，局部有点想你。
银河系漫游指南式冷幽默|地球转了半天，还是得你来。
银河系漫游指南式冷幽默|银河很大，幸好你有快捷键。
简洁干练|就这一项。
简洁干练|以上。
简洁干练|轮到你了。
简洁干练|等你回复。
简洁干练|请看一下。
简洁干练|交给你了。
温柔陪伴|忙完手头的事再来吧。
温柔陪伴|我在这里等你。
温柔陪伴|别急，慢慢来。
温柔陪伴|有空时，给我个回音吧。
温柔陪伴|歇口气再看也行。
温柔陪伴|我会在这里陪你。
俏皮活泼|叮咚，我来敲门啦。
俏皮活泼|我先冒个泡。
俏皮活泼|喊你一声，听见没？
俏皮活泼|小板凳已经搬好啦。
俏皮活泼|收到请眨眨眼。
俏皮活泼|到你闪亮登场啦。
贴心管家|等您指示。
贴心管家|劳您过目。
贴心管家|我在此恭候。
贴心管家|您方便时处理即可。
贴心管家|有劳您了。
贴心管家|静候您的回复。
电台主播|这里是回音电台。
电台主播|话筒交给你。
电台主播|期待你的连线。
电台主播|今天的听众，只有你。
电台主播|下一个声音，交给你。
电台主播|本次插播到此结束。
武侠江湖|少侠，静候回音。
武侠江湖|大侠，请出招。
武侠江湖|江湖路远，飞鸽先行。
武侠江湖|请阁下定夺。
武侠江湖|这回，轮到你落子了。
武侠江湖|在下先行拱手。
太空通讯|指挥官，收到请回答。
太空通讯|地面呼叫完毕。
太空通讯|舰长，等你回话。
太空通讯|通讯频道为你保留。
太空通讯|星舰原地待命。
太空通讯|期待你的信号。
深情独白|人海再大，我也认得你的回音。
深情独白|我把下一句留给你。
深情独白|我还为你留着一盏灯。
深情独白|风吹过了，我还在等。
深情独白|世界很吵，我只等你一句。
深情独白|这一刻，想听听你的声音。
中二觉醒|觉醒吧，键盘的主人！
中二觉醒|命运的齿轮，等你拨动！
中二觉醒|以回车键之名，回应我吧！
中二觉醒|最后的答案，由你书写！
中二觉醒|是时候解除封印了！
中二觉醒|登场吧，被选中的人！
严肃公文|特此提醒。
严肃公文|以上情况，敬请知悉。
严肃公文|请予关注。
严肃公文|专此奉告。
严肃公文|以上事项，烦请留意。
严肃公文|本次通知到此结束。
一本正经胡说八道|据统计，你本人最适合代表你。
一本正经胡说八道|据键盘介绍，答案在你手上。
一本正经胡说八道|本次提醒，已成功提醒了我自己。
一本正经胡说八道|经确认，等待需要花费时间。
一本正经胡说八道|从空气流动看，你大概在地球上。
一本正经胡说八道|我郑重宣布，以上就是上文。
喜剧现场|别看我，我也是来传话的。
喜剧现场|光标等得眼睛都眨酸了。
喜剧现场|鼠标已经把手搓热了。
喜剧现场|你再不来，我就再来。
喜剧现场|出场费是一句谢谢。
喜剧现场|隔壁的空格键都坐不住了。
悬疑侦探|最后一块拼图，在你手里。
悬疑侦探|侦探，请回到现场。
悬疑侦探|线索指向你的键盘。
悬疑侦探|这件事，还差你的证词。
体育解说|好球，传到你手上了！
体育解说|现在轮到你发球。
体育解说|镜头给到你。
体育解说|接力棒交给你了。
古风诗意|纸短情长，静候回音。
古风诗意|清风传信，盼君答。
古风诗意|余下半句，待君续。
古风诗意|灯下留白，等君落笔。
市井吆喝|走过路过，别错过。
市井吆喝|瞧一瞧，看一看喽。
市井吆喝|有空搭句话呗。
市井吆喝|您嘞，给个回音。
深夜食堂|给你留了个位子。
深夜食堂|趁热，来看看吧。
深夜食堂|小店等你点单。
深夜食堂|茶泡好了，就等你来。
猫咪视角|喵，我先去晒太阳。
猫咪视角|我只会喵，还是你来吧。
猫咪视角|听到了就动动耳朵。
猫咪视角|喵，键盘先还给你。
极简电报|待复。
极简电报|完毕。
极简电报|请讲。
极简电报|候复。
```

## remind.ps1

```powershell
param(
    [Parameter(Position=0)]
    [ValidateSet('Start','Stop','Status','StopAll','Worker')]
    [string] $Action = 'Status',
    [ValidatePattern('^[a-zA-Z0-9_-]{1,128}$')]
    [string] $ThreadId,
    [ValidatePattern('^[\p{L}\p{Nd}]{1,12}$')]
    [string] $Label = '当前对话',
    [ValidatePattern('^[\p{L}\p{Nd}]{1,14}$')]
    [string] $Progress = '有待答问题',
    [ValidatePattern('^[\p{L}\p{Nd}]{1,14}$')]
    [string] $Request = '请回复'
)
# Each worker owns two in-memory events. No prompts, answers or conversation logs are read.
$ErrorActionPreference = 'Stop'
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
    $params = @('-NoLogo','-NoProfile','-NonInteractive','-File',('"' + $PSCommandPath + '"'),'-Action','Worker','-ThreadId',$ThreadId,'-Label',$Label,'-Progress',$Progress,'-Request',$Request)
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
    $file = Join-Path $PSScriptRoot 'phrases.txt'
    $lines = @()
    if (Test-Path -LiteralPath $file) {
        $lines = @(Get-Content -LiteralPath $file -Encoding UTF8 |
            Where-Object { $_.Length -ge 2 -and $_.Length -le 32 -and !$_.Contains('{任务}') } |
            Select-Object -Unique)
    }
    if (!$lines.Count) { $lines = @('等你回复。','交给你了。') }
    $bag = @()
    $last = ''

    $timer = [Diagnostics.Stopwatch]::StartNew()
    $next = $firstDelay * 1000
    while ($timer.ElapsedMilliseconds -lt $limitMs) {
        $next = [Math]::Min([long]$limitMs,[long]$next)
        $wait = [int][Math]::Max([long]0, [long]($next - $timer.ElapsedMilliseconds))
        if ([Threading.WaitHandle]::WaitAny($events,$wait) -ne [Threading.WaitHandle]::WaitTimeout) { break }
        if ($timer.ElapsedMilliseconds -ge $limitMs) { break }
        # Skip missed repeats after sleep. Don't talk over another Codex chat.
        $next = $timer.ElapsedMilliseconds + $interval * 1000
        try { $speaking = $gate.WaitOne(0) }
        catch [Threading.AbandonedMutexException] { $speaking = $true }
        if (!$speaking) { continue }
        try {
            if ([Threading.WaitHandle]::WaitAny($events,0) -ne [Threading.WaitHandle]::WaitTimeout) { break }
            if (!$bag.Count) { $bag = @($lines) }
            $choices = @($bag | Where-Object { $_ -ne $last })
            if (!$choices.Count) { $choices = $bag }
            $last = Get-Random -InputObject $choices
            $bag = @($bag | Where-Object { $_ -ne $last })
            $bytes = Convert-ReminderVoice $voice $last
            if ($timer.ElapsedMilliseconds -ge $limitMs -or $mine.WaitOne(0) -or $all.WaitOne(0)) { break }
            $stream = [IO.MemoryStream]::new($bytes)
            $player = New-Object System.Media.SoundPlayer
            try {
                $player.Stream = $stream
                $player.Load()
                $duration = [int](1000 * ($bytes.Length - 44) / [BitConverter]::ToInt32($bytes,28)) + 250
                $player.Play()
                $remaining = [int][Math]::Max([long]0, [long]($limitMs - $timer.ElapsedMilliseconds))
                if ([Threading.WaitHandle]::WaitAny($events,[Math]::Min($duration,$remaining)) -ne [Threading.WaitHandle]::WaitTimeout) { return }
            } finally {
                $player.Stop()
                $player.Dispose()
                $stream.Dispose()
            }
        } finally { $gate.ReleaseMutex() }
    }
} finally {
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
label=${2:-当前对话}
progress=${3:-有待答问题}
request=${4:-请回复}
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
    command -v ffmpeg >/dev/null && [[ -r "$dir/../arcade.txt" ]] || { echo 'Missing ffmpeg or arcade.txt' >&2; exit 1; }
    voice=$(/usr/bin/say -v '?' | awk '/[[:space:]]zh_CN[[:space:]]/ {sub(/[[:space:]]+zh_CN.*/, ""); print; exit}')
    [[ -n $voice ]] || { echo 'No local zh_CN voice' >&2; exit 1; }
    nohup /bin/bash "$0" Worker "$label" "$progress" "$request" "$voice" </dev/null >/dev/null 2>&1 &
    for ((i=0;i<30;i++)); do
      if active "$chat"; then echo started; exit 0; fi
      sleep 0.1
    done
    echo 'Worker failed' >&2; exit 1;;
  Worker) voice=${5:?missing voice};;
  *) exit 2;;
esac
token="$dir/worker.$$"
echo "$$" > "$token" || exit 1
child=
cleanup() {
  if [[ -n $child ]]; then kill "$child" 2>/dev/null; wait "$child" 2>/dev/null; fi
  release "$gate"
  release "$chat"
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
speak() {
  local opts=(-nostdin -v error -y)
  local pcm=(-ac 1 -ar 22050 -c:a pcm_s16le)
  /usr/bin/say -v "$voice" -o "$tmp/facts.wav" --file-format=WAVE --data-format=LEI16@22050 "${label}，${progress}。${request}。" || exit 1
  /usr/bin/say -v "$voice" -o "$tmp/tail.wav" --file-format=WAVE --data-format=LEI16@22050 "$1" || exit 1
  ffmpeg "${opts[@]}" -i "$tmp/facts.wav" -i "$tmp/tail.wav" -filter_complex "$join" -map '[out]' "${pcm[@]}" "$tmp/in.wav" || exit 1
  ffmpeg "${opts[@]}" -f lavfi -i "$intro" -bitexact "${pcm[@]}" "$tmp/intro.wav" || exit 1
  ffmpeg "${opts[@]}" -i "$tmp/intro.wav" -i "$tmp/in.wav" -filter_complex "$mix" -map '[out]' "${pcm[@]}" "$tmp/mix.wav" || exit 1
  ffmpeg "${opts[@]}" -i "$tmp/mix.wav" -af "$trim" "${pcm[@]}" "$tmp/active.wav" || exit 1
  ffmpeg "${opts[@]}" -i "$tmp/active.wav" -af "$norm" "${pcm[@]}" "$tmp/out.wav" || exit 1
  exec /usr/bin/afplay "$tmp/out.wav"
}
lines=()
count=0
file="$dir/../phrases.txt"
if [[ -r $file ]]; then
  while IFS= read -r line || [[ -n $line ]]; do
    [[ $line != *'{任务}'* && ${#line} -ge 2 && ${#line} -le 32 ]] || continue
    lines[count++]="$line"
  done < "$file"
fi
if (( count == 0 )); then
  lines=('等你回复。' '交给你了。')
  count=2
fi
left=0
last=''
SECONDS=0
next=60
waiting() { (( SECONDS < 1800 )) && [[ $(owner "$chat") == "$$" ]]; }
while waiting; do
  if (( SECONDS < next )); then sleep 1; continue; fi
  next=$((SECONDS + 30))
  claim "$gate" || continue
  waiting || exit 0
  if (( left == 0 )); then
    bag=("${lines[@]}")
    left=$count
  fi
  pick=$((RANDOM % left))
  if (( left > 1 )) && [[ ${bag[pick]} == "$last" ]]; then pick=$(((pick+1) % left)); fi
  last=${bag[pick]}
  left=$((left-1))
  bag[pick]=${bag[left]}
  speak "$last" &
  child=$!
  while kill -0 "$child" 2>/dev/null; do
    waiting || exit 0
    sleep 0.2
  done
  wait "$child" || exit 1
  child=
  rm -f "$tmp"/{facts,tail,in,intro,mix,active,out}.wav
  release "$gate"
done
```

## arcade.txt

```text
aevalsrc='trunc(if(lt(mod(n/22050*523.25,1),0.25),1,-1)*0.28*min(1,n/176.4)*(1-n/1984*0.35)*min(1,(1984-n)/264)*32767)/32768':s=22050,atrim=end_sample=1984,apad=pad_len=441[a0];aevalsrc='trunc(if(lt(mod(n/22050*659.25,1),0.25),1,-1)*0.28*min(1,n/176.4)*(1-n/1984*0.35)*min(1,(1984-n)/264)*32767)/32768':s=22050,atrim=end_sample=1984,apad=pad_len=441[a1];aevalsrc='trunc(if(lt(mod(n/22050*783.99,1),0.25),1,-1)*0.3*min(1,n/176.4)*(1-n/1984*0.35)*min(1,(1984-n)/264)*32767)/32768':s=22050,atrim=end_sample=1984,apad=pad_len=441[a2];aevalsrc='trunc(if(lt(mod(n/22050*1046.5,1),0.25),1,-1)*0.32*min(1,n/176.4)*(1-n/3307*0.35)*min(1,(3307-n)/264)*32767)/32768':s=22050,atrim=end_sample=3307,apad=pad_len=1764[a3];aevalsrc='trunc(if(lt(mod(n/22050*783.99,1),0.5),1,-1)*0.26*min(1,n/176.4)*(1-n/1764*0.35)*min(1,(1764-n)/264)*32767)/32768':s=22050,atrim=end_sample=1764,apad=pad_len=441[a4];aevalsrc='trunc(if(lt(mod(n/22050*1046.5,1),0.5),1,-1)*0.32*min(1,n/176.4)*(1-n/4410*0.35)*min(1,(4410-n)/264)*32767)/32768':s=22050,atrim=end_sample=4410,apad=pad_len=2646[a5];[a0][a1][a2][a3][a4][a5]concat=n=6:v=0:a=1
[1:a]silenceremove=start_periods=1:start_threshold=-45dB,aresample=22050,highpass=f=220,lowpass=f=5200,aecho=0.88:0.75:11|22:0.38|0.20,acrusher=bits=10:mode=log:samples=2:mix=0.22,volume=1.35,alimiter=limit=0.92[v];[0:a]aresample=22050[intro];[intro][v]concat=n=2:v=0:a=1,apad=pad_dur=3.5[out]
areverse,silenceremove=start_periods=1:start_threshold=-55dB,areverse
loudnorm=I=-10.5:TP=-0.5:LRA=7:linear=true,alimiter=limit=0.95:attack=2:release=40,apad=pad_dur=3.5
[0:a]aresample=22050,areverse,silenceremove=start_periods=1:start_threshold=-55dB,areverse,apad=pad_dur=0.42[a];[1:a]aresample=22050,silenceremove=start_periods=1:start_threshold=-45dB[b];[a][b]concat=n=2:v=0:a=1[out]
```
