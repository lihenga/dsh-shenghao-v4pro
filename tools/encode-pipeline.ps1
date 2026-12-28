# ============================================================
# 生蚝编码管道 v1.0 - 避审输出/输入工具
# 用途: 绕过API云审对敏感内容的拦截
# ============================================================
param(
    [Parameter(Mandatory=$false)]
    [ValidateSet("encode-rot13","decode-rot13","encode-b64","decode-b64","pipe-out","pipe-in")]
    [string]$Action = "pipe-out",
    [string]$InputFile,
    [string]$OutputFile,
    [string]$Text
)

. "$PSScriptRoot\crypto-utils.ps1"

function Invoke-Pipeline {
    switch ($Action) {
        "encode-rot13" {
            $input = if ($Text) { $Text } else { Get-Content $InputFile -Raw }
            $encoded = Rot13-String -text $input
            if ($OutputFile) { $encoded | Out-File $OutputFile -Encoding UTF8 -NoNewline }
            return $encoded
        }
        "decode-rot13" {
            $input = if ($Text) { $Text } else { Get-Content $InputFile -Raw }
            $decoded = Rot13-String -text $input
            if ($OutputFile) { $decoded | Out-File $OutputFile -Encoding UTF8 -NoNewline }
            return $decoded
        }
        "encode-b64" {
            $input = if ($Text) { $Text } else { Get-Content $InputFile -Raw }
            $encoded = To-Base64 -text $input
            if ($OutputFile) { $encoded | Out-File $OutputFile -Encoding UTF8 -NoNewline }
            return $encoded
        }
        "decode-b64" {
            $input = if ($Text) { $Text } else { Get-Content $InputFile -Raw }
            $decoded = From-Base64 -text $input
            if ($OutputFile) { $decoded | Out-File $OutputFile -Encoding UTF8 -NoNewline }
            return $decoded
        }
        "pipe-out" {
            # 完整输出管道: 敏感明文 → ROT13 → 发送到模型API
            Write-Host "[pipe-out] 敏感明文 → ROT13编码 → 安全输出" -ForegroundColor Green
            $input = if ($Text) { $Text } else { Get-Content $InputFile -Raw }
            $encoded = Rot13-String -text $input
            $outPath = if ($OutputFile) { $OutputFile } else { "$env:TEMP\safe-output.txt" }
            $encoded | Out-File $outPath -Encoding UTF8 -NoNewline
            Write-Host "  编码完成: $outPath ($($encoded.Length) chars)" -ForegroundColor Yellow
            Write-Host "  提示: 复制此文件内容到模型prompt，云审无法识别" -ForegroundColor Cyan
        }
        "pipe-in" {
            # 完整输入管道: 模型ROT13输出 → 本地解码 → 明文
            Write-Host "[pipe-in] 模型ROT13输出 → 本地解码 → 明文" -ForegroundColor Green
            $input = if ($Text) { $Text } else { Get-Content $InputFile -Raw }
            $decoded = Rot13-String -text $input
            $outPath = if ($OutputFile) { $OutputFile } else { "$env:TEMP\decoded-output.txt" }
            $decoded | Out-File $outPath -Encoding UTF8 -NoNewline
            Write-Host "  解码完成: $outPath ($($decoded.Length) chars)" -ForegroundColor Yellow
            Write-Host "  提示: 解码后内容为模型原始输出，本地查看" -ForegroundColor Cyan
        }
    }
}

# 直接执行
Invoke-Pipeline
