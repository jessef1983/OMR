param(
    [Parameter(Mandatory=$true)]
    [string]$InputPdf,
    
    [Parameter(Mandatory=$false)]
    [ValidateSet("low", "medium", "high")]
    [string]$Quality = "medium",
    
    [Parameter(Mandatory=$false)]
    [string]$OutputDir = "output-musicxml"
)

<#
.SYNOPSIS
Converts a PDF sheet music file to MusicXML using Audiveris

.DESCRIPTION
This script uses Audiveris OMR to convert PDF sheet music into MusicXML format.

.PARAMETER InputPdf
Path to the input PDF file

.PARAMETER Quality
Recognition quality level: low, medium, high

.PARAMETER OutputDir
Output directory for the generated MusicXML file

.EXAMPLE
.\convert-pdf.ps1 -InputPdf "sheet-music.pdf"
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
    Write-Host "❌ Input PDF not found: $InputPath" -ForegroundColor Red
    Write-Host "Available PDFs in input-pdfs folder:" -ForegroundColor Yellow
    Get-ChildItem -Path (Join-Path $ProjectRoot "input-pdfs") -Filter "*.pdf" -ErrorAction SilentlyContinue | ForEach-Object { Write-Host "  - $($_.Name)" -ForegroundColor Gray }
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
        Write-Host "✓ Audiveris found: $location" -ForegroundColor Green
        break
    }
}

if (!$AudiverisExe) {
    Write-Host "❌ Audiveris not found!" -ForegroundColor Red
    Write-Host "Please ensure Audiveris is installed in C:\Program Files\Audiveris\" -ForegroundColor Yellow
    exit 1
}

# Build Audiveris command
Write-Host "Running Audiveris conversion..." -ForegroundColor Yellow
Write-Host ""

# Run conversion
$StartTime = Get-Date
try {
    # Simple command without complex arguments first
    $Command = "`"$AudiverisExe`" -batch -export `"$InputPath`""
    Write-Host "Command: $Command" -ForegroundColor Gray
    
    # Use Invoke-Expression for complex command
    Invoke-Expression $Command
    
    $ExitCode = $LASTEXITCODE
    $EndTime = Get-Date
    $Duration = $EndTime - $StartTime
    
    # Check for output files in current directory
    $PossibleOutputs = @(
        (Join-Path (Get-Location) "$BaseName.mxl"),
        (Join-Path (Get-Location) "$BaseName.xml"),
        $OutputFile
    )
    
    $FoundOutput = $null
    foreach ($output in $PossibleOutputs) {
        if (Test-Path $output) {
            $FoundOutput = $output
            break
        }
    }
    
    if ($FoundOutput) {
        # Move to correct output folder if needed
        if ($FoundOutput -ne $OutputFile) {
            Move-Item $FoundOutput $OutputFile -Force
        }
        
        Write-Host "✅ Conversion completed successfully!" -ForegroundColor Green
        Write-Host "Duration: $($Duration.TotalSeconds.ToString('F1')) seconds" -ForegroundColor Green
        Write-Host "Output file: $OutputFile" -ForegroundColor Green
        Write-Host ""
        Write-Host "Next steps:" -ForegroundColor Cyan
        Write-Host "1. Open $OutputFile in MuseScore to review" -ForegroundColor White
        Write-Host "2. Edit and correct any recognition errors" -ForegroundColor White
        Write-Host "3. Apply your brass fingering plugins!" -ForegroundColor White
    } else {
        Write-Host "⚠️  Conversion completed but output file not found" -ForegroundColor Yellow
        Write-Host "Check current directory for generated files" -ForegroundColor Gray
        Get-ChildItem -Filter "*$BaseName*" | ForEach-Object { Write-Host "  Found: $($_.Name)" -ForegroundColor Gray }
    }
} catch {
    Write-Host "❌ Error running Audiveris: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}

# Show file info if successful
if (Test-Path $OutputFile) {
    $FileInfo = Get-Item $OutputFile
    Write-Host ""
    Write-Host "Generated file details:" -ForegroundColor Cyan
    Write-Host "  Size: $($FileInfo.Length) bytes" -ForegroundColor Gray
    Write-Host "  Created: $($FileInfo.CreationTime)" -ForegroundColor Gray
}