param(
    [Parameter(Mandatory=$false)]
    [ValidateSet("download", "chocolatey", "check")]
    [string]$Method = "check"
)

<#
.SYNOPSIS
Sets up Audiveris for PDF to MusicXML conversion

.DESCRIPTION
Helps install and configure Audiveris OMR software. Supports multiple installation methods.

.PARAMETER Method
Installation method: 'download' (manual), 'chocolatey' (package manager), 'check' (verify existing)

.EXAMPLE
.\setup-audiveris.ps1 -Method check

.EXAMPLE
.\setup-audiveris.ps1 -Method chocolatey
#>

Write-Host "=== Audiveris Setup ===" -ForegroundColor Cyan
Write-Host ""

# Check current status
function Test-Audiveris {
    try {
        $null = & audiveris -help 2>$null
        return $LASTEXITCODE -eq 0
    } catch {
        return $false
    }
}

# Check Java installation
function Test-Java {
    try {
        $javaVersion = & java -version 2>&1 | Select-String "version"
        if ($javaVersion -match '"(\d+)\.') {
            $majorVersion = [int]$Matches[1]
            return $majorVersion -ge 17
        } elseif ($javaVersion -match '"(\d+)"') {
            $majorVersion = [int]$Matches[1]
            return $majorVersion -ge 17
        }
        return $false
    } catch {
        return $false
    }
}

switch ($Method) {
    "check" {
        Write-Host "Checking system requirements..." -ForegroundColor Yellow
        
        # Check Java
        if (Test-Java) {
            Write-Host "✅ Java 17+ found" -ForegroundColor Green
        } else {
            Write-Host "❌ Java 17+ required but not found" -ForegroundColor Red
            Write-Host "   Download from: https://adoptium.net/" -ForegroundColor Gray
        }
        
        # Check Audiveris
        if (Test-Audiveris) {
            Write-Host "✅ Audiveris found and working" -ForegroundColor Green
            
            # Get version info
            try {
                $versionOutput = & audiveris -version 2>$null
                Write-Host "   Version: $versionOutput" -ForegroundColor Gray
            } catch {
                Write-Host "   Version: Unknown" -ForegroundColor Gray
            }
            
            Write-Host ""
            Write-Host "🎉 System ready for PDF conversion!" -ForegroundColor Green
            Write-Host "   Run: .\scripts\convert-pdf.ps1 -InputPdf 'your-file.pdf'" -ForegroundColor Cyan
        } else {
            Write-Host "❌ Audiveris not found" -ForegroundColor Red
            Write-Host ""
            Write-Host "Installation options:" -ForegroundColor Yellow
            Write-Host "1. Chocolatey (recommended): .\setup-audiveris.ps1 -Method chocolatey" -ForegroundColor Gray
            Write-Host "2. Manual download: .\setup-audiveris.ps1 -Method download" -ForegroundColor Gray
        }
    }
    
    "chocolatey" {
        Write-Host "Installing via Chocolatey..." -ForegroundColor Yellow
        
        # Check if Chocolatey is available
        try {
            $null = & choco --version 2>$null
            if ($LASTEXITCODE -ne 0) {
                throw "Chocolatey not found"
            }
        } catch {
            Write-Host "❌ Chocolatey not found" -ForegroundColor Red
            Write-Host ""
            Write-Host "Install Chocolatey first:" -ForegroundColor Yellow
            Write-Host "Set-ExecutionPolicy Bypass -Scope Process -Force; [System.Net.ServicePointManager]::SecurityProtocol = [System.Net.ServicePointManager]::SecurityProtocol -bor 3072; iex ((New-Object System.Net.WebClient).DownloadString('https://community.chocolatey.org/install.ps1'))" -ForegroundColor Gray
            exit 1
        }
        
        Write-Host "Installing Java (if needed)..." -ForegroundColor Yellow
        if (!(Test-Java)) {
            & choco install openjdk17 -y
        }
        
        Write-Host "Installing Audiveris..." -ForegroundColor Yellow
        & choco install audiveris -y
        
        # Refresh environment
        $env:Path = [System.Environment]::GetEnvironmentVariable("Path","Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path","User")
        
        # Verify installation
        if (Test-Audiveris) {
            Write-Host "✅ Audiveris installed successfully!" -ForegroundColor Green
        } else {
            Write-Host "❌ Installation may have failed" -ForegroundColor Red
            Write-Host "   Try restarting PowerShell and run: .\setup-audiveris.ps1 -Method check" -ForegroundColor Gray
        }
    }
    
    "download" {
        Write-Host "Manual installation instructions:" -ForegroundColor Yellow
        Write-Host ""
        
        # Check Java first
        if (!(Test-Java)) {
            Write-Host "1. Install Java 17+ from: https://adoptium.net/" -ForegroundColor Cyan
            Write-Host "   Download and run the Windows installer" -ForegroundColor Gray
            Write-Host ""
        }
        
        Write-Host "2. Download Audiveris:" -ForegroundColor Cyan
        Write-Host "   • Go to: https://github.com/Audiveris/audiveris/releases" -ForegroundColor Gray
        Write-Host "   • Download: audiveris-x.x.x-windows.zip" -ForegroundColor Gray
        Write-Host "   • Extract to: C:\Program Files\Audiveris" -ForegroundColor Gray
        Write-Host ""
        
        Write-Host "3. Add to PATH:" -ForegroundColor Cyan
        Write-Host "   • Open System Properties → Environment Variables" -ForegroundColor Gray
        Write-Host "   • Add C:\Program Files\Audiveris\bin to PATH" -ForegroundColor Gray
        Write-Host "   • Restart PowerShell" -ForegroundColor Gray
        Write-Host ""
        
        Write-Host "4. Verify installation:" -ForegroundColor Cyan
        Write-Host "   .\setup-audiveris.ps1 -Method check" -ForegroundColor Gray
        
        # Try to open the download page
        try {
            Start-Process "https://github.com/Audiveris/audiveris/releases"
        } catch {
            Write-Host "   (Could not auto-open browser)" -ForegroundColor Gray
        }
    }
}

Write-Host ""
Write-Host "For help and documentation:" -ForegroundColor Cyan
Write-Host "• Audiveris Wiki: https://audiveris.github.io/audiveris/" -ForegroundColor Gray
Write-Host "• Project README: .\README.md" -ForegroundColor Gray