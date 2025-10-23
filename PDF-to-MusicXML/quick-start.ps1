#!/usr/bin/env pwsh
<#
.SYNOPSIS
Quick start guide for PDF to MusicXML conversion

.DESCRIPTION
Interactive setup and conversion guide for new users
#>

Write-Host @"
  ╔═══════════════════════════════════════╗
  ║    PDF to MusicXML Converter          ║
  ║    Powered by Audiveris               ║
  ╚═══════════════════════════════════════╝
"@ -ForegroundColor Cyan

Write-Host ""
Write-Host "Welcome! This tool converts PDF sheet music to MusicXML format." -ForegroundColor Yellow
Write-Host ""

# Check if this is first run
$SetupScript = Join-Path $PSScriptRoot "scripts\setup-audiveris.ps1"
$ConvertScript = Join-Path $PSScriptRoot "scripts\convert-pdf.ps1"
$BatchScript = Join-Path $PSScriptRoot "scripts\convert-all-pdfs.ps1"
$InputDir = Join-Path $PSScriptRoot "input-pdfs"

Write-Host "Step 1: System Check" -ForegroundColor Green
Write-Host "Checking if Audiveris is installed..." -ForegroundColor Gray

# Run setup check
& $SetupScript -Method check

Write-Host ""
Write-Host "Step 2: Add PDF Files" -ForegroundColor Green

# Check for PDFs
$PdfCount = (Get-ChildItem -Path $InputDir -Filter "*.pdf" -ErrorAction SilentlyContinue).Count

if ($PdfCount -eq 0) {
    Write-Host "No PDF files found in input-pdfs folder." -ForegroundColor Yellow
    Write-Host "Please copy your PDF sheet music files to:" -ForegroundColor Gray
    Write-Host "  $InputDir" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "Press Enter to open the input folder..." -ForegroundColor Yellow
    Read-Host
    
    try {
        Invoke-Item $InputDir
    } catch {
        Write-Host "Could not open folder automatically." -ForegroundColor Red
    }
    
    Write-Host "After adding PDFs, run this script again or use:" -ForegroundColor Gray
    Write-Host "  .\scripts\convert-all-pdfs.ps1" -ForegroundColor Cyan
    exit 0
} else {
    Write-Host "Found $PdfCount PDF file(s) ready for conversion:" -ForegroundColor Green
    Get-ChildItem -Path $InputDir -Filter "*.pdf" | ForEach-Object {
        Write-Host "  📄 $($_.Name)" -ForegroundColor Gray
    }
}

Write-Host ""
Write-Host "Step 3: Choose Conversion Method" -ForegroundColor Green
Write-Host ""
Write-Host "Options:" -ForegroundColor Yellow
Write-Host "  [1] Convert all PDFs (batch mode)" -ForegroundColor Cyan
Write-Host "  [2] Convert single PDF (choose file)" -ForegroundColor Cyan
Write-Host "  [3] Advanced options" -ForegroundColor Cyan
Write-Host "  [Q] Quit" -ForegroundColor Gray
Write-Host ""

$Choice = Read-Host "Enter your choice (1-3, Q)"

switch ($Choice.ToLower()) {
    "1" {
        Write-Host ""
        Write-Host "Starting batch conversion..." -ForegroundColor Green
        & $BatchScript -Quality "medium"
    }
    
    "2" {
        Write-Host ""
        Write-Host "Available PDF files:" -ForegroundColor Yellow
        $PdfFiles = Get-ChildItem -Path $InputDir -Filter "*.pdf"
        for ($i = 0; $i -lt $PdfFiles.Count; $i++) {
            Write-Host "  [$($i+1)] $($PdfFiles[$i].Name)" -ForegroundColor Cyan
        }
        Write-Host ""
        
        $FileChoice = Read-Host "Select file number (1-$($PdfFiles.Count))"
        
        try {
            $SelectedIndex = [int]$FileChoice - 1
            if ($SelectedIndex -ge 0 -and $SelectedIndex -lt $PdfFiles.Count) {
                $SelectedFile = $PdfFiles[$SelectedIndex].Name
                Write-Host ""
                Write-Host "Converting: $SelectedFile" -ForegroundColor Green
                & $ConvertScript -InputPdf $SelectedFile -Quality "medium"
            } else {
                Write-Host "Invalid selection." -ForegroundColor Red
            }
        } catch {
            Write-Host "Invalid input." -ForegroundColor Red
        }
    }
    
    "3" {
        Write-Host ""
        Write-Host "Advanced Options:" -ForegroundColor Yellow
        Write-Host ""
        Write-Host "Quality levels:" -ForegroundColor Cyan
        Write-Host "  • low    - Fast conversion, lower accuracy" -ForegroundColor Gray
        Write-Host "  • medium - Balanced speed and accuracy (default)" -ForegroundColor Gray
        Write-Host "  • high   - Slower but more accurate recognition" -ForegroundColor Gray
        Write-Host ""
        
        $Quality = Read-Host "Quality level (low/medium/high) [medium]"
        if ([string]::IsNullOrWhiteSpace($Quality)) { $Quality = "medium" }
        
        Write-Host ""
        Write-Host "Language for text recognition:" -ForegroundColor Cyan
        Write-Host "  • en - English (default)" -ForegroundColor Gray
        Write-Host "  • de - German" -ForegroundColor Gray
        Write-Host "  • fr - French" -ForegroundColor Gray
        Write-Host "  • it - Italian" -ForegroundColor Gray
        Write-Host "  • es - Spanish" -ForegroundColor Gray
        
        $Language = Read-Host "Language (en/de/fr/it/es) [en]"
        if ([string]::IsNullOrWhiteSpace($Language)) { $Language = "en" }
        
        Write-Host ""
        Write-Host "Starting conversion with quality=$Quality, language=$Language" -ForegroundColor Green
        & $BatchScript -Quality $Quality -Language $Language
    }
    
    "q" {
        Write-Host "Goodbye!" -ForegroundColor Yellow
        exit 0
    }
    
    default {
        Write-Host "Invalid choice. Exiting." -ForegroundColor Red
        exit 1
    }
}

Write-Host ""
Write-Host "Conversion complete!" -ForegroundColor Green
Write-Host ""
Write-Host "Next steps:" -ForegroundColor Cyan
Write-Host "1. Check the output-musicxml folder for results" -ForegroundColor White
Write-Host "2. Open MusicXML files in MuseScore" -ForegroundColor White
Write-Host "3. Apply your brass fingering plugins!" -ForegroundColor White
Write-Host ""
Write-Host "For more options, see the scripts in the scripts/ folder." -ForegroundColor Gray