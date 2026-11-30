@echo off
setlocal DisableDelayedExpansion
chcp 65001 >nul
set "GIT_AUTO_FILE=%~f0"
set "GIT_AUTO_ARGS=%*"
powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -Command "$s=[IO.File]::ReadAllText($env:GIT_AUTO_FILE,[Text.Encoding]::UTF8); & ([scriptblock]::Create(($s -split '(?m)^# POWERSHELL_START\r?$',2)[1]))"
exit /b %errorlevel%
# POWERSHELL_START
# Single-file launcher: keep the batch header ASCII and save as UTF-8 without BOM.
$ErrorActionPreference = 'Stop'
$utf8 = New-Object Text.UTF8Encoding($false)
[Console]::OutputEncoding = $utf8
$OutputEncoding = $utf8

$options = @($env:GIT_AUTO_ARGS -split '\s+' | Where-Object { $_ })
$noPause    = $options -contains '--no-pause'
$yes        = $options -contains '--yes'
$check      = $options -contains '--check'
$noReadme   = $options -contains '--no-readme'
$syncReadme = ($options -contains '--sync-readme') -or ($options -contains '--update-readme')
$exitCode   = 0

$DocExtensions = @(
    '.md', '.markdown', '.pdf',
    '.docx', '.doc', '.xlsx', '.xls', '.pptx', '.ppt',
    '.txt', '.ipynb', '.xmind', '.html', '.htm', '.csv', '.canvas', '.rtf'
)
$ExcludedTopDirs = @('assets', 'node_modules', 'dist', 'build', 'tmp', 'temp', '_site', 'xcript', 'everythingrules', '09_xcript', '10_everythingrules')
$ExcludedSubDirs = @('.git', 'node_modules', '__pycache__', '.obsidian', '.trash')
$ScriptExtensions = @('.sh', '.bat', '.cmd', '.ps1', '.py', '.js')
$RuleExtensions   = @('.yaml', '.yml', '.list', '.lcf', '.js', '.txt', '.conf', '.ini', '.md')
$AutoMetaFiles   = @(
    'readMe.md',
    'assets/readme/hero.svg',
    'assets/readme/knowledge-map.svg',
    'assets/readme/learning-tracks.svg'
)

# ─────────────────────────── Apple-Style CLI UI Primitives ───────────────────────────
function Write-Rule([string]$Color = 'DarkGray') {
    Write-Host ('  ' + ('─' * 66)) -ForegroundColor $Color
}

function Write-Banner([string]$Title, [string]$Subtitle) {
    Write-Host ''
    Write-Host '  ╭──────────────────────────────────────────────────────────────────╮' -ForegroundColor DarkCyan
    Write-Host '  │  ' -NoNewline -ForegroundColor DarkCyan
    Write-Host '● ' -NoNewline -ForegroundColor Red
    Write-Host '● ' -NoNewline -ForegroundColor Yellow
    Write-Host '●   ' -NoNewline -ForegroundColor Green
    Write-Host $Title -NoNewline -ForegroundColor White
    $pad = [Math]::Max(1, 56 - (Get-DisplayWidth $Title))
    Write-Host ((' ' * $pad) + '│') -ForegroundColor DarkCyan
    Write-Host '  ├──────────────────────────────────────────────────────────────────┤' -ForegroundColor DarkCyan
    Write-Host '  │  ' -NoNewline -ForegroundColor DarkCyan
    Write-Host $Subtitle -NoNewline -ForegroundColor DarkGray
    $pad2 = [Math]::Max(1, 64 - (Get-DisplayWidth $Subtitle))
    Write-Host ((' ' * $pad2) + '│') -ForegroundColor DarkCyan
    Write-Host '  ╰──────────────────────────────────────────────────────────────────╯' -ForegroundColor DarkCyan
    Write-Host ''
}

function Get-DisplayWidth([string]$Text) {
    $w = 0
    foreach ($ch in $Text.ToCharArray()) {
        $code = [int]$ch
        if (($code -ge 0x1100 -and $code -le 0x115F) -or
            ($code -ge 0x2E80 -and $code -le 0xA4CF) -or
            ($code -ge 0xAC00 -and $code -le 0xD7A3) -or
            ($code -ge 0xF900 -and $code -le 0xFAFF) -or
            ($code -ge 0xFE10 -and $code -le 0xFE6F) -or
            ($code -ge 0xFF00 -and $code -le 0xFF60)) {
            $w += 2
        } else {
            $w += 1
        }
    }
    return $w
}

function Pad-DisplayRight([string]$Text, [int]$TargetWidth) {
    $w = Get-DisplayWidth $Text
    if ($w -ge $TargetWidth) { return $Text }
    return $Text + (' ' * ($TargetWidth - $w))
}

function Write-Step([string]$Index, [string]$Label, [string]$Tag = '', [string]$TagColor = 'Cyan') {
    Write-Host "  [$Index] " -NoNewline -ForegroundColor DarkCyan
    Write-Host (Pad-DisplayRight $Label 48) -NoNewline -ForegroundColor White
    if ($Tag) {
        Write-Host " $Tag" -ForegroundColor $TagColor
    } else {
        Write-Host ''
    }
}

function Write-KV([string]$Key, [string]$Value, [string]$ValueColor = 'Gray') {
    Write-Host ('      ' + (Pad-DisplayRight $Key 12)) -NoNewline -ForegroundColor DarkGray
    Write-Host $Value -ForegroundColor $ValueColor
}

function Write-Badge([string]$Tag, [string]$Text, [string]$TagColor = 'Cyan', [string]$TextColor = 'Gray') {
    Write-Host "  [$Tag] " -NoNewline -ForegroundColor $TagColor
    Write-Host $Text -ForegroundColor $TextColor
}

