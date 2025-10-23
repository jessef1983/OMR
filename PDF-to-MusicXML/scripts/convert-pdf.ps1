param(
    [Parameter(Mandatory=$true)]
    [string]$InputPdf,
    
    [Parameter(Mandatory=$false)]
    [ValidateSet("low", "medium", "high")]
    [string]$Quality = "medium",
    
    [Parameter(Mandatory=$false)]
    [ValidateSet("en", "de", "fr", "it", "es")]
    [string]$Language = "en",
    
    [Parameter(Mandatory=$false)]
    [string]$OutputDir = "output-musicxml"
)

<#
.SYNOPSIS
Converts a PDF sheet music file to MusicXML using Audiveris

.DESCRIPTION
This script uses Audiveris OMR (Optical Music Recognition) to convert PDF sheet music 
into MusicXML format. The output can then be imported into MuseScore or other music software.

.PARAMETER InputPdf
Path to the input PDF file (relative to input-pdfs folder or absolute path)

.PARAMETER Quality
Recognition quality level: low (fast), medium (balanced), high (accurate but slow)

.PARAMETER Language
Language for text recognition in the score

.PARAMETER OutputDir
Output directory for the generated MusicXML file

.EXAMPLE
.\convert-pdf.ps1 -InputPdf "sheet-music.pdf"

.EXAMPLE
.\convert-pdf.ps1 -InputPdf "input-pdfs\complex-score.pdf" -Quality "high" -Language "en"
#>

# Script directory
$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$ProjectRoot = Split-Path -Parent $ScriptDir

# Resolve input path
if ([System.IO.Path]::IsPathRooted($InputPdf)) {
    $InputPath = $InputPdf
} else {
    $InputPath = Join-Path $ProjectRoot "input-pdfs\$InputPdf"
}

# Check if input file exists
if (!(Test-Path $InputPath)) {
    Write-Error "Input PDF not found: $InputPath"
    Write-Host "Available PDFs in input-pdfs folder:"
    Get-ChildItem -Path (Join-Path $ProjectRoot "input-pdfs") -Filter "*.pdf" | ForEach-Object { "  - $($_.Name)" }
    exit 1
}

# Prepare output path
$OutputPath = Join-Path $ProjectRoot $OutputDir
if (!(Test-Path $OutputPath)) {
    New-Item -ItemType Directory -Path $OutputPath -Force | Out-Null
}

$BaseName = [System.IO.Path]::GetFileNameWithoutExtension($InputPdf)
$OutputFile = Join-Path $OutputPath "$BaseName.mxl"

Write-Host "=== PDF to MusicXML Conversion ===" -ForegroundColor Cyan
Write-Host "Input:  $InputPath" -ForegroundColor Yellow
Write-Host "Output: $OutputFile" -ForegroundColor Yellow
Write-Host "Quality: $Quality" -ForegroundColor Yellow
Write-Host "Language: $Language" -ForegroundColor Yellow
Write-Host ""

# Check if Audiveris is available
$AudiverisExe = $null
$AudiverisLocations = @(
    "audiveris",
    "C:\Program Files\Audiveris\Audiveris.exe",
    "C:\Program Files (x86)\Audiveris\Audiveris.exe"
)

foreach ($location in $AudiverisLocations) {
    try {
        if ($location -eq "audiveris") {
            $null = & $location -help 2>$null
        } else {
            $null = & $location -help 2>$null
        }
        if ($LASTEXITCODE -eq 0 -or (Test-Path $location)) {
            $AudiverisExe = $location
            Write-Host "✓ Audiveris found: $location" -ForegroundColor Green
            break
        }
    } catch {
        continue
    }
}

if (!$AudiverisExe) {
    Write-Host "❌ Audiveris not found!" -ForegroundColor Red
    Write-Host ""
    Write-Host "Please install Audiveris:" -ForegroundColor Yellow
    Write-Host "1. Download from: https://github.com/Audiveris/audiveris/releases" -ForegroundColor Gray
    Write-Host "2. Extract to C:\Program Files\Audiveris" -ForegroundColor Gray
    Write-Host "3. Add C:\Program Files\Audiveris\bin to your PATH environment variable" -ForegroundColor Gray
    Write-Host "4. Restart PowerShell and try again" -ForegroundColor Gray
    Write-Host ""
    Write-Host "Alternative: Run 'choco install audiveris' if you have Chocolatey" -ForegroundColor Gray
    exit 1
}

# Build Audiveris command
$AudiverisArgs = @(
    "-batch"
    "-export"
    "-output", $OutputFile
    $InputPath
)

# Add quality settings
switch ($Quality) {
    "low" { $AudiverisArgs += @("-option", "omr.defaultTargetDpi=150") }
    "medium" { $AudiverisArgs += @("-option", "omr.defaultTargetDpi=300") }
    "high" { $AudiverisArgs += @("-option", "omr.defaultTargetDpi=600") }
}

# Add language setting
$AudiverisArgs += @("-option", "omr.defaultLanguage=$Language")

Write-Host "Running Audiveris conversion..." -ForegroundColor Yellow
Write-Host "Command: $AudiverisExe $($AudiverisArgs -join ' ')" -ForegroundColor Gray
Write-Host ""

# Run conversion
$StartTime = Get-Date
try {
    & $AudiverisExe @AudiverisArgs
    $ExitCode = $LASTEXITCODE
    $EndTime = Get-Date
    $Duration = $EndTime - $StartTime
    
    if ($ExitCode -eq 0 -and (Test-Path $OutputFile)) {
        Write-Host "✅ Conversion completed successfully!" -ForegroundColor Green
        Write-Host "Duration: $($Duration.TotalSeconds.ToString('F1')) seconds" -ForegroundColor Green
        Write-Host "Output file: $OutputFile" -ForegroundColor Green
        Write-Host ""
        Write-Host "Next steps:" -ForegroundColor Cyan
        Write-Host "1. Open $OutputFile in MuseScore to review" -ForegroundColor White
        Write-Host "2. Edit and correct any recognition errors" -ForegroundColor White
        Write-Host "3. Export as needed (PDF, MIDI, etc.)" -ForegroundColor White
    } else {
        Write-Warning "Conversion may have failed (exit code: $ExitCode)"
        Write-Host "Check the Audiveris output above for error details"
    }
} catch {
    Write-Error "Error running Audiveris: $($_.Exception.Message)"
    exit 1
}

# Show file info
if (Test-Path $OutputFile) {
    $FileInfo = Get-Item $OutputFile
    Write-Host ""
    Write-Host "Generated file details:" -ForegroundColor Cyan
    Write-Host "  Size: $($FileInfo.Length) bytes" -ForegroundColor Gray
    Write-Host "  Created: $($FileInfo.CreationTime)" -ForegroundColor Gray
}