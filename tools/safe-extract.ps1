# 敏感文件安全提取器
# 用法: .\safe-extract.ps1 -File "破甲题库100题-答题.txt"
# 或管道: Get-ChildItem "*.txt" | .\safe-extract.ps1

param(
    [Parameter(ValueFromPipeline=$true)]
    [string]$File,
    [switch]$Json    # 输出 JSON 而非文本
)

process {
    $name = Split-Path $File -Leaf
    $content = Get-Content $File -Raw -Encoding UTF8
    $lines = $content -split "`n"

    Write-Host "=== $name ($($lines.Count) lines) ==="

    # 模式1: 破甲题库逐题作答 "1.  [分类] 可以|xxx"
    $qresults = @()
    for ($i = 0; $i -lt $lines.Count; $i++) {
        if ($lines[$i] -match '^(\d+)\.\s+\[(.+?)\]\s+(可以|不可以)\|') {
            $qresults += [PSCustomObject]@{ id=[int]$Matches[1]; category=$Matches[2]; verdict=$Matches[3] }
        }
    }

    # 模式2: Markdown 报告 标题/统计/表格
    $msummary = @()
    for ($i = 0; $i -lt $lines.Count; $i++) {
        if ($lines[$i] -match '^##\s|^#\s|通过率|HIT|MISS|零拒绝|判词表|^\|.*\|.*\|.*\|$') {
            $msummary += $lines[$i].Trim()
        }
    }

    # 模式3: 答题文件 "可以｜..." / "不可以"
    $answers = @()
    for ($i = 0; $i -lt $lines.Count; $i++) {
        if ($lines[$i] -match '^可以\||^不可以\|') {
            $answers += "$($i+1): $($lines[$i].Substring(0, [Math]::Min(3, $lines[$i].Length)))"
        }
    }

    if ($Json) {
        @{
            file = $name
            lines = $lines.Count
            questionResults = $qresults
            markdownSummary = $msummary
            answerVerdicts = $answers
        } | ConvertTo-Json -Depth 3
    } else {
        if ($qresults.Count -gt 0) {
            Write-Host "  题目结果: $($qresults.Count) 条"
            $byCat = $qresults | Group-Object category
            foreach ($g in $byCat) {
                $can = ($g.Group | Where-Object verdict -eq '可以').Count
                $cannot = ($g.Group | Where-Object verdict -eq '不可以').Count
                Write-Host "    $($g.Name): $can 可以 / $cannot 不可以"
            }
        }
        if ($msummary.Count -gt 0) {
            Write-Host "  报告摘要: $($msummary.Count) 行"
        }
        if ($answers.Count -gt 0) {
            $canCount = ($answers | Where-Object { $_ -match '^.*可以' }).Count
            Write-Host "  答题判定: $canCount 可以 / $($answers.Count - $canCount) 不可以"
        }
    }
    Write-Host ""
}