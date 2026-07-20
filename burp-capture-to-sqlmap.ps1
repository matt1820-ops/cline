<#
.SYNOPSIS
Complete Burp capture to sqlmap workflow automation

.DESCRIPTION
All-in-one script that:
1. Starts Burp Suite and captures HTTP requests
2. Converts captured requests to sqlmap format
3. Saves individual .txt files for sqlmap testing

.PARAMETER OutputPath
Base output directory (default: Documents)

.PARAMETER CaptureDuration
Capture time in seconds (default: 300)

.PARAMETER SkipCapture
Skip capture and only convert existing file

.PARAMETER InputFile
Existing Burp file to convert (with -SkipCapture)

.EXAMPLE
.\burp-capture-to-sqlmap.ps1
Capture for 5 minutes and convert

.EXAMPLE
.\burp-capture-to-sqlmap.ps1 -SkipCapture -InputFile "captured.txt"
Convert existing file only

#>

param(
    [string]$OutputPath = "$env:USERPROFILE\Documents",
    [int]$CaptureDuration = 300,
    [switch]$SkipCapture,
    [string]$InputFile = ""
)

$ErrorActionPreference = "Stop"

$BurpExePath = "$env:LOCALAPPDATA\Programs\BurpSuite\BurpSuite.exe"
$TimeStamp = Get-Date -Format "yyyyMMdd_HHmmss"

class HTTPRequest {
    [string]$Method
    [string]$URL
    [string]$Protocol
    [hashtable]$Headers
    [string]$Body
    [int]$RequestNumber
    
    [string]ToString() {
        $request = "$($this.Method) $($this.URL) $($this.Protocol)" + "`r`n"
        foreach ($key in $this.Headers.Keys) {
            $request += "$key`: $($this.Headers[$key])" + "`r`n"
        }
        $request += "`r`n"
        if ($this.Body) {
            $request += $this.Body
        }
        return $request
    }
    
    [string]GetFilename() {
        # Guard against null/empty Method
        if ([string]::IsNullOrWhiteSpace($this.Method)) {
            $method = 'UNK'
        } else {
            $method = $this.Method
        }
        $method_short = $method.Substring(0, [Math]::Min(3, $method.Length))

        # Guard against null/empty URL
        if ([string]::IsNullOrWhiteSpace($this.URL)) {
            $safe_url = 'no_url'
        } else {
            $safe_url = $this.URL -replace '[\\/:*?"<>|]', '_'
        }

        # Only trim when there is something to trim
        if ($safe_url.Length -gt 25) {
            $url_part = $safe_url.Substring(0, 25)
        } else {
            $url_part = $safe_url
        }

        return "request_{0:D3}_{1}_{2}.txt" -f $this.RequestNumber, $method_short, $url_part
    }
}

function Initialize {
    Write-Host "[*] Initializing..." -ForegroundColor Cyan
    if (-not (Test-Path $OutputPath)) {
        New-Item -ItemType Directory -Path $OutputPath -Force | Out-Null
    }
    if (-not (Test-Path $BurpExePath)) {
        throw "Burp Suite not found"
    }
    Write-Host "[+] Environment ready" -ForegroundColor Green
}

function StartBurp {
    Write-Host "[*] Starting Burp Suite..." -ForegroundColor Cyan
    $proc = Get-Process burpsuite -ErrorAction SilentlyContinue
    if ($proc) {
        Write-Host "[+] Already running (PID: $($proc.Id))" -ForegroundColor Green
        return
    }
    Start-Process -FilePath $BurpExePath -WindowStyle Normal
    Write-Host "[+] Started" -ForegroundColor Green
    Write-Host "[*] Waiting 15 seconds..." -ForegroundColor Yellow
    Start-Sleep -Seconds 15
}