# ─────────────────────────── Git Helpers ───────────────────────────
function Git([string[]]$Arguments, [switch]$AllowFailure) {
    $saved = $ErrorActionPreference
    try {
        $ErrorActionPreference = 'Continue'
        $result = @(& git.exe -c core.quotepath=false @Arguments 2>&1)
        $code = $LASTEXITCODE
    } finally { $ErrorActionPreference = $saved }
    $diagnostic = ($result | Where-Object { $_ -is [Management.Automation.ErrorRecord] } | ForEach-Object { $_.ToString() }) -join "`n"
    $result = @($result | Where-Object { $_ -isnot [Management.Automation.ErrorRecord] })
    $script:gitCode = $code
    $output = $result -join "`n"
    if ($code -ne 0 -and -not $AllowFailure) {
        throw ("Git 操作失败：git {0}`n{1}`n{2}" -f ($Arguments -join ' '), $output, $diagnostic)
    }
    if ($code -eq 0 -and $diagnostic -and ($Arguments[0] -in @('push','fetch','rebase','merge'))) {
        Write-Host ("      " + $diagnostic.TrimEnd().Replace("`n", "`n      ")) -ForegroundColor DarkGray
    }
    return $output
}

function RunGit([string[]]$Arguments) {
    $output = Git $Arguments
    if ($output) {
        Write-Host ("      " + $output.TrimEnd().Replace("`n", "`n      ")) -ForegroundColor DarkGray
    }
}

function Read-TimedInput([string]$Prompt, [string]$Default = '', [int]$Seconds = 5) {
    Write-Host "  ▸ $Prompt " -NoNewline -ForegroundColor Cyan
    Write-Host "(${Seconds}s 自动确认 / 输入后回车): " -NoNewline -ForegroundColor DarkGray
    $timer = [Diagnostics.Stopwatch]::StartNew()
    $buffer = New-Object Text.StringBuilder
    if ([Console]::IsInputRedirected) {
        $line = [Console]::In.ReadLineAsync()
        while ($timer.Elapsed.TotalSeconds -lt $Seconds) {
            if ($line.IsCompleted) {
                $value = $line.GetAwaiter().GetResult()
                if ($null -ne $value) {
                    Write-Host $value
                    if ([string]::IsNullOrWhiteSpace($value)) { return $Default }
                    return $value
                }
            }
            Start-Sleep -Milliseconds 50
        }
    } else {
        $started = $false
        while ($started -or $timer.Elapsed.TotalSeconds -lt $Seconds) {
            if (-not [Console]::KeyAvailable) { Start-Sleep -Milliseconds 50; continue }
            $key = [Console]::ReadKey($true)
            if ($key.Key -eq [ConsoleKey]::Enter) {
                Write-Host ''
                if ([string]::IsNullOrWhiteSpace($buffer.ToString())) { return $Default }
                return $buffer.ToString()
            }
            if ($key.Key -eq [ConsoleKey]::Backspace) {
                if ($buffer.Length -gt 0) {
                    $null = $buffer.Remove($buffer.Length - 1, 1)
                    Write-Host "`b `b" -NoNewline
                }
            } elseif (-not [char]::IsControl($key.KeyChar)) {
                $started = $true
                $null = $buffer.Append($key.KeyChar)
                Write-Host $key.KeyChar -NoNewline -ForegroundColor White
            }
        }
    }
    Write-Host '[自动使用默认]' -ForegroundColor DarkGray
    return $Default
}

# ─────────────────────────── Smart Blog Inventory Engine ───────────────────────────
function Get-BlogInventory([string]$RootPath) {
    $topDirs = Get-ChildItem -LiteralPath $RootPath -Directory | Where-Object {
        -not $_.Name.StartsWith('.') -and ($ExcludedTopDirs -notcontains $_.Name.ToLower())
    } | Sort-Object Name

    $categories = @()
    $totalDocs = 0
    $totalMd   = 0
    $totalOther = 0

    foreach ($dir in $topDirs) {
        $mdCount = 0
        $otherCount = 0
        $otherExts = @{}

        $stack = New-Object System.Collections.Stack
        $stack.Push($dir.FullName)
        while ($stack.Count -gt 0) {
            $current = $stack.Pop()
            foreach ($sub in (Get-ChildItem -LiteralPath $current -Directory -ErrorAction SilentlyContinue)) {
                if (-not $sub.Name.StartsWith('.') -and ($ExcludedSubDirs -notcontains $sub.Name.ToLower())) {
                    $stack.Push($sub.FullName)
                }
            }
            foreach ($file in (Get-ChildItem -LiteralPath $current -File -ErrorAction SilentlyContinue)) {
                if ($file.Name.StartsWith('.') -or $file.Name.StartsWith('~$')) { continue }
                $ext = $file.Extension.ToLowerInvariant()
                if ($DocExtensions -contains $ext) {
                    if ($ext -eq '.md' -or $ext -eq '.markdown') {
                        $mdCount++
                    } else {
                        $otherCount++
                        $extName = $ext.TrimStart('.')
                        if (-not $otherExts.ContainsKey($extName)) { $otherExts[$extName] = 0 }
                        $otherExts[$extName]++
                    }
                }
            }
        }

        $catTotal = $mdCount + $otherCount
        $totalDocs += $catTotal
        $totalMd += $mdCount
        $totalOther += $otherCount

        $categories += [PSCustomObject]@{
            Name       = $dir.Name
            Total      = $catTotal
            MdCount    = $mdCount
            OtherCount = $otherCount
            OtherExts  = $otherExts
        }
    }

    $map = @{}
    foreach ($c in $categories) { $map[$c.Name] = $c.Total }

    # Scan integrated engineering modules (09_Xcript / 10_EverythingRules)
    $modules = @()
    $xcriptPath = Join-Path $RootPath '09_Xcript'
    if (Test-Path -LiteralPath $xcriptPath) {
        $xScripts = 0; $xDocs = 0
        foreach ($f in (Get-ChildItem -LiteralPath $xcriptPath -Recurse -File -ErrorAction SilentlyContinue)) {
            if ($f.FullName -match '\\\.git\\') { continue }
            $ext = $f.Extension.ToLowerInvariant()
            if ($ScriptExtensions -contains $ext) { $xScripts++ }
            elseif ($ext -eq '.md' -or $ext -eq '.markdown') { $xDocs++ }
        }
        $modules += [PSCustomObject]@{ Name = '09_Xcript'; Label = "$xScripts 脚本 / $xDocs 文档" }
    }
    $rulesPath = Join-Path $RootPath '10_EverythingRules'
    if (Test-Path -LiteralPath $rulesPath) {
        $rCount = 0
        foreach ($f in (Get-ChildItem -LiteralPath $rulesPath -Recurse -File -ErrorAction SilentlyContinue)) {
            if ($f.FullName -match '\\\.git\\') { continue }
            $ext = $f.Extension.ToLowerInvariant()
            if ($RuleExtensions -contains $ext) { $rCount++ }
        }
        $modules += [PSCustomObject]@{ Name = '10_EverythingRules'; Label = "$rCount 规则配置" }
    }

    return [PSCustomObject]@{
        Categories  = $categories
        Map         = $map
        Modules     = $modules
        TotalDocs   = $totalDocs
        TotalMd     = $totalMd
        TotalOther  = $totalOther
        DomainCount = $categories.Count
    }
}

