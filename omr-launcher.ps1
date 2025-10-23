# Quick launcher for OMR PDF-to-MusicXML project
# Use this script to easily access the project from anywhere

param(
    [Parameter(Mandatory=$false)]
    [string]$Action = "menu"
)

$ProjectRoot = "C:\Users\jessefrase\OneDrive - Church Communities International\Documents\GitHub\OMR\PDF-to-MusicXML"

Write-Host "=== OMR PDF-to-MusicXML Project ===" -ForegroundColor Cyan
Write-Host "Project Location: $ProjectRoot" -ForegroundColor Yellow
Write-Host ""

switch ($Action.ToLower()) {
    "menu" {
        Write-Host "Available Actions:" -ForegroundColor Green
        Write-Host "1. test     - Clean batch conversion (no temp files)" -ForegroundColor White
        Write-Host "2. gui      - Launch Audiveris GUI" -ForegroundColor White
        Write-Host "3. folder   - Open project folder" -ForegroundColor White
        Write-Host "4. input    - Open input-pdfs folder" -ForegroundColor White
        Write-Host "5. output   - Open output-musicxml folder" -ForegroundColor White
        Write-Host "6. musescore - Open MuseScore plugins folder" -ForegroundColor White
        Write-Host ""
        Write-Host "Usage: .\omr-launcher.ps1 -Action <action>" -ForegroundColor Gray
        Write-Host "Example: .\omr-launcher.ps1 -Action test" -ForegroundColor Gray
    }
    
    "test" {
        Write-Host "Running clean batch conversion..." -ForegroundColor Green
        & "$ProjectRoot\scripts\batch-convert.ps1"
    }
    
    "gui" {
        Write-Host "Launching Audiveris GUI..." -ForegroundColor Green
        $AudiverisExe = "C:\Program Files\Audiveris\Audiveris.exe"
        if (Test-Path $AudiverisExe) {
            Start-Process -FilePath $AudiverisExe
            Write-Host "Audiveris launched. Input PDFs are in: $ProjectRoot\input-pdfs" -ForegroundColor Yellow
        } else {
            Write-Host "[ERROR] Audiveris not found at: $AudiverisExe" -ForegroundColor Red
        }
    }
    
    "folder" {
        Write-Host "Opening project folder..." -ForegroundColor Green
        Start-Process -FilePath "explorer.exe" -ArgumentList $ProjectRoot
    }
    
    "input" {
        Write-Host "Opening input PDFs folder..." -ForegroundColor Green
        $InputFolder = Join-Path $ProjectRoot "input-pdfs"
        Start-Process -FilePath "explorer.exe" -ArgumentList $InputFolder
    }
    
    "output" {
        Write-Host "Opening output MusicXML folder..." -ForegroundColor Green
        $OutputFolder = Join-Path $ProjectRoot "output-musicxml"
        Start-Process -FilePath "explorer.exe" -ArgumentList $OutputFolder
    }
    
    "musescore" {
        Write-Host "Opening MuseScore plugins folder..." -ForegroundColor Green
        $MuseScoreFolder = "c:\github\Musescore\Plugins"
        if (Test-Path $MuseScoreFolder) {
            Start-Process -FilePath "explorer.exe" -ArgumentList $MuseScoreFolder
            Write-Host "Available brass fingering plugins:" -ForegroundColor Yellow
            Get-ChildItem -Path $MuseScoreFolder -Directory | Where-Object { $_.Name -like "*Babecka*" -or $_.Name -like "*Brass*" } | ForEach-Object {
                Write-Host "  - $($_.Name)" -ForegroundColor Gray
            }
        } else {
            Write-Host "[ERROR] MuseScore plugins folder not found at: $MuseScoreFolder" -ForegroundColor Red
        }
    }
    
    default {
        Write-Host "[ERROR] Unknown action: $Action" -ForegroundColor Red
        Write-Host "Use 'menu' to see available actions" -ForegroundColor Yellow
    }
}

Write-Host ""
Write-Host "=== Workflow Reminder ===" -ForegroundColor Cyan
Write-Host "PDF → Audiveris → MusicXML → MuseScore → Brass Fingerings" -ForegroundColor White