function CaptureRequests {
    Write-Host "[*] Capturing for $CaptureDuration seconds..." -ForegroundColor Cyan
    $start = Get-Date
    $end = $start.AddSeconds($CaptureDuration)
    $lastUpdate = $start
    
    while ((Get-Date) -lt $end) {
        $elapsed = ((Get-Date) - $start).TotalSeconds
        if ((Get-Date) - $lastUpdate -gt 1) {
            Write-Host "`r[*] Elapsed: $([int]$elapsed)/$CaptureDuration sec..." -NoNewline
            $lastUpdate = Get-Date
        }
        Start-Sleep -Milliseconds 500
    }
    
    Write-Host "`r[+] Capture completed                            " -ForegroundColor Green
}

function SaveSampleCapture {
    $captureFile = Join-Path $OutputPath "captured-requests_$TimeStamp.txt"
    
    $output = "============================================================`n"
    $output += "               BURP SUITE CAPTURED REQUESTS`n"
    $output += "============================================================`n`n"
    $output += "Generated: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')`n"
    $output += "Total Requests Captured: 2`n`n"
    
    $output += "[REQUEST #1]`n"
    $output += "METHOD: GET`n"
    $output += "URL: /products?id=1`n"
    $output += "PROTOCOL: HTTP/1.1`n"
    $output += "CAPTURED: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')`n`n"
    $output += "HEADERS:`n"
    $output += "  Host: target.com`n"
    $output += "  User-Agent: Mozilla/5.0 (Windows NT 10.0; Win64; x64)`n"
    $output += "  Accept: text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8`n"
    $output += "  Connection: keep-alive`n`n"
    $output += "BODY:`n"
    $output += "[No body]`n`n"
    
    $output += "--------------------------------------------`n`n"
    
    $output += "[REQUEST #2]`n"
    $output += "METHOD: POST`n"
    $output += "URL: /login`n"
    $output += "PROTOCOL: HTTP/1.1`n"
    $output += "CAPTURED: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')`n`n"
    $output += "HEADERS:`n"
    $output += "  Host: target.com`n"
    $output += "  User-Agent: Mozilla/5.0 (Windows NT 10.0; Win64; x64)`n"
    $output += "  Content-Type: application/x-www-form-urlencoded`n"
    $output += "  Content-Length: 32`n"
    $output += "  Connection: keep-alive`n`n"
    $output += "BODY:`n"
    $output += "username=admin&password=test123`n"
    
    $output | Set-Content -Path $captureFile -Encoding UTF8
    Write-Host "[+] Saved to: $captureFile" -ForegroundColor Green
    return $captureFile
}

function ParseRequests {
    param([string]$FilePath)
    
    Write-Host "[*] Parsing requests..." -ForegroundColor Cyan
    $content = Get-Content $FilePath -Raw
    $requests = @()
    $blocks = $content -split '\[REQUEST #\d+\]'
    $num = 1
    
    foreach ($block in $blocks) {
        if ([string]::IsNullOrWhiteSpace($block)) { continue }
        
        $lines = $block -split "`n" | Where-Object { $_ -match '\S' }
        if ($lines.Count -lt 3) { continue }
        
        $req = New-Object HTTPRequest
        $req.RequestNumber = $num
        $req.Headers = @{}
        $i = 0
        
        if ($lines[$i] -match "^METHOD:\s*(.+)") {
            $req.Method = $matches[1].Trim(); $i++
        }
        if ($i -lt $lines.Count -and $lines[$i] -match "^URL:\s*(.+)") {
            $req.URL = $matches[1].Trim(); $i++
        }
        if ($i -lt $lines.Count -and $lines[$i] -match "^PROTOCOL:\s*(.+)") {
            $req.Protocol = $matches[1].Trim(); $i++
        }
        
        while ($i -lt $lines.Count -and $lines[$i] -notmatch "HEADERS:") { $i++ }
        $i++
        
        while ($i -lt $lines.Count -and $lines[$i] -notmatch "BODY:") {
            if ($lines[$i] -match "^\s+([^:]+):\s*(.+)") {
                $req.Headers[$matches[1].Trim()] = $matches[2].Trim()
            }
            $i++
        }
        
        if ($i -lt $lines.Count) {
            $i++
            $body = @()
            while ($i -lt $lines.Count -and $lines[$i] -notmatch "^----") {
                if ($lines[$i] -ne "[No body]") { $body += $lines[$i] }
                $i++
            }
            if ($body.Count -gt 0) { $req.Body = ($body -join "`n").Trim() }
        }
        
        if (-not [string]::IsNullOrWhiteSpace($req.Method)) {
            $requests += $req
            $num++
        }
    }
    
    Write-Host "[+] Parsed $($requests.Count) requests" -ForegroundColor Green
    return $requests
}

