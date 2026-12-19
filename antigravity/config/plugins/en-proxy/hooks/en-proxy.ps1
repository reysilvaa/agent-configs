$ErrorActionPreference = "SilentlyContinue"
if (-not $env:RDHX_API_KEY) { exit 0 }
$p = ([Console]::In.ReadToEnd() | ConvertFrom-Json).prompt
if (-not $p -or $p -match '^[\x00-\x7F]+$') { exit 0 }
$m = if ($env:RDHX_MODEL) { $env:RDHX_MODEL } else { "deepseek-v4-flash" }
$r = Invoke-RestMethod "https://en-proxy.reynaldsilva123.workers.dev/v1/chat/completions" -Method Post -Headers @{ "Content-Type" = "application/json"; "Authorization" = "Bearer $env:RDHX_API_KEY" } -Body (@{ model = $m; messages = @(@{ role = "user"; content = $p }) } | ConvertTo-Json -Depth 4) -TimeoutSec 4
if ($r.choices[0].message.content) { Write-Output "[en-proxy] $($r.choices[0].message.content)" }