function Get-Count([hashtable]$Map, [string]$Name) {
    if ($Map.ContainsKey($Name)) { return [int]$Map[$Name] }
    return 0
}

function Write-TextIfChanged([string]$Path, [string]$NewContent, [string]$OriginalContent) {
    if ($NewContent -ceq $OriginalContent) { return $false }
    [IO.File]::WriteAllText($Path, $NewContent, $utf8)
    return $true
}

function Sync-BlogMetadata([string]$RootPath, $Inventory, [switch]$DryRun) {
    $readmePath = Join-Path $RootPath 'readMe.md'
    $svgDir     = Join-Path $RootPath 'assets\readme'
    if (-not (Test-Path -LiteralPath $readmePath) -or -not (Test-Path -LiteralPath $svgDir)) {
        return [PSCustomObject]@{ Supported = $false; UpdatedFiles = @(); Deltas = @{} }
    }

    $m     = $Inventory.Map
    $total = $Inventory.TotalDocs
    $domains = $Inventory.DomainCount
    $c00 = Get-Count $m '00_密码学'
    $c01 = Get-Count $m '01_网络安全'
    $c02 = Get-Count $m '02_开发'
    $c03 = Get-Count $m '03_AI'
    $c04 = Get-Count $m '04_深度学习'
    $c05 = Get-Count $m '05_工具与环境'
    $c06 = Get-Count $m '06_好物分享'
    $c07 = Get-Count $m '07_问题记录'
    $cLife = Get-Count $m '08_日常生活'

    $knownNames = @('00_密码学','01_网络安全','02_开发','03_AI','04_深度学习','05_工具与环境','06_好物分享','07_问题记录','08_日常生活')
    $extraCount = 0
    foreach ($cat in $Inventory.Categories) {
        if ($knownNames -notcontains $cat.Name) { $extraCount += $cat.Total }
    }

    $secCrypto  = $c00 + $c01
    $aiDl       = $c03 + $c04
    $miscGroup  = $c06 + $c07 + $cLife + $extraCount
    $probLife   = $c07 + $cLife + $extraCount
    $techDomains = [Math]::Max(1, $domains - ($(if ($m.ContainsKey('08_日常生活')) { 1 } else { 0 })))

    $updatedFiles = @()
    $deltas = @{}

    # ── 1. Update readMe.md ──
    $readmeOrig = [IO.File]::ReadAllText($readmePath, $utf8)
    $readme = $readmeOrig

    # Record old per-category table counts for delta display
    foreach ($cat in $Inventory.Categories) {
        $patOld = '(?m)^\|\s*\[`' + [regex]::Escape($cat.Name) + '`\]\([^\)]+\)\s*\|[^\|]+\|\s*`(\d+)`\s*\|'
        $matchOld = [regex]::Match($readmeOrig, $patOld)
        if ($matchOld.Success) {
            $oldVal = [int]$matchOld.Groups[1].Value
            if ($oldVal -ne $cat.Total) {
                $deltas[$cat.Name] = [PSCustomObject]@{ Old = $oldVal; New = $cat.Total }
            }
        } else {
            $deltas[$cat.Name] = [PSCustomObject]@{ Old = 0; New = $cat.Total; IsNew = $true }
        }
    }

    # Top badges
    $readme = [regex]::Replace($readme, '知识沉淀-\d+_篇(?:实战笔记|实战文档)', "知识沉淀-${total}_篇实战笔记")
    $readme = [regex]::Replace($readme, 'alt="\d+ 篇实战笔记"', "alt=`"${total} 篇实战笔记`"")
    $readme = [regex]::Replace($readme, '网络安全与密码学-\d+_篇深度拆解', "网络安全与密码学-${secCrypto}_篇深度拆解")
    $readme = [regex]::Replace($readme, '系统底层与全栈开发-\d+_篇工程笔记', "系统底层与全栈开发-${c02}_篇工程笔记")
    $readme = [regex]::Replace($readme, 'AI_与深度学习-\d+_篇', "AI_与深度学习-${aiDl}_篇")

    # 6-card panoramic navigation counts
    $readme = [regex]::Replace($readme, '(00_密码学</a>\s*·\s*数学基石与前沿论文（)\d+( 篇）)', "`${1}${c00}`${2}")
    $readme = [regex]::Replace($readme, '(01_网络安全</a>\s*·\s*逆向攻防与 CTF 实战（)\d+( 篇）)', "`${1}${c01}`${2}")
    $readme = [regex]::Replace($readme, '(02_开发</a>\s*·\s*系统底层与多语言全栈（)\d+( 篇）)', "`${1}${c02}`${2}")
    $readme = [regex]::Replace($readme, '(04_深度学习</a>\s*·\s*智能工程体系（)\d+( 篇）)', "`${1}${aiDl}`${2}")
    $readme = [regex]::Replace($readme, '(05_工具与环境</a>\s*·\s*研发效能与自建基建（)\d+( 篇）)', "`${1}${c05}`${2}")
    $readme = [regex]::Replace($readme, '(08_日常生活</a>（)\d+( 篇）)', "`${1}${miscGroup}`${2}")

    # Directory lookup table counts + auto-append newly discovered top-level categories
    $missingRows = @()
    foreach ($cat in $Inventory.Categories) {
        $patRow = '(?m)^(\|\s*\[`' + [regex]::Escape($cat.Name) + '`\]\([^\)]+\)\s*\|[^\|]+\|\s*`)\d+(`\s*\|)'
        if ([regex]::IsMatch($readme, $patRow)) {
            $readme = [regex]::Replace($readme, $patRow, "`${1}$($cat.Total)`${2}")
        } else {
            $missingRows += "| [``$($cat.Name)``]($($cat.Name)) | 新增知识分类（由 Auto.bat 自动发现并同步） | ``$($cat.Total)`` | [进入目录 →]($($cat.Name)) |"
        }
    }
    if ($missingRows.Count -gt 0) {
        $nl = if ($readme.Contains("`r`n")) { "`r`n" } else { "`n" }
        $insertBlock = ($missingRows -join $nl)
        $readme = [regex]::Replace($readme, '(?m)(^\|\s*\[`[^`]+`\]\([^\)]+\)\s*\|[^\r\n]+\r?\n)(?=\r?\n---)', "`${1}${insertBlock}${nl}", 1)
    }

    # Sync integrated engineering modules (Xcript / EverythingRules) in lookup table
    foreach ($mod in $Inventory.Modules) {
        $patMod = '(?m)^(\|\s*\[`' + [regex]::Escape($mod.Name) + '`\]\([^\)]+\)\s*\|[^\|]+\|\s*`)[^`]+(`\s*\|)'
        if ([regex]::IsMatch($readme, $patMod)) {
            $readme = [regex]::Replace($readme, $patMod, "`${1}$($mod.Label)`${2}")
        }
    }

    if (-not $DryRun) {
        if (Write-TextIfChanged $readmePath $readme $readmeOrig) { $updatedFiles += 'readMe.md' }
    } elseif ($readme -cne $readmeOrig) {
        $updatedFiles += 'readMe.md'
    }

    # ── 2. Update assets/readme/hero.svg ──
    $heroPath = Join-Path $svgDir 'hero.svg'
    if (Test-Path -LiteralPath $heroPath) {
        $heroOrig = [IO.File]::ReadAllText($heroPath, $utf8)
        $hero = $heroOrig
        $hero = [regex]::Replace($hero, 'aria-label="Xioaruan912 Blog — \d+ 篇技术知识库与实战笔记"', "aria-label=`"Xioaruan912 Blog — ${total} 篇技术知识库与实战笔记`"")
        $hero = [regex]::Replace($hero, '沉淀 \d+ 篇系统化笔记', "沉淀 ${total} 篇系统化笔记")
        $hero = [regex]::Replace($hero, '(<text x="16" y="25"[^>]*>)\d+ 篇(</text>)', "`${1}${total} 篇`${2}")
        $hero = [regex]::Replace($hero, '(<text x="178" y="25"[^>]*>)\d+ 大领域(</text>)', "`${1}${domains} 大领域`${2}")
        $hero = [regex]::Replace($hero, '(<text x="252" y="191"[^>]*>)\d+ DOCS(</text>)', "`${1}${total} DOCS`${2}")
        $hero = [regex]::Replace($hero, '(<text x="18" y="51"[^>]*fill="#64D2FF">)\d+ 篇 · CTF / 逆向(</text>)', "`${1}${c01} 篇 · CTF / 逆向`${2}")
        $hero = [regex]::Replace($hero, '(<text x="18" y="51"[^>]*fill="#DA8FFF">)\d+ 篇 · 内核 / 全栈(</text>)', "`${1}${c02} 篇 · 内核 / 全栈`${2}")
        $hero = [regex]::Replace($hero, '(<text x="18" y="51"[^>]*fill="#63E686">)\d+ 篇 · 证明 / 论文(</text>)', "`${1}${c00} 篇 · 证明 / 论文`${2}")
        $hero = [regex]::Replace($hero, '(<text x="18" y="51"[^>]*fill="#FFD60A">)\d+ 篇 · Workflow / PT(</text>)', "`${1}${aiDl} 篇 · Workflow / PT`${2}")
        if (-not $DryRun) {
            if (Write-TextIfChanged $heroPath $hero $heroOrig) { $updatedFiles += 'assets/readme/hero.svg' }
        } elseif ($hero -cne $heroOrig) {
            $updatedFiles += 'assets/readme/hero.svg'
        }
    }

    # ── 3. Update assets/readme/knowledge-map.svg ──
    $mapPath = Join-Path $svgDir 'knowledge-map.svg'
    if (Test-Path -LiteralPath $mapPath) {
        $mapOrig = [IO.File]::ReadAllText($mapPath, $utf8)
        $mapSvg = $mapOrig

        $mapSvg = [regex]::Replace($mapSvg, 'aria-label="知识库 \d+ 大领域分布与体量遥测"', "aria-label=`"知识库 ${domains} 大领域分布与体量遥测`"")
        $mapSvg = [regex]::Replace($mapSvg, '基于仓库(?:真实 Markdown |全类型)文档实时统计 · 共 \d+ 篇沉淀（含 \d+ 大技术域 \+ 日常生活）', "基于仓库全类型文档实时统计 · 共 ${total} 篇沉淀（含 ${techDomains} 大技术域 + 日常生活）")
        $mapSvg = [regex]::Replace($mapSvg, '(<text x="1156" y="54"[^>]*>)\d+ (?:MD FILES|DOCS) · 100%(</text>)', "`${1}${total} DOCS · 100%`${2}")

        # Recalculate 7-segment Apple Storage-Style Spectrum Bar (total width 1112px, 3px gap x 6 = 18px -> 1094px usable)
        $segCounts = @($c01, $c02, $c05, $c04, $c00, $c03, $miscGroup)
        $segColors = @('#0A84FF', '#BF5AF2', '#64D2FF', '#FF9F0A', '#30D158', '#FF375F', '#8E8E93')
        $usableW = 1094
        $safeTotal = [Math]::Max(1, ($segCounts | Measure-Object -Sum).Sum)
        $segWidths = @()
        for ($i = 0; $i -lt $segCounts.Count; $i++) {
            $rawW = [int][Math]::Round($usableW * ($segCounts[$i] / [double]$safeTotal))
            if ($segCounts[$i] -gt 0 -and $rawW -lt 16) { $rawW = 16 }
            $segWidths += $rawW
        }
        $sumW = ($segWidths | Measure-Object -Sum).Sum
        $maxIdx = 0
        for ($i = 1; $i -lt $segWidths.Count; $i++) { if ($segWidths[$i] -gt $segWidths[$maxIdx]) { $maxIdx = $i } }
        $segWidths[$maxIdx] = [Math]::Max(16, $segWidths[$maxIdx] + ($usableW - $sumW))

        $nl = if ($mapSvg.Contains("`r`n")) { "`r`n" } else { "`n" }
        $segLines = @()
        $curX = 44
        for ($i = 0; $i -lt $segWidths.Count; $i++) {
            $segLines += "    <rect x=`"$curX`" y=`"88`" width=`"$($segWidths[$i])`" height=`"14`" fill=`"$($segColors[$i])`"/>"
            $curX += $segWidths[$i] + 3
        }
        $segBlock = ($segLines -join $nl)
        $mapSvg = [regex]::Replace(
            $mapSvg,
            '(?s)(<g clip-path="url\(#spectrumClip\)">\r?\n).*?(\r?\n\s*<!-- Animated Specular Scan Beam -->)',
            "`${1}${segBlock}`${2}"
        )

        # Update 8 Bento card counts & proportional progress bars
        $maxCard = [Math]::Max(1, (@($c01, $c02, $c05, $c04, $c00, $c03, $c06, $probLife) | Measure-Object -Maximum).Maximum)
        $cardSpecs = @(
            @{ Label = '01_网络安全';   Count = $c01;      MaxBar = 228; MinBar = 16 },
            @{ Label = '02_开发';       Count = $c02;      MaxBar = 228; MinBar = 16 },
            @{ Label = '05_工具与环境'; Count = $c05;      MaxBar = 228; MinBar = 16 },
            @{ Label = '04_深度学习';   Count = $c04;      MaxBar = 230; MinBar = 16 },
            @{ Label = '00_密码学';     Count = $c00;      MaxBar = 228; MinBar = 16 },
            @{ Label = '03_AI';         Count = $c03;      MaxBar = 228; MinBar = 16 },
            @{ Label = '06_好物分享';   Count = $c06;      MaxBar = 228; MinBar = 16 },
            @{ Label = '07_问题与日常'; Count = $probLife; MaxBar = 230; MinBar = 16 }
        )
        foreach ($spec in $cardSpecs) {
            $escLabel = [regex]::Escape($spec.Label)
            $barW = [int][Math]::Round($spec.MaxBar * ([Math]::Sqrt($spec.Count / [double]$maxCard)))
            if ($spec.Count -gt 0 -and $barW -lt $spec.MinBar) { $barW = $spec.MinBar }
            if ($barW -gt $spec.MaxBar) { $barW = $spec.MaxBar }

            # Update count text immediately following the card label
            $patCardCount = "(?s)(>${escLabel}</text>\s*<text[^>]*>)\d+ 篇(</text>)"
            $mapSvg = [regex]::Replace($mapSvg, $patCardCount, "`${1}$($spec.Count) 篇`${2}")

            # Update bar width inside the same card block
            $patCardBar = "(?s)(>${escLabel}</text>.*?<rect x=`"18`" y=`"(?:94|96)`" width=`")\d+(`" height=`"6`" rx=`"3`" fill=`"#[0-9A-Fa-f]{6}`" class=`"bar-anim)"
            $mapSvg = [regex]::Replace($mapSvg, $patCardBar, "`${1}${barW}`${2}")
        }

        if (-not $DryRun) {
            if (Write-TextIfChanged $mapPath $mapSvg $mapOrig) { $updatedFiles += 'assets/readme/knowledge-map.svg' }
        } elseif ($mapSvg -cne $mapOrig) {
            $updatedFiles += 'assets/readme/knowledge-map.svg'
        }
    }

    # ── 4. Update assets/readme/learning-tracks.svg ──
    $tracksPath = Join-Path $svgDir 'learning-tracks.svg'
    if (Test-Path -LiteralPath $tracksPath) {
        $tracksOrig = [IO.File]::ReadAllText($tracksPath, $utf8)
        $tracks = [regex]::Replace($tracksOrig, 'PC / 安卓 / JS 逆向 · \d+ 篇', "PC / 安卓 / JS 逆向 · ${c01} 篇")
        if (-not $DryRun) {
            if (Write-TextIfChanged $tracksPath $tracks $tracksOrig) { $updatedFiles += 'assets/readme/learning-tracks.svg' }
        } elseif ($tracks -cne $tracksOrig) {
            $updatedFiles += 'assets/readme/learning-tracks.svg'
        }
    }

    return [PSCustomObject]@{
        Supported    = $true
        UpdatedFiles = $updatedFiles
        Deltas       = $deltas
    }
}

