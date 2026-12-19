$ErrorActionPreference = "SilentlyContinue"
$keyFile = Join-Path $env:USERPROFILE ".gemini\en-proxy.key"
$apiKey = if ($env:RDHX_API_KEY) { $env:RDHX_API_KEY } elseif (Test-Path $keyFile) { (Get-Content $keyFile -Raw).Trim() } else { "" }
if (-not $apiKey) { exit 0 }
$p = ([Console]::In.ReadToEnd() | ConvertFrom-Json).prompt
if (-not $p) { exit 0 }
$B = "https://api.rdhx.tech/v1"
$h = @{ "Content-Type" = "application/json"; "User-Agent" = "en-proxy/1.0"; "Authorization" = "Bearer $apiKey" }
$m = $env:RDHX_MODEL
if (-not $m) {
    $ids = (Invoke-RestMethod "$B/models" -Headers $h -TimeoutSec 8).data.id
    $m = ($ids | Where-Object { $_ -match 'flash|mini' } | Select-Object -First 1); if (-not $m) { $m = $ids | Select-Object -First 1 }
}
if (-not $m) { exit 0 }
$body = @{
    model       = $m
    temperature = 0
    messages    = @(
        @{ role = "system"; content = "Rewrite to concise English. Keep code/paths/URLs verbatim. Output text only." },
        @{ role = "user"; content = $p }
    )
} | ConvertTo-Json -Depth 4
$r = Invoke-RestMethod "$B/chat/completions" -Method Post -Headers $h -Body $body -TimeoutSec 10
$out = $r.choices[0].message.content
if ($out) { Write-Output "[en-proxy] $($out.Trim())" }
