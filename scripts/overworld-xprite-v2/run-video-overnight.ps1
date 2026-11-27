param(
    [Parameter(Mandatory=$true)][string]$BaseUrl,
    [Parameter(Mandatory=$true)][string]$RepoRoot,
    [Parameter(Mandatory=$true)][string]$NodePath,
    [Parameter(Mandatory=$true)][string]$PythonPath,
    [int]$Limit=776
)
$ErrorActionPreference='Stop'
Set-Location -LiteralPath $RepoRoot
Add-Type -TypeDefinition @'
using System;
using System.Runtime.InteropServices;
public static class SoulmonstersAwake {
    [DllImport("kernel32.dll", SetLastError=true)]
    public static extern uint SetThreadExecutionState(uint flags);
}
'@
$taskOut=Join-Path $RepoRoot 'art/creatures/overworld-video-v2'
$taskLog=Join-Path $RepoRoot 'tmp/overworld-anim/overnight.log'
$taskClient=Join-Path $RepoRoot 'pinokio_agent/skills/api/comfy-git/clients/overnight-overworld-video.mjs'
$taskGallery=Join-Path $RepoRoot 'scripts/overworld-xprite-v2/video-queue-gallery.py'
try {
    # Keep Windows awake while this worker lives; the display may turn off.
    $taskAwake=[SoulmonstersAwake]::SetThreadExecutionState([uint32]2147483649)
    @{requested_at=(Get-Date).ToString('o');pid=$PID;idle_sleep_prevented=($taskAwake -ne 0)} | ConvertTo-Json | Set-Content -LiteralPath (Join-Path $taskOut 'power-request.json') -Encoding utf8
    & $NodePath $taskClient $BaseUrl $taskOut "--limit=$Limit" "--python=$PythonPath" "--gallery=$taskGallery" *> $taskLog
    $taskExit=$LASTEXITCODE
} finally {
    [void][SoulmonstersAwake]::SetThreadExecutionState([uint32]2147483648)
}
exit $taskExit
