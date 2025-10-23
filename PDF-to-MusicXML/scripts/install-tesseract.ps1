# Install Tesseract OCR for Audiveris
# This script downloads and installs Tesseract with language packs

Write-Host "=== Installing Tesseract OCR for Audiveris ===" -ForegroundColor Cyan
Write-Host ""

# Check if we're running as administrator
$IsAdmin = ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole] "Administrator")

if (!$IsAdmin) {
    Write-Host "This script needs administrator privileges to install Tesseract." -ForegroundColor Yellow
    Write-Host "Please run PowerShell as Administrator and try again." -ForegroundColor Red
    Write-Host ""
    Write-Host "Alternative: Manual Installation" -ForegroundColor Green
    Write-Host "1. Go to: https://github.com/UB-Mannheim/tesseract/wiki" -ForegroundColor Gray
    Write-Host "2. Download the Windows installer" -ForegroundColor Gray
    Write-Host "3. Install with English language pack" -ForegroundColor Gray
    Write-Host "4. Restart Audiveris" -ForegroundColor Gray
    exit 1
}

# Download Tesseract installer
$TesseractUrl = "https://digi.bib.uni-mannheim.de/tesseract/tesseract-ocr-w64-setup-5.3.3.20231005.exe"
$InstallerPath = Join-Path $env:TEMP "tesseract-installer.exe"

Write-Host "Downloading Tesseract installer..." -ForegroundColor Yellow
try {
    Invoke-WebRequest -Uri $TesseractUrl -OutFile $InstallerPath -ErrorAction Stop
    Write-Host "[OK] Downloaded Tesseract installer" -ForegroundColor Green
} catch {
    Write-Host "[ERROR] Failed to download Tesseract: $($_.Exception.Message)" -ForegroundColor Red
    Write-Host ""
    Write-Host "Please download manually from:" -ForegroundColor Yellow
    Write-Host "https://github.com/UB-Mannheim/tesseract/wiki" -ForegroundColor Gray
    exit 1
}

# Install Tesseract
Write-Host ""
Write-Host "Installing Tesseract..." -ForegroundColor Yellow
Write-Host "This will open an installer - make sure to select English language pack!" -ForegroundColor Cyan

try {
    Start-Process -FilePath $InstallerPath -Wait -ErrorAction Stop
    Write-Host "[OK] Tesseract installation completed" -ForegroundColor Green
} catch {
    Write-Host "[ERROR] Installation failed: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}

# Verify installation
Write-Host ""
Write-Host "Verifying Tesseract installation..." -ForegroundColor Yellow

$TesseractLocations = @(
    "C:\Program Files\Tesseract-OCR\tesseract.exe",
    "C:\Program Files (x86)\Tesseract-OCR\tesseract.exe"
)

$TesseractFound = $false
foreach ($location in $TesseractLocations) {
    if (Test-Path $location) {
        Write-Host "[OK] Tesseract found: $location" -ForegroundColor Green
        
        # Check for English language pack
        $TessDataDir = Join-Path (Split-Path $location -Parent) "tessdata"
        $EngFile = Join-Path $TessDataDir "eng.traineddata"
        
        if (Test-Path $EngFile) {
            Write-Host "[OK] English language pack found" -ForegroundColor Green
        } else {
            Write-Host "[WARNING] English language pack not found" -ForegroundColor Yellow
            Write-Host "You may need to reinstall Tesseract with language packs" -ForegroundColor Yellow
        }
        
        $TesseractFound = $true
        break
    }
}

if (!$TesseractFound) {
    Write-Host "[ERROR] Tesseract installation not detected" -ForegroundColor Red
    Write-Host "Please try manual installation from:" -ForegroundColor Yellow
    Write-Host "https://github.com/UB-Mannheim/tesseract/wiki" -ForegroundColor Gray
    exit 1
}

# Clean up
if (Test-Path $InstallerPath) {
    Remove-Item $InstallerPath -Force
}

Write-Host ""
Write-Host "=== Installation Complete ===" -ForegroundColor Green
Write-Host ""
Write-Host "Next steps:" -ForegroundColor Cyan
Write-Host "1. Restart Audiveris completely" -ForegroundColor Yellow
Write-Host "2. Try opening a PDF file" -ForegroundColor Yellow
Write-Host "3. The 'languages collection empty' error should be gone" -ForegroundColor Yellow
Write-Host ""
Write-Host "If you still have issues:" -ForegroundColor White
Write-Host "- Check Tools > Options in Audiveris for OCR settings" -ForegroundColor Gray
Write-Host "- Ensure Audiveris can find Tesseract in PATH" -ForegroundColor Gray
Write-Host ""