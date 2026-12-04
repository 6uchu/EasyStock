param([switch]$Live)

$ErrorActionPreference = 'Stop'
$frontendPath = Split-Path -Parent $MyInvocation.MyCommand.Path
$candidatePorts = 5173..5190
$vitePort = $null

foreach ($candidatePort in $candidatePorts) {
    $client = $null
    try {
        $client = [System.Net.Sockets.TcpClient]::new()
        $connect = $client.BeginConnect([Net.IPAddress]::Loopback, $candidatePort, $null, $null)
        if (-not $connect.AsyncWaitHandle.WaitOne(150)) { continue }
        $client.EndConnect($connect)
        $clientResponse = Invoke-WebRequest -Uri "http://127.0.0.1:$candidatePort/@vite/client" -UseBasicParsing -TimeoutSec 1
        $pageResponse = Invoke-WebRequest -Uri "http://127.0.0.1:$candidatePort/" -UseBasicParsing -TimeoutSec 1
        if ($clientResponse.StatusCode -eq 200 -and $pageResponse.Content -match '<title>EasyStock') {
            $vitePort = $candidatePort
            Write-Host "Reusing EasyStock dev server on port $vitePort."
            break
        }
    } catch {
        # No Vite dev server is listening on this port.
    } finally {
        if ($client) { $client.Dispose() }
    }
}

if ($null -eq $vitePort) {
    foreach ($candidatePort in $candidatePorts) {
        $listener = $null
        try {
            $listener = [System.Net.Sockets.TcpListener]::new([Net.IPAddress]::Loopback, $candidatePort)
            $listener.Start()
            $listener.Stop()
            $vitePort = $candidatePort
            break
        } catch {
            if ($listener) { $listener.Stop() }
        }
    }

    if ($null -eq $vitePort) {
        throw 'No free port was found between 5173 and 5190.'
    }

    $command = "npm run dev -- --host 127.0.0.1 --port $vitePort --strictPort"
    Start-Process -FilePath $env:ComSpec -ArgumentList @('/k', $command) -WorkingDirectory $frontendPath

    $ready = $false
    for ($attempt = 0; $attempt -lt 30; $attempt++) {
        Start-Sleep -Milliseconds 500
        try {
            $clientResponse = Invoke-WebRequest -Uri "http://127.0.0.1:$vitePort/@vite/client" -UseBasicParsing -TimeoutSec 1
            $pageResponse = Invoke-WebRequest -Uri "http://127.0.0.1:$vitePort/" -UseBasicParsing -TimeoutSec 1
            if ($clientResponse.StatusCode -eq 200 -and $pageResponse.Content -match '<title>EasyStock') {
                $ready = $true
                break
            }
        } catch {
            # Keep waiting for Vite to finish starting.
        }
    }

    if (-not $ready) {
        throw "EasyStock did not start on port $vitePort. Check the opened terminal for errors."
    }
}

$demoPath = if ($Live) { '/' } else { '/?demo=1' }
$demoUrl = "http://localhost:$vitePort$demoPath"
Write-Host "EasyStock is ready at $demoUrl"
try { Start-Process $demoUrl } catch { Write-Host 'Open the demo URL above in your browser.' }
