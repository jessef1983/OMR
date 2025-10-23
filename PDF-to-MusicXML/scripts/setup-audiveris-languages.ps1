# Setup Audiveris Language Models
# This script helps configure Audiveris with the necessary language models

Write-Host "=== Audiveris Language Setup ===" -ForegroundColor Cyan
Write-Host ""

# Find Audiveris executable
$AudiverisExe = $null
$AudiverisLocations = @(
    "C:\Program Files\Audiveris\Audiveris.exe",
    "C:\Program Files (x86)\Audiveris\Audiveris.exe"
)

foreach ($location in $AudiverisLocations) {
    if (Test-Path $location) {
        $AudiverisExe = $location
        Write-Host "[OK] Audiveris found: $location" -ForegroundColor Green
        break
    }
}

if (!$AudiverisExe) {
    Write-Host "❌ Audiveris not found!" -ForegroundColor Red
    Write-Host "Please ensure Audiveris is installed properly." -ForegroundColor Yellow
    exit 1
}

# Get Audiveris installation directory
$AudiverisDir = Split-Path $AudiverisExe -Parent
Write-Host "Audiveris directory: $AudiverisDir" -ForegroundColor Yellow

# Check for config directory
$ConfigDir = Join-Path $env:USERPROFILE ".audiveris"
Write-Host "Config directory: $ConfigDir" -ForegroundColor Yellow

if (!(Test-Path $ConfigDir)) {
    Write-Host "Creating Audiveris config directory..." -ForegroundColor Yellow
    New-Item -ItemType Directory -Path $ConfigDir -Force | Out-Null
}

Write-Host ""
Write-Host "=== Language Model Setup Instructions ===" -ForegroundColor Cyan
Write-Host ""
Write-Host "The 'collection of languages is empty' error occurs because Audiveris" -ForegroundColor White
Write-Host "needs to download language models for OCR (text recognition)." -ForegroundColor White
Write-Host ""
Write-Host "Here's how to fix it:" -ForegroundColor Yellow
Write-Host ""
Write-Host "1. Open Audiveris manually:" -ForegroundColor Green
Write-Host "   - Double-click: $AudiverisExe" -ForegroundColor Gray
Write-Host ""
Write-Host "2. Go to Tools → Options (or Edit → Preferences)" -ForegroundColor Green
Write-Host ""
Write-Host "3. Look for 'OCR' or 'Language' settings" -ForegroundColor Green
Write-Host ""
Write-Host "4. Download language packs:" -ForegroundColor Green
Write-Host "   - English (eng) - most important for music scores" -ForegroundColor Gray
Write-Host "   - Any other languages you need" -ForegroundColor Gray
Write-Host ""
Write-Host "5. Alternative: Check if Tesseract is properly installed" -ForegroundColor Green
Write-Host "   - Audiveris uses Tesseract OCR engine" -ForegroundColor Gray
Write-Host "   - Language files should be in Tesseract's tessdata folder" -ForegroundColor Gray
Write-Host ""

# Check for Tesseract installation
Write-Host "=== Checking Tesseract Installation ===" -ForegroundColor Cyan
$TesseractLocations = @(
    "C:\Program Files\Tesseract-OCR\tesseract.exe",
    "C:\Program Files (x86)\Tesseract-OCR\tesseract.exe",
    "${env:ProgramFiles}\Tesseract-OCR\tesseract.exe"
)

$TesseractFound = $false
foreach ($location in $TesseractLocations) {
    if (Test-Path $location) {
        Write-Host "[OK] Tesseract found: $location" -ForegroundColor Green
        $TesseractDir = Split-Path $location -Parent
        $TessDataDir = Join-Path $TesseractDir "tessdata"
        
        if (Test-Path $TessDataDir) {
            Write-Host "[OK] Tessdata directory found: $TessDataDir" -ForegroundColor Green
            $LangFiles = Get-ChildItem -Path $TessDataDir -Filter "*.traineddata" -ErrorAction SilentlyContinue
            if ($LangFiles) {
                Write-Host "Available language files:" -ForegroundColor Yellow
                foreach ($file in $LangFiles) {
                    Write-Host "  - $($file.BaseName)" -ForegroundColor Gray
                }
            } else {
                Write-Host "[WARNING] No language files found in tessdata directory" -ForegroundColor Yellow
            }
        } else {
            Write-Host "[WARNING] Tessdata directory not found" -ForegroundColor Yellow
        }
        $TesseractFound = $true
        break
    }
}

if (!$TesseractFound) {
    Write-Host "[WARNING] Tesseract not found - this might be the issue" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "To install Tesseract:" -ForegroundColor Green
    Write-Host "1. Download from: https://github.com/UB-Mannheim/tesseract/wiki" -ForegroundColor Gray
    Write-Host "2. Install with language packs (especially English)" -ForegroundColor Gray
    Write-Host "3. Restart Audiveris after installation" -ForegroundColor Gray
}

Write-Host ""
Write-Host "=== Quick Test ===" -ForegroundColor Cyan
Write-Host "After setting up languages, try this simple test:" -ForegroundColor White
Write-Host ""
Write-Host "1. Open Audiveris" -ForegroundColor Green
Write-Host "2. File → Open → Select a simple PDF score" -ForegroundColor Green  
Write-Host "3. If it opens without language errors, the setup worked!" -ForegroundColor Green
Write-Host ""

Write-Host "Press any key to launch Audiveris for configuration..." -ForegroundColor Yellow
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")

# Launch Audiveris
Write-Host "Launching Audiveris..." -ForegroundColor Green
Start-Process -FilePath $AudiverisExe