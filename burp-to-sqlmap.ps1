<#
.SYNOPSIS
Convert Burp Suite captured requests to sqlmap format

.DESCRIPTION
Converts HTTP requests from Burp output files to sqlmap-compatible RAW HTTP format.
Saves each request as an individual .txt file ready for sqlmap testing.

.PARAMETER InputFile
Path to the Burp capture file (required)

.PARAMETER OutputDir
Directory to save sqlmap request files (default: sqlmap_requests subfolder)

.EXAMPLE
.\burp-to-sqlmap.ps1 -InputFile "captured-requests.txt"

#>

param(
    [Parameter(Mandatory=$true)]
    [string]$InputFile,
    
    [string]$OutputDir = ""
)

$ErrorActionPreference = "Stop"

# Configuration
if ([string]::IsNullOrWhiteSpace($OutputDir)) {
    $OutputDir = Join-Path (Split-Path $InputFile) "sqlmap_requests"
}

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
        if ($safe_url.Length -gt 30) {
            $url_part = $safe_url.Substring(0, 30)
        } else {
            $url_part = $safe_url
        }

        return "request_{0:D3}_{1}_{2}.txt" -f $this.RequestNumber, $method_short, $url_part
    }
}

function ParseBurpOutput {
    param([string]$InputFile)
    
    Write-Host "[*] Parsing Burp file: $InputFile" -ForegroundColor Cyan
    
    if (-not (Test-Path $InputFile)) {
        throw "File not found: $InputFile"
    }
    
    $content = Get-Content $InputFile -Raw
    $requests = @()
    $requestBlocks = $content -split '\[REQUEST #\d+\]'
    $requestNum = 1
    
    foreach ($block in $requestBlocks) {
        if ([string]::IsNullOrWhiteSpace($block)) { continue }
        
        $lines = $block -split "`n" | Where-Object { $_ -match '\S' }
        if ($lines.Count -lt 3) { continue }
        
        $request = New-Object HTTPRequest
        $request.RequestNumber = $requestNum
        $request.Headers = @{}
        $i = 0
        
        if ($lines[$i] -match "^METHOD:\s*(.+)") {
            $request.Method = $matches[1].Trim()
            $i++
        }
        
        if ($i -lt $lines.Count -and $lines[$i] -match "^URL:\s*(.+)") {
            $request.URL = $matches[1].Trim()
            $i++
        }
        
        if ($i -lt $lines.Count -and $lines[$i] -match "^PROTOCOL:\s*(.+)") {
            $request.Protocol = $matches[1].Trim()
            $i++
        }
        
        while ($i -lt $lines.Count -and $lines[$i] -notmatch "HEADERS:") {
            $i++
        }
        $i++
        
        while ($i -lt $lines.Count -and $lines[$i] -notmatch "BODY:") {
            if ($lines[$i] -match "^\s+([^:]+):\s*(.+)") {
                $hname = $matches[1].Trim()
                $hval = $matches[2].Trim()
                $request.Headers[$hname] = $hval
            }
            $i++
        }
        
        if ($i -lt $lines.Count -and $lines[$i] -match "BODY:") {
            $i++
            $bodyLines = @()
            while ($i -lt $lines.Count -and $lines[$i] -notmatch "^----") {
                if ($lines[$i] -ne "[No body]") {
                    $bodyLines += $lines[$i]
                }
                $i++
            }
            if ($bodyLines.Count -gt 0) {
                $request.Body = ($bodyLines -join "`n").Trim()
            }
        }
        
        if (-not [string]::IsNullOrWhiteSpace($request.Method)) {
            $requests += $request
            $requestNum++
        }
    }
    
    Write-Host "[+] Found $($requests.Count) requests" -ForegroundColor Green
    return $requests
}

function ExportRequests {
    param([array]$Requests)
    
    Write-Host "[*] Exporting sqlmap-ready files..." -ForegroundColor Cyan
    
    if (-not (Test-Path $OutputDir)) {
        New-Item -ItemType Directory -Path $OutputDir -Force | Out-Null
    }
    
    foreach ($request in $Requests) {
        $filename = $request.GetFilename()
        $filepath = Join-Path $OutputDir $filename
        
        $request.ToString() | Set-Content -Path $filepath -Encoding ASCII -NoNewline
        Write-Host "  [OK] $filename" -ForegroundColor Green
    }
    
    Write-Host "[+] Saved to: $OutputDir" -ForegroundColor Green
}

function Main {
    Write-Host "`nBurp to SQLMap Converter`n" -ForegroundColor Magenta
    
    try {
        $requests = ParseBurpOutput -InputFile $InputFile
        if ($requests.Count -eq 0) {
            throw "No requests parsed"
        }
        
        ExportRequests -Requests $requests
        
        Write-Host "`nSQLMap Usage Examples:" -ForegroundColor Cyan
        Write-Host "  sqlmap -r `"$OutputDir\request_001_*.txt`" --batch" -ForegroundColor White
        Write-Host "  sqlmap -r `"$OutputDir\request_001_*.txt`" --dbs" -ForegroundColor White
        Write-Host ""
        
    } catch {
        Write-Host "[ERROR] $_" -ForegroundColor Red
        exit 1
    }
}

Main