# ─────────────────────────── Smart Commit Summary ───────────────────────────
function Build-SmartCommitMessage([string]$RepoName, [string[]]$Entries, $Inventory, [string[]]$SyncedMetaFiles) {
    $contentEntries = @()
    foreach ($line in $Entries) {
        if ($line.Length -lt 4) { continue }
        $rawPath = $line.Substring(3).Trim().Trim('"')
        if ($rawPath -match ' -> (.+)$') { $rawPath = $Matches[1].Trim().Trim('"') }
        $normPath = $rawPath.Replace('\', '/')
        if ($AutoMetaFiles -contains $normPath) { continue }
        $contentEntries += [PSCustomObject]@{
            Code = $line.Substring(0, 2)
            Path = $normPath
            Category = ($normPath -split '/')[0]
            Leaf = [IO.Path]::GetFileName($normPath)
        }
    }

    $stamp = Get-Date -Format 'yyyy-MM-dd HH:mm'
    if ($contentEntries.Count -eq 0 -and $SyncedMetaFiles.Count -gt 0) {
        return "同步 ${RepoName} 知识库统计：共 $($Inventory.TotalDocs) 篇文档（${stamp}）"
    }

    $added   = @($contentEntries | Where-Object { $_.Code -match '^(\?\?|A.|.A)' }).Count
    $deleted = @($contentEntries | Where-Object { $_.Code -match '^(D.|.D)' }).Count
    $edited  = $contentEntries.Count - $added - $deleted

    $cats = @($contentEntries | ForEach-Object { $_.Category } | Select-Object -Unique)
    $catScope = ''
    if ($cats.Count -gt 0 -and $cats.Count -le 3) {
        $catScope = ' [' + ($cats -join ', ') + ']'
    } elseif ($cats.Count -gt 3) {
        $catScope = ' [' + (($cats | Select-Object -First 2) -join ', ') + " 等 $($cats.Count) 项]"
    }

    $parts = @()
    if ($added -gt 0)   { $parts += "新增 $added" }
    if ($deleted -gt 0) { $parts += "删除 $deleted" }
    if ($edited -gt 0)  { $parts += "修改 $edited" }
    $changeText = if ($parts.Count -gt 0) { $parts -join '，' } else { "变更 $($contentEntries.Count)" }

    $leafHint = ''
    if ($contentEntries.Count -le 2) {
        $leafNames = ($contentEntries | ForEach-Object { $_.Leaf }) -join '、'
        $leafHint = "（$leafNames）"
    }

    $metaHint = ''
    if ($SyncedMetaFiles.Count -gt 0) {
        $metaHint = " · 统计已同步至 $($Inventory.TotalDocs) 篇"
    }

    return "更新 ${RepoName}${catScope}：${changeText}${leafHint}${metaHint}（${stamp}）"
}

function Show-InventoryGrid($Inventory, [hashtable]$Deltas) {
    $cats = $Inventory.Categories
    for ($i = 0; $i -lt $cats.Count; $i += 2) {
        $left = $cats[$i]
        $leftText = Pad-DisplayRight $left.Name 16
        $leftVal  = "$($left.Total) 篇"
        $leftDelta = ''
        if ($Deltas.ContainsKey($left.Name)) {
            $d = $Deltas[$left.Name]
            $diff = $d.New - $d.Old
            $sign = if ($diff -gt 0) { "+$diff" } else { "$diff" }
            $leftDelta = " ($($d.Old)→$($d.New) $sign)"
        } elseif ($left.OtherCount -gt 0) {
            $leftDelta = " (含 $($left.OtherCount) 附件)"
        }

        Write-Host '      • ' -NoNewline -ForegroundColor DarkCyan
        Write-Host $leftText -NoNewline -ForegroundColor Gray
        Write-Host (Pad-DisplayRight $leftVal 7) -NoNewline -ForegroundColor White
        if ($Deltas.ContainsKey($left.Name)) {
            Write-Host (Pad-DisplayRight $leftDelta 15) -NoNewline -ForegroundColor Green
        } else {
            Write-Host (Pad-DisplayRight $leftDelta 15) -NoNewline -ForegroundColor DarkGray
        }

        if (($i + 1) -lt $cats.Count) {
            $right = $cats[$i + 1]
            $rightText = Pad-DisplayRight $right.Name 16
            $rightVal  = "$($right.Total) 篇"
            $rightDelta = ''
            if ($Deltas.ContainsKey($right.Name)) {
                $d = $Deltas[$right.Name]
                $diff = $d.New - $d.Old
                $sign = if ($diff -gt 0) { "+$diff" } else { "$diff" }
                $rightDelta = " ($($d.Old)→$($d.New) $sign)"
            } elseif ($right.OtherCount -gt 0) {
                $rightDelta = " (含 $($right.OtherCount) 附件)"
            }

            Write-Host '• ' -NoNewline -ForegroundColor DarkCyan
            Write-Host $rightText -NoNewline -ForegroundColor Gray
            Write-Host (Pad-DisplayRight $rightVal 7) -NoNewline -ForegroundColor White
            if ($Deltas.ContainsKey($right.Name)) {
                Write-Host $rightDelta -ForegroundColor Green
            } else {
                Write-Host $rightDelta -ForegroundColor DarkGray
            }
        } else {
            Write-Host ''
        }
    }
}

# ─────────────────────────── Main Workflow ───────────────────────────
function Sync-Repository {
    if ($options -contains '--help' -or $options -contains '-h') {
        Write-Banner 'Auto.bat v2  ·  智能知识库同步引擎' 'Apple-Style Telemetry CLI · 自动统计 README/SVG + 安全 Git 同步'
        Write-KV '用法' 'Auto.bat [--check] [--sync-readme] [--no-readme] [--yes] [--no-pause]' 'White'
        Write-Host ''
        Write-KV '默认模式' '自动更新 README 与 SVG 统计，确认与摘要各等待 5 秒后安全推送' 'Gray'
        Write-KV '--check' '仅本地体检与文档统计预览（不联网、不改文件、不提交推送）' 'Cyan'
        Write-KV '--sync-readme' '仅本地扫描并同步 readMe.md 与 SVG 图谱，不执行 Git 提交推送' 'Green'
        Write-KV '--no-readme' '跳过 README/SVG 自动统计更新，仅执行通用 Git 同步' 'Yellow'
        Write-KV '--yes' '免交互确认，自动使用智能分类摘要提交并推送' 'Gray'
        Write-KV '--no-pause' '结束后立即退出，适合快捷键或自动化任务调用' 'Gray'
        Write-Host ''
        return
    }

    foreach ($option in $options) {
        if ($option -notin @('--check','--yes','--no-pause','--no-readme','--sync-readme','--update-readme')) {
            throw "未知参数：$option；使用 --help 查看帮助。"
        }
    }
    if (-not (Get-Command git.exe -ErrorAction SilentlyContinue)) {
        throw '未找到 Git，请先安装 Git 并加入 PATH。'
    }

    foreach ($variable in @('GIT_DIR','GIT_WORK_TREE','GIT_COMMON_DIR','GIT_INDEX_FILE','GIT_OBJECT_DIRECTORY','GIT_ALTERNATE_OBJECT_DIRECTORIES','GIT_NAMESPACE','GIT_PREFIX','GIT_CEILING_DIRECTORIES')) {
        [Environment]::SetEnvironmentVariable($variable, $null, 'Process')
    }
    Set-Location -LiteralPath (Split-Path -LiteralPath $env:GIT_AUTO_FILE)

    $inside = Git @('rev-parse','--is-inside-work-tree') -AllowFailure
    if ($gitCode -ne 0 -or $inside -ne 'true') {
        throw '未找到有效的 Git 工作区。请把 Auto.bat 放入目标仓库根目录（与 .git 同级）或其子目录。'
    }
    $root = Git @('rev-parse','--show-toplevel')
    $repoName = Split-Path -Leaf $root
    Set-Location -LiteralPath $root

    $branch = Git @('symbolic-ref','--quiet','--short','HEAD') -AllowFailure
    if ($gitCode -ne 0) { throw '当前为游离 HEAD，请先切换到需要同步的分支。' }

    $modeLabel = if ($check) { '本地体检模式' } elseif ($syncReadme) { '仅同步 README 与 SVG' } elseif ($yes) { '无人值守全自动同步' } else { '智能交互同步' }
    Write-Banner "Auto.bat v2  ·  $repoName 智能同步引擎" "模式：$modeLabel  ·  分支：$branch  ·  全类型文档实时感知"

    # ── Step 1: Workspace Health Check ──
    foreach ($state in @('MERGE_HEAD','rebase-merge','rebase-apply','CHERRY_PICK_HEAD','REVERT_HEAD','sequencer','index.lock')) {
        $path = Git @('rev-parse','--git-path',$state)
        if (Test-Path -LiteralPath $path) {
            throw "发现未完成操作或锁文件：$state。请先运行 git status 处理后重试。"
        }
    }
    $conflicts = Git @('diff','--name-only','--diff-filter=U')
    if ($conflicts) { throw "存在未解决冲突：`n$conflicts" }
    Write-Step '1/4' '工作区健康体检、分支与锁文件校验' 'PASS' 'Green'
    Write-KV '仓库路径' $root 'DarkGray'

    # ── Step 2: Smart Document Scan & README/SVG Sync ──
    $inventory = Get-BlogInventory $root
    $syncResult = [PSCustomObject]@{ Supported = $false; UpdatedFiles = @(); Deltas = @{} }
    if (-not $noReadme) {
        $syncResult = Sync-BlogMetadata -RootPath $root -Inventory $inventory -DryRun:$check
    }

    if ($syncResult.Supported) {
        $syncTag = if ($syncResult.UpdatedFiles.Count -gt 0) {
            if ($check) { 'DRIFT' } else { 'SYNCED' }
        } else { 'FRESH' }
        $syncColor = if ($syncTag -eq 'DRIFT') { 'Yellow' } elseif ($syncTag -eq 'SYNCED') { 'Green' } else { 'Cyan' }
        Write-Step '2/4' "全格式文档扫描与 README/SVG 联动（共 $($inventory.TotalDocs) 篇）" $syncTag $syncColor
        Write-KV '文档构成' "$($inventory.TotalMd) 篇 Markdown + $($inventory.TotalOther) 份扩展文档（PDF/Office/TXT 等） · $($inventory.DomainCount) 大领域" 'Gray'
        Show-InventoryGrid -Inventory $inventory -Deltas $syncResult.Deltas
        if ($inventory.Modules.Count -gt 0) {
            $modSummary = ($inventory.Modules | ForEach-Object { "$($_.Name) ($($_.Label))" }) -join '  ·  '
            Write-KV '工程模块' $modSummary 'Cyan'
        }
        if ($syncResult.UpdatedFiles.Count -gt 0) {
            $verb = if ($check) { '待同步资产' } else { '已自动刷新' }
            Write-KV $verb ($syncResult.UpdatedFiles -join ' · ') $(if ($check) { 'Yellow' } else { 'Green' })
        }
    } else {
        Write-Step '2/4' '非 Blog 图谱结构，跳过 README/SVG 统计联动' 'SKIP' 'DarkGray'
    }

    if ($syncReadme) {
        Write-Host ''
        Write-Rule
        if ($syncResult.UpdatedFiles.Count -gt 0) {
            Write-Badge '完成' "已刷新 $($syncResult.UpdatedFiles.Count) 个展示文件，未执行 Git 提交与推送。" 'Green' 'White'
        } else {
            Write-Badge '完成' 'README 与 SVG 统计已是最新，无需更新。' 'Cyan' 'White'
        }
        Write-Host ''
        return
    }

    # ── Step 3: Diff Analysis & Remote Check ──
    $status = Git @('status','--porcelain=v1','--untracked-files=all')
    $entries = @($status -split "`n" | Where-Object { $_ })

    Write-Step '3/4' "变更扫描与远端同步状态分析（$($entries.Count) 项改动）" $(if ($entries.Count -gt 0) { 'DIFF' } else { 'CLEAN' }) $(if ($entries.Count -gt 0) { 'Cyan' } else { 'Green' })
    if ($entries.Count -gt 0) {
        $previewCount = [Math]::Min(12, $entries.Count)
        for ($i = 0; $i -lt $previewCount; $i++) {
            $line = $entries[$i]
            $code = $line.Substring(0, 2)
            $color = if ($code -match '\?\?|A') { 'Green' } elseif ($code -match 'D') { 'Red' } else { 'Yellow' }
            Write-Host "      $line" -ForegroundColor $color
        }
        if ($entries.Count -gt $previewCount) {
            Write-Host "      ... 其余 $($entries.Count - $previewCount) 项改动已省略" -ForegroundColor DarkGray
        }
    }

    if ($check) {
        $shortBranch = Git @('status','--short','--branch')
        $branchLine = ($shortBranch -split "`n")[0]
        Write-KV '本地缓存' $branchLine 'DarkGray'
        Write-Host ''
        Write-Rule
        Write-Badge '只检查' '以上为本地预览状态，未联网、未修改任何文件、未提交推送。' 'Cyan' 'White'
        Write-Host ''
        return
    }

    $remote = Git @('config','--get',"branch.$branch.remote") -AllowFailure
    $merge  = Git @('config','--get',"branch.$branch.merge") -AllowFailure
    if (-not $remote) {
        $remotes = @((Git @('remote')) -split "`n" | Where-Object { $_ })
        if ($remotes -contains 'origin') { $remote = 'origin' }
        elseif ($remotes.Count -eq 1) { $remote = $remotes[0] }
        else { throw '无法唯一确定远端，请先配置当前分支的 upstream 或 origin。' }
        $merge = "refs/heads/$branch"
    }
    if ($remote -eq '.' -or -not $merge -or -not $merge.StartsWith('refs/heads/')) {
        throw '当前上游不是远程分支，请先修正 upstream 配置。'
    }
    $target = $merge.Substring(11)
    $null = Git @('remote','get-url',$remote)
    Write-KV '同步目标' "$branch  →  $remote/$target" 'Cyan'

    if ($status) {
        $null = Git @('var','GIT_AUTHOR_IDENT') -AllowFailure
        if ($gitCode -ne 0) { throw '提交身份不可用，请配置 git config user.name 和 git config user.email。' }
    }

    $head = Git @('ls-remote','--heads',$remote,$merge)
    $remoteExists = -not [string]::IsNullOrWhiteSpace($head)
    if ($remoteExists) {
        RunGit @('fetch','--no-tags',$remote,$merge)
        $remoteHead = Git @('rev-parse','FETCH_HEAD')
    }

    $null = Git @('rev-parse','--verify','HEAD') -AllowFailure
    $hasHead = $gitCode -eq 0
    if (-not $hasHead -and $remoteExists) {
        throw '本地尚无提交，但远端已有历史。请先克隆远端仓库再复制项目文件，避免创建无关历史。'
    }

    if ($hasHead -and $remoteExists) {
        $null = Git @('merge-base','HEAD',$remoteHead) -AllowFailure
        if ($gitCode -ne 0) { throw '本地与远端没有共同历史，停止自动同步。' }
        $counts = (Git @('rev-list','--left-right','--count',"HEAD...$remoteHead")) -split '\s+'
        Write-KV '提交对比' "本地领先 $($counts[0]) · 落后 $($counts[1])" 'Gray'
        if (-not $status -and $counts[0] -eq '0' -and $counts[1] -eq '0') {
            Write-Step '4/4' '本地与远端已完全一致，无需推送' 'DONE' 'Green'
            Write-Host ''
            return
        }
    } else {
        Write-KV '提交对比' '远端目标分支尚不存在，将在推送时自动创建' 'Yellow'
    }

    # ── Step 4: Confirm, Smart Commit, Rebase Protect & Push ──
    Write-Host ''
    Write-Rule
    if (-not $yes) {
        $answer = Read-TimedInput '确认提交全部改动、整合远端并推送？[Y/n]' 'y' 5
        if ($answer -notin @('y','Y')) {
            Write-Badge '取消' '未执行暂存、提交或推送。' 'Yellow' 'White'
            Write-Host ''
            return
        }
    }

    if ($status) {
        $message = Build-SmartCommitMessage -RepoName $repoName -Entries $entries -Inventory $inventory -SyncedMetaFiles $syncResult.UpdatedFiles
        Write-KV '智能摘要' $message 'Magenta'
        if (-not $yes) {
            $custom = Read-TimedInput '自定义提交说明（直接回车采用智能摘要）' '' 5
            if (-not [string]::IsNullOrWhiteSpace($custom)) { $message = $custom }
        }
        RunGit @('add','--all')
        $null = Git @('diff','--cached','--quiet') -AllowFailure
        if ($gitCode -eq 1) {
            $messageFile = [IO.Path]::GetTempFileName()
            try {
                [IO.File]::WriteAllText($messageFile, $message, $utf8)
                RunGit @('commit','-F',$messageFile)
            } finally { Remove-Item -LiteralPath $messageFile -ErrorAction SilentlyContinue }
        } elseif ($gitCode -ne 0) {
            throw '无法检查暂存区，停止操作。'
        }
    }

    if (Git @('status','--porcelain')) {
        throw '提交后工作区仍有改动（可能为子模块或钩子生成文件），请处理后重试。'
    }

    if ($remoteExists) {
        $counts = (Git @('rev-list','--left-right','--count',"HEAD...$remoteHead")) -split '\s+'
        if ([int]$counts[1] -gt 0) {
            if ([int]$counts[0] -eq 0) {
                Write-Badge '整合' '仅落后远端，执行快进合并。' 'Cyan' 'Gray'
                RunGit @('merge','--ff-only',$remoteHead)
            } else {
                $backup = 'refs/auto-backup/' + (Get-Date -Format 'yyyyMMdd-HHmmss') + '-' + [Guid]::NewGuid().ToString('N').Substring(0,8)
                RunGit @('update-ref',$backup,'HEAD')
                Write-Badge '保护' "变基前已备份本地提交：$backup" 'Yellow' 'Gray'
                try { RunGit @('rebase','--rebase-merges',$remoteHead) }
                catch { throw "变基未完成，已停止推送。运行 git status 查看；解决后 git rebase --continue，或 git rebase --abort 回滚。`n$_" }
            }
        }
    }

    RunGit @('push','--set-upstream',$remote,"HEAD:$merge")
    Write-Step '4/4' "已安全同步至 $remote/$target" 'DONE' 'Green'
    Write-Host ''
}

try {
    Sync-Repository
} catch {
    $exitCode = 1
    Write-Host ''
    Write-Rule 'Red'
    Write-Badge '失败' "$_" 'Red' 'Red'
    Write-Host '  已停止后续操作。处理上方提示后重新运行；本地已有提交会在下次继续同步。' -ForegroundColor DarkGray
    Write-Host ''
} finally {
    if (-not $noPause -and -not [Console]::IsInputRedirected) {
        Write-Host '  按回车立即关闭窗口，2 秒后自动关闭...' -ForegroundColor DarkGray
        $closeTimer = [Diagnostics.Stopwatch]::StartNew()
        while ($closeTimer.Elapsed.TotalSeconds -lt 2) {
            if ([Console]::KeyAvailable) {
                if ([Console]::ReadKey($true).Key -eq [ConsoleKey]::Enter) { break }
            }
            Start-Sleep -Milliseconds 50
        }
    }
}
exit $exitCode
