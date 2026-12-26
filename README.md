# Codex Voice Reminder

**当 Codex 等你回复时，让电脑开口叫你。**

> 宇宙已经膨胀了好一会儿，字幕校对还在原地等你。

把 [Release](https://github.com/luluyayawawa123/codex-voice-reminder/releases/latest) 里的 ZIP 或这份 README.md 交给能操作本机的 AI，告诉它：

> 请按这份说明给我安装 Codex 语音提醒。先让我选播报风格和音色，再安装、验证。保留我现有的全局指令。

只需这一份文档。没有一键安装程序、预录音频或在线语音服务。下方代码用于安装后运行。语音合成离线完成，Codex 对话本身仍使用原有服务。

| 平台 | 状态 | 本地语音 |
| --- | --- | --- |
| Windows | 已实测 | System.Speech 和可用的 Windows 中文语音 |
| macOS | 理论支持，未在 Mac 实机验证 | say、afplay 和可用的系统 Perl |

首次等 **60 秒**，之后每 **30 秒** 提醒一次，从启动起最多 **30 分钟**。收到回复后由 AI 停止。多个对话分别计时，撞在一起时只播放一条。每次先抽台词，再填入由 AI 概括的任务代称，如“字幕校对”。同一轮等待中用完所选台词才重新洗牌。

## 给安装 AI 的说明

### 第一步　先问用户

在写入任何文件前，给用户展示以下两个问题，等用户回答。已有明确偏好时沿用。不要替用户跳过选择。可以一次呈现两组选项。

**想听哪种播报风格？** 保持下列顺序。菜单空间有限时，前两项原样保留，第三项可展开其余风格。支持多选和定制。

1. **随机混搭风格（默认）**。每次从全部 20 类、124 句中抽取，可能刚念完公文，下一句就开始拯救宇宙。
2. **银河系漫游指南式冷幽默**。24 句原创太空冷笑话。比如“字幕校对需要你的意见。我们问过一颗行星，它只会绕圈子。”
3. **自选风格**。深情独白、中二觉醒、严肃公文、一本正经胡说八道、喜剧现场、简洁干练、温柔陪伴、俏皮活泼、贴心管家、电台主播、武侠江湖、太空通讯、悬疑侦探、体育解说、古风诗意、市井吆喝、深夜食堂、猫咪视角、极简电报。
4. **自己描述**。根据偏好编写一组简短原创台词，展示样例后再保存。

**想用哪种音色？** 文案和音色独立，以下是本地音效，具体声音随设备而异。

| 编号 | 音色 | 听感 |
| --- | --- | --- |
| 0 | 系统中文原声（默认） | 保留自然发音，增强响度 |
| 1 | 礼宾机器人 | 明亮，轻金属共鸣 |
| 2 | 机械战警 | 复古电子调制，机械感明显 |
| 3 | 舰载电脑 | 平静，略加强低频 |

保持正常语速。逐句按有效语音的均方根调整增益并软限幅，不改变系统音量和静音状态。Windows 的 1 至 3 优先选本地中文男声，没有则沿用本地中文基础音色。Mac 可从已安装的中文声音中选择。如用户需要试听，用同一句话现场合成不同版本，征得同意再播放。不要下载录音或调用云端 TTS。

### 第二步　按平台安装

1. 确认操作的是用户运行 Codex 的电脑。默认目录为 `~/.codex`，若已设置 CODEX_HOME，使用实际目录，并同步修改下文路径。先读现有全局规则，备份将改动的文件。保留原有内容和编码，不要把本说明整篇写进全局指令。遇到同名但用途不同的文件，先询问。
2. Windows 确认 Windows PowerShell 5.1 的 System.Speech 有可用的 zh-CN 语音。Mac 用 `/usr/bin/say -v '?'` 确认已有可离线使用的 zh_CN 语音。缺少时告知用户，不自动下载，不改执行策略。Mac 缺 Perl 或音频转换失败时将退回 say 原声，明确告知用户。
3. 创建个人目录 `~/.codex/voice-reminder/`。从“台词库”按行读取，以第一个竖线分隔类别和台词。默认保留所有类别，单选或多选只保留对应类别。将去掉类别前缀的台词去重后写到 `phrases.txt`，一行一句，UTF-8 无 BOM，LF 换行。每句必须含一个字面量 `{任务}`，不超过 60 字，不包含私人内容。把音色编号单独写到 `voice.txt`，只写一个数字。
4. 从文末按文件名提取代码块正文，不含围栏。Windows 只写 `remind.ps1`，UTF-8 **带 BOM**。Mac 只写 `remind.sh` 和 `effect.pl`，UTF-8 **无 BOM**，LF 换行。Mac 可将脚本中自动选取的 voice 改成用户确认过的本地声音名称。无需管理员权限。
5. 将下面的规则合并进生效的用户级 AGENTS.md，更新时替换原有语音提醒小节，避免重复。把 START、STOP、STOPALL 换成本平台实际命令。不要同时放两套命令。

| 操作 | Windows PowerShell | macOS |
| --- | --- | --- |
| START | `& "$HOME\.codex\voice-reminder\remind.ps1" Start -Label '字幕校对'` | `/bin/bash "$HOME/.codex/voice-reminder/remind.sh" Start '字幕校对'` |
| STOP | `& "$HOME\.codex\voice-reminder\remind.ps1" Stop` | `/bin/bash "$HOME/.codex/voice-reminder/remind.sh" Stop` |
| STOPALL | `& "$HOME\.codex\voice-reminder\remind.ps1" StopAll` | `/bin/bash "$HOME/.codex/voice-reminder/remind.sh" StopAll` |

```markdown
## 等待我回复时的语音提醒

- 仅在确实需要我回答问题、做选择、确认或手动操作时，执行 START。将示例“字幕校对”替换为当前任务的简短代称，优先用我指定的名称，否则用 2 至 8 个汉字或数字概括，尽量区分对话。不要包含人名、隐私、完整标题、路径或原问题。敏感场景用“当前对话”。
- 异步菜单发出后立即启动，同步提问前启动。每次等待只启动一次。60 秒首播，此后每 30 秒一次，启动满 30 分钟自动结束，同一问题超时后不重新启动。
- 收到回复（含取消、改需求）时，若本对话有待答问题，先执行 STOP。跨轮次也检查上轮是否待答。问题自行解决或等待结束时立即停止。
- 各对话独立，仅在我明确要求停止全部提醒时执行 STOPALL。普通进度、完成通知、可选建议和要求静音时不提醒。只使用离线本机语音。
```

### 第三步　验证并交付

- 在 Codex 的真实终端确认 CODEX_THREAD_ID 或 CODEX_SESSION_ID 可以区分对话。不要用固定共用编号。用独立临时测试编号跑 Start → Status → Stop → Status，状态应从 running 变为 idle。不要影响其他会话。验证后台进程在启动命令返回后仍存活。
- 经同意后用真实问题测试，等待首播，再回复检查停止。若 AI 无法在用户电脑上执行、运行环境不允许后台进程或系统无中文语音，请明确说明。不要把模拟测试当作实机验证。
- 告知用户改了哪些文件、如何切换风格和音色，以及可新开对话加载规则。更换风格只需重写 phrases.txt，更换音色只改 voice.txt，下次启动生效。
- 卸载时先确认是否需要停止全部会话，清理本工具的规则和文件，保留个人配置、备份和其他文件。

脚本不读取对话记录，也不监测用户是否在电脑旁。启动和停止依赖 AI 执行指令。任务代称会被旁人听见，也可能出现在本机命令参数中。Windows 在内存合成，Mac 在私有目录临时处理单句音频，正常播放后清理。若进程异常退出，可检查 run 目录清理残留。默认随机混搭中的玩笑属于提醒文案，不代表实际任务状态。


## 台词库

```text
银河系漫游指南式冷幽默|宇宙已经膨胀了好一会儿，{任务}还在原地等你。
银河系漫游指南式冷幽默|{任务}在等你。按银河标准，你来得非常早。
银河系漫游指南式冷幽默|银河系有上千亿颗恒星，很遗憾，没一颗能替你回复{任务}。
银河系漫游指南式冷幽默|{任务}需要你的意见。我们问过一颗行星，它只会绕圈子。
银河系漫游指南式冷幽默|{任务}正在等待智慧生命的回应。搜索范围已缩小到这张椅子附近。
银河系漫游指南式冷幽默|关于{任务}，未来的你建议，现在的你先看一眼。
银河系漫游指南式冷幽默|{任务}正在等你。时间旅行部建议你昨天就来。
银河系漫游指南式冷幽默|宇宙大体上运转良好。局部地区，比如{任务}，还需要你回句话。
银河系漫游指南式冷幽默|{任务}有个问题。答案可能很短，短到不值得动用一艘飞船。
银河系漫游指南式冷幽默|{任务}等你答复。银河邮局本想寄信，后来发现你就住在地球上。
银河系漫游指南式冷幽默|{任务}向宇宙发出了问询。宇宙把它转回了你这里。
银河系漫游指南式冷幽默|{任务}在等你。请沿着时间向前走，在下一次有空时左转。
银河系漫游指南式冷幽默|{任务}需要你回话。附近的黑洞很乐意听，但它从来不答。
银河系漫游指南式冷幽默|{任务}正在等你。按光年来算，你离键盘近得惊人。
银河系漫游指南式冷幽默|银河办事处提醒你，{任务}只差一句回复。请勿邮寄整颗行星。
银河系漫游指南式冷幽默|{任务}的问题已送达地球。至于地球上的哪一位，你心里有数。
银河系漫游指南式冷幽默|{任务}还在等你。好消息是，这段等待暂时还用不上地质年表。
银河系漫游指南式冷幽默|{任务}需要你的回复。平行宇宙里的那份，在本宇宙不能报销。
银河系漫游指南式冷幽默|{任务}在等你。整条银河都很忙，只有这句话专程来找你。
银河系漫游指南式冷幽默|{任务}等你回话。请使用键盘，附近的射电望远镜下班了。
银河系漫游指南式冷幽默|{任务}有事找你。这在宇宙中微不足道，在这个窗口里却相当重要。
银河系漫游指南式冷幽默|{任务}正在等你。我们试过心灵感应，看来你那边没开。
银河系漫游指南式冷幽默|{任务}等待答复。银河议会一致决定，把这个问题留给懂行的地球人。
银河系漫游指南式冷幽默|{任务}在等你。宇宙没有中心，不过这条消息有，就是你。
简洁干练|{任务}，等你回复。
简洁干练|请看一下{任务}。
简洁干练|{任务}，有个问题待答。
简洁干练|{任务}，请回到对话。
简洁干练|请回复一下{任务}。
简洁干练|{任务}，需要你看一下。
温柔陪伴|{任务}，等你有空来看看。
温柔陪伴|忙完手头的事，记得看看{任务}。
温柔陪伴|{任务}这边，等你回个话就好。
温柔陪伴|方便的时候，来看看{任务}吧。
温柔陪伴|轻轻提醒一下，{任务}还在等你。
温柔陪伴|{任务}，不着急，等你回来。
俏皮活泼|叮咚，{任务}喊你回来啦。
俏皮活泼|{任务}举手，有个小问题。
俏皮活泼|呼叫，呼叫，{任务}等你回话。
俏皮活泼|{任务}来敲门啦，方便回个话吗？
俏皮活泼|猜猜谁在等你？是{任务}。
俏皮活泼|{任务}冒个泡，等你回复哦。
贴心管家|{任务}，等您指示。
贴心管家|您有一条待回复的对话，来自{任务}。
贴心管家|{任务}有个问题，请您过目。
贴心管家|您方便时，请回复{任务}。
贴心管家|提醒您，{任务}正在等候回复。
贴心管家|{任务}，请您抽空看一下。
电台主播|这里是{任务}，期待你的回音。
电台主播|插播一条提醒，{任务}等你回复。
电台主播|{任务}频道，正在等你连线。
电台主播|接下来，把话筒交给你。请看{任务}。
电台主播|来自{任务}的消息，等你回应。
电台主播|现在连线{任务}，听到请回复。
武侠江湖|少侠，{任务}等你回信。
武侠江湖|江湖传书，{任务}有事相询。
武侠江湖|{任务}，静候阁下回音。
武侠江湖|大侠请留步，{任务}有一问。
武侠江湖|{任务}发来飞鸽传书，请查收。
武侠江湖|敢问少侠，能否移步{任务}？
太空通讯|指挥官，{任务}请求通话。
太空通讯|这里是{任务}，收到请回答。
太空通讯|地面呼叫，{任务}等待回应。
太空通讯|{任务}通讯频道已开启，等你回话。
太空通讯|舰长，请查看{任务}的消息。
太空通讯|{任务}发来信号，请回复。
深情独白|{任务}等的不是时间，是你的回音。
深情独白|人海这么大，{任务}偏偏等你一句话。
深情独白|{任务}留了一盏灯，等你回来。
深情独白|风吹过了，{任务}还惦记着你的答复。
深情独白|{任务}把下一句，留给了你。
深情独白|有空就回来吧，{任务}还记得你。
中二觉醒|封印尚未解除，{任务}需要你的咒语。
中二觉醒|觉醒吧，键盘的主人，{任务}在召唤你。
中二觉醒|{任务}，最后的答案由你书写。
中二觉醒|命运的齿轮卡在了{任务}，请回一句。
中二觉醒|以回车键之名，回应{任务}吧。
中二觉醒|被选中的答题者，{任务}等你降临。
严肃公文|现就{任务}有关事项，征求你的意见。
严肃公文|请审阅{任务}中的问题并予以回复。
严肃公文|{任务}尚待答复，特此提醒。
严肃公文|关于{任务}，请明确下一步意见。
严肃公文|{任务}正在等待你的答复，敬请知悉。
严肃公文|请对{任务}所提问题作出答复。
一本正经胡说八道|根据空气流动情况推测，{任务}正在等你。
一本正经胡说八道|{任务}回复率的提高，主要依靠你回复。
一本正经胡说八道|{任务}等你的原因，初步判断是你还没回来。
一本正经胡说八道|据键盘介绍，{任务}的答案可能在你手上。
一本正经胡说八道|{任务}正在等你。该结论已通过本句话的重复论证。
一本正经胡说八道|统计显示，每回复一次{任务}，回复次数就会增加一次。
喜剧现场|{任务}等你等得，光标都开始反复眨眼了。
喜剧现场|{任务}想请你回句话，出场费是一句谢谢。
喜剧现场|{任务}来找你，我说你在忙，它说我就问问。
喜剧现场|{任务}等你翻牌，鼠标已经把手搓热了。
喜剧现场|{任务}有话问你。别看我，我也是来传话的。
喜剧现场|{任务}还在等你，连隔壁的空格键都坐不住了。
悬疑侦探|{任务}缺少一条关键证词，来自你。
悬疑侦探|线索都指向同一处，{任务}的对话框。
悬疑侦探|{任务}的谜底，或许就在你下一句里。
悬疑侦探|侦探，请回到{任务}，还有一处疑点。
体育解说|{任务}传出一记好球，接下来就看你的了。
体育解说|镜头给到{任务}，现在轮到你发球。
体育解说|{任务}来到关键回合，等你上场。
体育解说|{任务}把接力棒交到了你的手上。
古风诗意|{任务}，纸短情长，静候回音。
古风诗意|灯下有一问，来自{任务}。
古风诗意|{任务}落笔半行，余下待君续。
古风诗意|清风捎来一句话，{任务}盼君答。
市井吆喝|走过路过，看看{任务}再走啊。
市井吆喝|{任务}，新鲜出炉的问题，等你来答。
市井吆喝|瞧一瞧看一看，{任务}就等您一句话。
市井吆喝|{任务}来喽，有空搭句话呗。
深夜食堂|{任务}这桌，等你点单。
深夜食堂|{任务}的问题还热着呢，来看看吧。
深夜食堂|{任务}就差最后一道工序，听听你的意见。
深夜食堂|{任务}给你留了个位子，等你回来聊。
猫咪视角|喵，{任务}在等你，我先替你踩两下键盘。
猫咪视角|{任务}有问题，我只会喵，还是你来吧。
猫咪视角|{任务}在叫你，听到了就动动耳朵。
猫咪视角|我把{任务}叼回来了，你看一眼嘛。
极简电报|{任务}，请讲。
极简电报|{任务}，待复。
极简电报|{任务}，等你。
极简电报|请看{任务}。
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
    [string] $Label = '当前对话'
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
    $params = @('-NoLogo','-NoProfile','-NonInteractive','-File',('"' + $PSCommandPath + '"'),'-Action','Worker','-ThreadId',$ThreadId,'-Label',$Label)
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
        throw 'Could not start the reminder. Check Windows Chinese speech support.'
    } finally { $proc.Dispose() }
    return
}

Add-Type -TypeDefinition @'
using System;
using System.IO;
public static class VoiceFX {
 public static byte[] Render(byte[] b, int mode) {
  int p=12, hz=0;
  while(p+8<=b.Length) {
   int tag=BitConverter.ToInt32(b,p), n=BitConverter.ToInt32(b,p+4);
   p+=8;
   if(tag==0x20746d66) {
    if(BitConverter.ToInt16(b,p)!=1 || BitConverter.ToInt16(b,p+2)!=1 || BitConverter.ToInt16(b,p+14)!=16) throw new InvalidDataException();
    hz=BitConverter.ToInt32(b,p+4);
   }
   if(tag==0x61746164) break;
   p+=n+(n&1);
  }
  if(hz<8000 || p>=b.Length) throw new InvalidDataException();
  int len=BitConverter.ToInt32(b,p-4)/2;
  int size=len;
  var dst=new MemoryStream();
  using(var w=new BinaryWriter(dst)) {
   w.Write(0x46464952);w.Write(36+2*size);w.Write(0x45564157);w.Write(0x20746d66);
   w.Write(16);w.Write((short)1);w.Write((short)1);w.Write(hz);w.Write(2*hz);w.Write((short)2);w.Write((short)16);
   w.Write(0x61746164);w.Write(2*size);
   double[] a=new double[size];
   int d=(int)(hz*.0073), e=(int)(hz*.013);
   double energy=0, low=0, high=0;
   int count=0;
   for(int i=0;i<size;i++) {
    double x=BitConverter.ToInt16(b,p+2*i)/32768.0;
    low+=.046*(x-low);
    high+=.5*(x-high);
    double t=6.283185307*i/hz;
    if(mode==1) {
     x=(x-.55*low+.3*(x-high))*(.86+.14*Math.Cos(106*t));
     if(i>=d) x+=a[i-d]*.25;
    }
    if(mode==2) {
     x=(high-.8*low)*(.53+.54*Math.Cos(91*t)+.23*Math.Cos(182*t));
     if(i>=e) x+=a[i-e]*.31;
    }
    if(mode==3) x+=.26*low+.16*(x-high);
    a[i]=x;
    if(Math.Abs(x)>.006){energy+=x*x; count++;}
   }
   double gain=Math.Min(14,.235/Math.Sqrt(energy/Math.Max(1,count)+1e-10));
   for(int i=0;i<size;i++) {
    w.Write((short)(30930*Math.Tanh(a[i]*gain)));
   }
  }
  return dst.ToArray();
 }
}
'@
function Get-LocalSpeech($voice,$message,$mode) {
    if ($mode -gt 0) {
        try {
            Add-Type -AssemblyName System.Runtime.WindowsRuntime
            $type = [Windows.Media.SpeechSynthesis.SpeechSynthesizer,Windows.Media.SpeechSynthesis,ContentType=WindowsRuntime]
            $s = [Activator]::CreateInstance($type)
            try {
                $chosen = $type::AllVoices | Where-Object { $_.Language -eq 'zh-CN' -and $_.Gender.ToString() -eq 'Male' } | Select-Object -First 1
                if (!$chosen) { throw 'No male voice' }
                $s.Voice=$chosen
                $op=$s.SynthesizeTextToStreamAsync($message)
                $asTask=[System.WindowsRuntimeSystemExtensions].GetMethods() | Where-Object { $_.Name -eq 'AsTask' -and $_.IsGenericMethod -and $_.GetGenericArguments().Count -eq 1 -and $_.GetParameters().Count -eq 1 -and $_.GetParameters()[0].ParameterType.Name -eq 'IAsyncOperation`1' } | Select-Object -First 1
                $task=$asTask.MakeGenericMethod([Windows.Media.SpeechSynthesis.SpeechSynthesisStream,Windows.Media.SpeechSynthesis,ContentType=WindowsRuntime]).Invoke($null,@($op))
                $result=$task.GetAwaiter().GetResult()
                $inputStream=[IO.WindowsRuntimeStreamExtensions]::AsStreamForRead($result)
                $ms=[IO.MemoryStream]::new()
                try { $inputStream.CopyTo($ms); return ,$ms.ToArray() }
                finally { $inputStream.Dispose(); $ms.Dispose(); $result.Dispose() }
            } finally { $s.Dispose() }
        } catch { Write-Verbose $_ }
    }
    $memory = [IO.MemoryStream]::new()
    try {
        $voice.SetOutputToWaveStream($memory)
        $voice.Speak($message)
        $voice.SetOutputToNull()
        return ,$memory.ToArray()
    } finally { $memory.Dispose() }
}
function Convert-ReminderVoice($voice,$message,$mode) {
    $raw=Get-LocalSpeech $voice $message $mode
    return ,([VoiceFX]::Render($raw,$mode))
}
Add-Type -AssemblyName System.Speech
$voice = New-Object System.Speech.Synthesis.SpeechSynthesizer
$mine = $null
$all = $null
$gate = $null
try {
    $voice.SelectVoiceByHints([System.Speech.Synthesis.VoiceGender]::Female,
        [System.Speech.Synthesis.VoiceAge]::Adult,0,
        [Globalization.CultureInfo]::GetCultureInfo('zh-CN'))
    $mode = 0
    $config = Join-Path $PSScriptRoot 'voice.txt'
    if (Test-Path -LiteralPath $config) {
        $value = ([IO.File]::ReadAllText($config)).Trim()
        if ($value -match '^[0123]$') { $mode = [int]$value }
    }
    $voice.Rate = 0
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
            Where-Object { $_.Length -le 60 -and $_.Contains('{任务}') } |
            Select-Object -Unique)
    }
    if (!$lines.Count) { $lines = @('{任务}，等你回复，请看一下。','请看一下{任务}。') }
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
            $bytes = Convert-ReminderVoice $voice ($last.Replace('{任务}', $Label)) $mode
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
umask 077
dir="$HOME/.codex/voice-reminder/run"
mkdir -p "$dir" || exit 1
action=${1:-Status}
id=${CODEX_THREAD_ID:-${CODEX_SESSION_ID:-}}
label=${2:-当前对话}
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
    voice=$(/usr/bin/say -v '?' | awk '/[[:space:]]zh_CN[[:space:]]/ {sub(/[[:space:]]+zh_CN.*/, ""); print; exit}')
    [[ -n $voice ]] || { echo 'No local zh_CN voice' >&2; exit 1; }
    nohup /bin/bash "$0" Worker "$label" "$voice" </dev/null >/dev/null 2>&1 &
    for ((i=0;i<30;i++)); do
      if active "$chat"; then echo started; exit 0; fi
      sleep 0.1
    done
    echo 'Worker failed' >&2; exit 1;;
  Worker) voice=${3:?missing voice};;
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
    rm -f "$tmp/in.wav" "$tmp/out.wav"
    rmdir "$tmp"
  fi
}
trap cleanup EXIT
trap 'exit 0' TERM INT
claim "$chat" || exit 0
mode=0
if [[ -r $dir/../voice.txt ]]; then mode=$(<"$dir/../voice.txt"); fi
case $mode in 1|2|3) ;; *) mode=0;; esac
tmp=$(mktemp -d "$dir/audio.XXXXXXXX") || exit 1
speak() {
  if [[ -x /usr/bin/perl && -x /usr/bin/afplay ]]; then
    rm -f "$tmp/in.wav" "$tmp/out.wav"
    if /usr/bin/say -v "$voice" -o "$tmp/in.wav" --file-format=WAVE --data-format=LEI16@22050 "$1" &&
       /usr/bin/perl "$dir/../effect.pl" "$tmp/in.wav" "$mode" > "$tmp/out.wav"; then
      exec /usr/bin/afplay "$tmp/out.wav"
    fi
  fi
  exec /usr/bin/say -v "$voice" "$1"
}
lines=()
count=0
file="$dir/../phrases.txt"
if [[ -r $file ]]; then
  while IFS= read -r line || [[ -n $line ]]; do
    [[ $line == *'{任务}'* && ${#line} -le 60 ]] || continue
    lines[count++]="$line"
  done < "$file"
fi
if (( count == 0 )); then
  lines=('{任务}，等你回复，请看一下。' '请看一下{任务}。')
  count=2
fi
left=0
last=''
key='{任务}'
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
  speak "${last//$key/$label}" &
  child=$!
  while kill -0 "$child" 2>/dev/null; do
    waiting || exit 0
    sleep 0.2
  done
  wait "$child" || exit 1
  child=
  rm -f "$tmp/in.wav" "$tmp/out.wav"
  release "$gate"
done
```

## effect.pl

```perl
use strict;
use warnings;
my ($file,$mode)=@ARGV;
open my $fh, '<:raw', $file or die $!;
local $/;
my $wav=<$fh>;
close $fh;
my ($rate,$raw);
for(my $p=12;$p+8<=length($wav);) {
    my ($tag,$n)=unpack('a4V',substr($wav,$p,8));
    $p+=8;
    if($tag eq 'fmt ') {
        my ($fmt,$ch,$hz,$bps,$block,$bits)=unpack('vvVVvv',substr($wav,$p,16));
        die "Need mono PCM16" unless ($fmt==1 || $fmt==65534) && $ch==1 && $bits==16;
        $rate=$hz;
    }
    if($tag eq 'data'){ $raw=substr($wav,$p,$n); last }
    $p+=$n+($n%2);
}
die "Invalid WAV" unless $rate && $raw;
my @in=unpack('s<*',$raw);
my ($d,$e)=(int(.0073*$rate),int(.013*$rate));
my (@a,$out);
my ($lo,$hi,$energy,$count)=(0,0,0,0);
for(my $i=0;$i<@in;$i++){
    my $x=$in[$i]/32768;
    $lo+=.046*($x-$lo);
    $hi+=.5*($x-$hi);
    my $t=6.283185307*$i/$rate;
    if($mode==1){
        $x=($x-.55*$lo+.3*($x-$hi))*(.86+.14*cos(106*$t));
        $x+=$a[$i-$d]*.25 if $i>=$d;
    } elsif($mode==2){
        $x=($hi-.8*$lo)*(.53+.54*cos(91*$t)+.23*cos(182*$t));
        $x+=$a[$i-$e]*.31 if $i>=$e;
    } elsif($mode==3){ $x+=.26*$lo+.16*($x-$hi) }
    $a[$i]=$x;
    if(abs($x)>.006){$energy+=$x*$x;$count++}
}
my $gain=.235/sqrt($energy/($count||1)+1e-10);
$gain=14 if $gain>14;
$out='';
for(@a){$out.=pack('s<',int(30930*(1-2/(exp(2*$_*$gain)+1))))}
binmode STDOUT;
print pack('a4Va4a4VvvVVvva4V','RIFF',36+length($out),'WAVE','fmt ',16,1,1,$rate,$rate*2,2,16,'data',length($out)), $out;
```
