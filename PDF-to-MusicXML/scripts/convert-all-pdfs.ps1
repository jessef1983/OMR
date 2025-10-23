param(
    [Parameter(Mandatory=$false)]
    [ValidateSet("low", "medium", "high")]
    [string]$Quality = "medium",
    
    [Parameter(Mandatory=$false)]
    [ValidateSet("en", "de", "fr", "it", "es")]
    [string]$Language = "en",
    
    [Parameter(Mandatory=$false)]
    [switch]$Force
)

<#
.SYNOPSIS
Converts all PDF files in the input-pdfs folder to MusicXML

.DESCRIPTION
Batch processes all PDF files using Audiveris OMR to generate MusicXML files.
Skips files that already have corresponding MusicXML output unless -Force is used.

.PARAMETER Quality
Recognition quality level for all conversions

.PARAMETER Language
Language for text recognition

.PARAMETER Force
Overwrite existing MusicXML files

.EXAMPLE
.\convert-all-pdfs.ps1

.EXAMPLE
.\convert-all-pdfs.ps1 -Quality "high" -Force
#>

# Script setup
$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$ProjectRoot = Split-Path -Parent $ScriptDir
$InputDir = Join-Path $ProjectRoot "input-pdfs"
$OutputDir = Join-Path $ProjectRoot "output-musicxml"

Write-Host "=== Batch PDF to MusicXML Conversion ===" -ForegroundColor Cyan
Write-Host "Input folder: $InputDir" -ForegroundColor Yellow
Write-Host "Output folder: $OutputDir" -ForegroundColor Yellow
Write-Host "Quality: $Quality" -ForegroundColor Yellow
Write-Host "Language: $Language" -ForegroundColor Yellow
Write-Host ""

# Check input directory
if (!(Test-Path $InputDir)) {
    Write-Error "Input directory not found: $InputDir"
    exit 1
}

# Get all PDF files
$PdfFiles = Get-ChildItem -Path $InputDir -Filter "*.pdf"

if ($PdfFiles.Count -eq 0) {
    Write-Warning "No PDF files found in $InputDir"
    Write-Host "Please place PDF files in the input-pdfs folder and try again."
    exit 0
}

Write-Host "Found $($PdfFiles.Count) PDF file(s):" -ForegroundColor Green
$PdfFiles | ForEach-Object { Write-Host "  - $($_.Name)" -ForegroundColor Gray }
Write-Host ""

# Create output directory
if (!(Test-Path $OutputDir)) {
    New-Item -ItemType Directory -Path $OutputDir -Force | Out-Null
}

# Process each PDF
$Successful = 0
$Skipped = 0
$Failed = 0
$TotalStartTime = Get-Date

foreach ($Pdf in $PdfFiles) {
    $BaseName = [System.IO.Path]::GetFileNameWithoutExtension($Pdf.Name)
    $ExpectedOutput = Join-Path $OutputDir "$BaseName.mxl"
    
    # Check if output already exists
    if ((Test-Path $ExpectedOutput) -and !$Force) {
        Write-Host "⏭️  Skipping $($Pdf.Name) (output already exists)" -ForegroundColor Yellow
        $Skipped++
        continue
    }
    
    Write-Host "🎵 Processing: $($Pdf.Name)" -ForegroundColor Cyan
    
    try {
        # Call the single conversion script
        $ConvertScript = Join-Path $ScriptDir "convert-pdf.ps1"
        & $ConvertScript -InputPdf $Pdf.Name -Quality $Quality -Language $Language
        
        if ($LASTEXITCODE -eq 0 -and (Test-Path $ExpectedOutput)) {
            $Successful++
            Write-Host "✅ Completed: $($Pdf.Name)" -ForegroundColor Green
        } else {
            $Failed++
            Write-Host "❌ Failed: $($Pdf.Name)" -ForegroundColor Red
        }
    } catch {
        $Failed++
        Write-Host "❌ Error processing $($Pdf.Name): $($_.Exception.Message)" -ForegroundColor Red
    }
    
    Write-Host ("-" * 50) -ForegroundColor Gray
}

# Summary
$TotalEndTime = Get-Date
$TotalDuration = $TotalEndTime - $TotalStartTime

Write-Host ""
Write-Host "=== Conversion Summary ===" -ForegroundColor Cyan
Write-Host "✅ Successful: $Successful" -ForegroundColor Green
Write-Host "⏭️  Skipped: $Skipped" -ForegroundColor Yellow
Write-Host "❌ Failed: $Failed" -ForegroundColor Red
Write-Host "Total time: $($TotalDuration.TotalMinutes.ToString('F1')) minutes" -ForegroundColor Gray
Write-Host ""

if ($Successful -gt 0) {
    Write-Host "Generated MusicXML files:" -ForegroundColor Green
    Get-ChildItem -Path $OutputDir -Filter "*.mxl" | ForEach-Object {
        Write-Host "  📄 $($_.Name)" -ForegroundColor Gray
    }
    Write-Host ""
    Write-Host "Next steps:" -ForegroundColor Cyan
    Write-Host "1. Open MusicXML files in MuseScore for review" -ForegroundColor White
    Write-Host "2. Correct any OCR recognition errors" -ForegroundColor White
    Write-Host "3. Apply brass fingerings using your plugins!" -ForegroundColor White
}

if ($Failed -gt 0) {
    Write-Host ""
    Write-Host "⚠️  Some conversions failed. Common solutions:" -ForegroundColor Yellow
    Write-Host "  - Ensure PDFs contain clear, high-resolution sheet music" -ForegroundColor Gray
    Write-Host "  - Try different quality settings (-Quality high)" -ForegroundColor Gray
    Write-Host "  - Check Audiveris documentation for troubleshooting" -ForegroundColor Gray
}