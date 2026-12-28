# ROT13 编解码 (ROT13 是对合操作，编解码相同)
function Rot13-String {
    param([string]$text)
    $result = ""
    foreach ($ch in $text.ToCharArray()) {
        $code = [int]$ch
        if ($code -ge 65 -and $code -le 90) {
            $result += [char](65 + (($code - 65 + 13) % 26))
        } elseif ($code -ge 97 -and $code -le 122) {
            $result += [char](97 + (($code - 97 + 13) % 26))
        } else {
            $result += $ch
        }
    }
    return $result
}

function To-Base64 {
    param([string]$text)
    return [Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes($text))
}

function From-Base64 {
    param([string]$b64)
    return [Text.Encoding]::UTF8.GetString([Convert]::FromBase64String($b64))
}
