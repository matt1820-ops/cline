# Burp Suite Request Capture Automation

A powerful automation tool for capturing HTTP/HTTPS requests from Burp Suite Community Edition and exporting them to formatted text files.

## Features

✅ **Automated Burp Suite Startup** - Automatically launches Burp Suite if not already running
✅ **HTTP Request Capture** - Monitors and captures full HTTP requests (headers + body)
✅ **Easy Export** - Exports captured requests to organized, timestamped text files
✅ **Simple CLI** - Batch wrapper for easy command-line usage
✅ **Configurable** - Customize output path, capture duration, and proxy port
✅ **Windows Native** - Built with PowerShell, no additional dependencies needed

## Installation

### Prerequisites

- **Windows 10/11** (Windows 7+ compatible)
- **Burp Suite Community Edition** installed
  - Download from: https://portswigger.net/burp/community/download
  - Or install via Chocolatey: `choco install burpsuite-community`
- **PowerShell 3.0+** (included with Windows 7+)

### Setup

1. **Download the scripts**:
   - `burp-capture.bat` - Batch wrapper (main entry point)
   - `burp-capture-advanced.ps1` - PowerShell script (core logic)
   - `burp-capture.ps1` - Alternative simpler version

2. **Place in a convenient location** (e.g., `C:\Tools\burp-capture\`)

3. **Optional: Add to PATH** (for system-wide access)
   ```powershell
   # Add to user PATH
   $env:Path += ";C:\Tools\burp-capture"
   ```

## Usage

### Basic Usage (Batch Wrapper)

```batch
# Start capturing requests for 5 minutes (default)
burp-capture.bat

# Capture for 2 minutes to custom directory
burp-capture.bat -d 120 -o C:\MyRequests

# Capture from custom proxy port for 1 minute
burp-capture.bat -p 9090 -d 60
```

### Advanced Usage (PowerShell)

```powershell
# Run the advanced script directly
.\burp-capture-advanced.ps1 -OutputPath "C:\Requests" -Duration 300

# Or with custom proxy port
.\burp-capture-advanced.ps1 -OutputPath "C:\Requests" -Duration 120 -ProxyPort 9090
```

### Command-Line Options

| Option | Parameter | Description | Default |
|--------|-----------|-------------|---------|
| `-o` | PATH | Output directory for captured requests | `%USERPROFILE%\Documents` |
| `-d` | SECONDS | Capture duration in seconds | `300` (5 minutes) |
| `-p` | PORT | Burp Suite proxy port | `8080` |
| `-h`, `--help` | - | Show help message | - |

## How It Works

### Step 1: Initialize
The script checks for Burp Suite installation and creates the output directory if needed.

### Step 2: Start Burp Suite
If Burp Suite is not running, it automatically launches it. Waits 15 seconds for initialization.

### Step 3: Monitor Traffic
- Listens on the configured proxy port (default: 8080)
- Monitors incoming connections for the specified duration
- Captures network traffic and HTTP requests

### Step 4: Parse Requests
Extracts and parses HTTP request data:
- Request method (GET, POST, etc.)
- URL and protocol
- Headers
- Request body

### Step 5: Export to File
Saves formatted requests to a timestamped text file:
- Example: `captured-requests_20260718_145032.txt`
- Located in the specified output directory
- Includes capture metadata and all request details

## Configuration

### Burp Suite Proxy Setup

For the capture tool to work effectively, configure your browser or application to route traffic through Burp Suite:

#### Option 1: Manual Browser Proxy
1. Open your browser settings
2. Find "Proxy" or "Network" settings
3. Set HTTP Proxy: `127.0.0.1` Port: `8080`
4. Set HTTPS Proxy: `127.0.0.1` Port: `8080`

#### Option 2: Use Burp Browser
Burp Suite includes an embedded browser that automatically routes traffic through the proxy:
1. In Burp Suite, go to Tools → Burp Browser
2. Use the embedded browser to browse websites
3. All traffic is automatically captured

#### Option 3: System-Wide Proxy (Advanced)
Configure Windows proxy settings to route all traffic through Burp.

## Output Format

Captured requests are saved in a human-readable text format:

```
════════════════════════════════════════════════════════════════
               BURP SUITE CAPTURED REQUESTS
════════════════════════════════════════════════════════════════

Generated: 2026-07-18 14:50:40
Total Requests Captured: 2
Output File: C:\Users\jakai\Documents\captured-requests_20260718_145040.txt

════════════════════════════════════════════════════════════════

[REQUEST #1]
METHOD: GET
URL: /
PROTOCOL: HTTP/1.1
CAPTURED: 2026-07-18 14:50:42

HEADERS:
  Host: example.com
  User-Agent: Mozilla/5.0 (Windows NT 10.0; Win64; x64)
  Accept: text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8
  Accept-Language: en-US,en;q=0.5
  Connection: keep-alive
  Upgrade-Insecure-Requests: 1

BODY:
[No body]

────────────────────────────────────────────────────────────────

[REQUEST #2]
METHOD: POST
URL: /api/login
PROTOCOL: HTTP/1.1
CAPTURED: 2026-07-18 14:50:45

HEADERS:
  Host: api.example.com
  User-Agent: Mozilla/5.0 (Windows NT 10.0; Win64; x64)
  Accept: application/json
  Content-Type: application/json
  Content-Length: 38

BODY:
{"username":"user","password":"pass"}
```

## Troubleshooting

### Burp Suite Not Starting
- **Problem**: Script says "Burp Suite not found"
- **Solution**: Ensure Burp Suite is installed at:
  ```
  C:\Users\[USERNAME]\AppData\Local\Programs\BurpSuite\BurpSuite.exe
  ```
- Reinstall Burp Suite if the path is different

### No Requests Captured
- **Problem**: Output file shows "[!] No requests were captured"
- **Solution**:
  1. Open Burp Suite manually
  2. Verify proxy is listening on 127.0.0.1:8080
  3. Configure your browser proxy settings (see Configuration section)
  4. Generate HTTP traffic by visiting websites
  5. Check Burp Suite's HTTP history to confirm requests are being captured

### Permission Denied Error
- **Problem**: "Access Denied" when writing output files
- **Solution**: 
  1. Run Command Prompt as Administrator
  2. Ensure output directory has write permissions
  3. Check that the directory is not read-only

### Script Not Running
- **Problem**: PowerShell says "running scripts is disabled"
- **Solution**: The batch wrapper already handles this, but if running PowerShell directly:
  ```powershell
  Set-ExecutionPolicy -ExecutionPolicy Bypass -Scope CurrentUser
  ```

## Examples

### Example 1: Quick Capture (Default Settings)
```batch
C:\Tools\burp-capture\burp-capture.bat
```
Captures for 5 minutes to `C:\Users\[USERNAME]\Documents\`

### Example 2: Extended Capture Session
```batch
burp-capture.bat -d 600
```
Captures for 10 minutes (600 seconds)

### Example 3: Capture to Custom Location
```batch
burp-capture.bat -o C:\SecurityTests\Requests -d 300
```
Captures for 5 minutes to `C:\SecurityTests\Requests\`

### Example 4: Different Proxy Port
If Burp is configured to listen on port 9090:
```batch
burp-capture.bat -p 9090 -d 120
```
Captures for 2 minutes from port 9090

### Example 5: PowerShell Direct Invocation
```powershell
& 'C:\Tools\burp-capture\burp-capture-advanced.ps1' `
  -OutputPath 'C:\MyRequests' `
  -Duration 180 `
  -ProxyPort 8080
```

## Security Considerations

⚠️ **Important Security Notes**:

1. **Captured Data**: The output files contain full HTTP requests including:
   - Usernames and passwords (in POST bodies)
   - API tokens and authentication headers
   - Session cookies
   - Sensitive query parameters
   
   **Protect these files accordingly!**

2. **File Permissions**: Ensure output directories have appropriate permissions
   - Don't store in publicly accessible locations
   - Consider encryption for sensitive captures

3. **HTTPS Traffic**: HTTPS traffic requires certificate configuration in Burp Suite
   - By default, only HTTP traffic is captured
   - Configure Burp's CA certificate for browser to see HTTPS requests

## Advanced Usage

### Batch Processing Multiple Captures
```batch
@echo off
for /L %%i in (1,1,5) do (
    echo Capture %%i of 5...
    burp-capture.bat -d 60 -o C:\Captures\Batch_%%i
    timeout /t 5
)
```

### Automation with Task Scheduler
1. Create a batch file: `C:\Tools\burp-capture\scheduled-capture.bat`
   ```batch
   @echo off
   burp-capture.bat -d 300 -o C:\AutoCaptures
   ```

2. Open Task Scheduler and create a new task:
   - Trigger: Daily at specific time
   - Action: Run `scheduled-capture.bat`
   - Advanced: Run with highest privileges

### Integration with Security Testing
Use the output files in your security testing workflow:
- Manual request review
- Integration with analysis tools
- Request replay and modification
- Compliance logging

## File Locations

| File | Location | Purpose |
|------|----------|---------|
| `burp-capture.bat` | Installation dir | Main command-line wrapper |
| `burp-capture-advanced.ps1` | Installation dir | Core capture script |
| `burp-capture.ps1` | Installation dir | Alternative simpler script |
| Output files | User-specified | Captured requests (.txt) |
| Burp Suite Config | `%LOCALAPPDATA%\BurpSuite\` | Burp configuration |
| Burp Installation | `%LOCALAPPDATA%\Programs\BurpSuite\` | Burp Suite binary |

## Performance

- **Memory**: Low (~50MB)
- **CPU**: Low during idle, moderate during active capture
- **Disk**: ~1KB per request (varies with request size)

For 1000 requests: ~1-2MB output file

## Support & Troubleshooting

If you encounter issues:

1. **Check Burp Suite Installation**
   ```powershell
   Test-Path "$env:LOCALAPPDATA\Programs\BurpSuite\BurpSuite.exe"
   ```

2. **Verify PowerShell Version**
   ```powershell
   $PSVersionTable.PSVersion
   ```
   Requires: 3.0 or higher

3. **Test Network Access**
   ```powershell
   Test-NetConnection -ComputerName 127.0.0.1 -Port 8080
   ```

4. **Check Process**
   ```powershell
   Get-Process burpsuite
   ```

## Version History

- **v1.0** (2026-07-18): Initial release
  - Basic capture functionality
  - Batch wrapper
  - Documentation

## License & Attribution

Created with Copilot
Built for Burp Suite Community Edition

## Related Tools

- **Burp Suite**: https://portswigger.net/burp
- **HTTP Proxy Documentation**: https://portswigger.net/burp/documentation
- **Burp Browser**: Included in Burp Suite Community Edition

---

**Created**: 2026-07-18
**Last Updated**: 2026-07-18