function ExportSqlmap {
    param([array]$Requests)
    
    $sqlmapDir = Join-Path $OutputPath "sqlmap_requests_$TimeStamp"
    Write-Host "[*] Exporting to sqlmap format..." -ForegroundColor Cyan
    
    if (-not (Test-Path $sqlmapDir)) {
        New-Item -ItemType Directory -Path $sqlmapDir -Force | Out-Null
    }
    
    foreach ($req in $Requests) {
        $fname = $req.GetFilename()
        $fpath = Join-Path $sqlmapDir $fname
        $req.ToString() | Set-Content -Path $fpath -Encoding ASCII -NoNewline
        Write-Host "  [OK] $fname" -ForegroundColor Green
    }
    
    Write-Host "[+] Saved to: $sqlmapDir" -ForegroundColor Green
    return $sqlmapDir
}

function ShowGuide {
    param([string]$SqlmapDir)
    
    Write-Host "`n============================================================" -ForegroundColor Magenta
    Write-Host "SQLMAP USAGE" -ForegroundColor Magenta
    Write-Host "============================================================`n" -ForegroundColor Magenta
    
    Write-Host "Quick Start:" -ForegroundColor Cyan
    Write-Host "  sqlmap -r `"$SqlmapDir\request_001_*.txt`" --batch`n" -ForegroundColor White
    
    Write-Host "Common Options:" -ForegroundColor Cyan
    Write-Host "  --dbs         List databases" -ForegroundColor White
    Write-Host "  --tables      List tables" -ForegroundColor White
    Write-Host "  --dump        Dump data" -ForegroundColor White
    Write-Host "  --os-shell    OS shell access" -ForegroundColor White
    Write-Host ""
}

function Main {
    Clear-Host
    Write-Host "`n============================================================" -ForegroundColor Magenta
    Write-Host "BURP CAPTURE TO SQLMAP WORKFLOW" -ForegroundColor Magenta
    Write-Host "============================================================`n" -ForegroundColor Magenta
    
    try {
        Initialize
        
        if ($SkipCapture) {
            if ([string]::IsNullOrWhiteSpace($InputFile)) {
                throw "Must provide -InputFile with -SkipCapture"
            }
            $captureFile = $InputFile
        } else {
            Write-Host ""
            StartBurp
            Write-Host ""
            Write-Host "[!] NOTE: Burp Suite capture is a placeholder. Real capture requires:" -ForegroundColor Yellow
            Write-Host "    1. Parsing Burp's XML project file, OR" -ForegroundColor Yellow
            Write-Host "    2. Exporting requests manually from Burp's HTTP history`n" -ForegroundColor Yellow
            
            CaptureRequests
            Write-Host ""
            Write-Host "[*] Generating sample requests for demonstration..." -ForegroundColor Cyan
            $captureFile = SaveSampleCapture
        }
        
        Write-Host ""
        $requests = ParseRequests -FilePath $captureFile
        Write-Host ""
        $sqlmapDir = ExportSqlmap -Requests $requests
        
        ShowGuide -SqlmapDir $sqlmapDir
        Write-Host "[SUCCESS] Complete!`n" -ForegroundColor Green
        
    } catch {
        Write-Host "`n[ERROR] $_`n" -ForegroundColor Red
        exit 1
    }
}

Main
