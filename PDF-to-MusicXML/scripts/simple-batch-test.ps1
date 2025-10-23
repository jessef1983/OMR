# Simple Batch Conversion Test
# Test Audiveris batch mode with multiple approaches

$ProjectRoot = "C:\Users\jessefrase\OneDrive - Church Communities International\Documents\GitHub\OMR\PDF-to-MusicXML"
$InputPdf = "2. War is Over Part 3 Trumpet.pdf"
$InputPath = Join-Path $ProjectRoot "input-pdfs\$InputPdf"
$OutputDir = Join-Path $ProjectRoot "output-musicxml"

Write-Host "=== Simple Batch Conversion Test ===" -ForegroundColor Cyan
Write-Host "Input: $InputPath" -ForegroundColor Yellow
Write-Host "Output Dir: $OutputDir" -ForegroundColor Yellow
Write-Host ""

# Ensure output directory exists
if (!(Test-Path $OutputDir)) {
    New-Item -ItemType Directory -Path $OutputDir -Force | Out-Null
}

$AudiverisExe = "C:\Program Files\Audiveris\Audiveris.exe"

Write-Host "Method 1: Basic batch export" -ForegroundColor Green
Push-Location $OutputDir

try {
    $StartTime = Get-Date
    $Process = Start-Process -FilePath $AudiverisExe -ArgumentList "-batch", "-export", "`"$InputPath`"" -Wait -PassThru -NoNewWindow
    $EndTime = Get-Date
    $Duration = $EndTime - $StartTime
    
    Write-Host "Process completed in $($Duration.TotalSeconds) seconds" -ForegroundColor Gray
    Write-Host "Exit code: $($Process.ExitCode)" -ForegroundColor Gray
    
    # Look for output files
    $OutputFiles = Get-ChildItem -Include "*.mxl", "*.xml", "*.musicxml" -ErrorAction SilentlyContinue
    if ($OutputFiles) {
        Write-Host "SUCCESS: Found output files:" -ForegroundColor Green
        foreach ($file in $OutputFiles) {
            $FileInfo = Get-Item $file.FullName
            Write-Host "  - $($file.Name)" -ForegroundColor White
            Write-Host "    Size: $($FileInfo.Length) bytes" -ForegroundColor Gray
            Write-Host "    Created: $($FileInfo.CreationTime)" -ForegroundColor Gray
        }
    } else {
        Write-Host "No output files found in: $OutputDir" -ForegroundColor Yellow
        
        # Try checking the input directory
        Write-Host ""
        Write-Host "Checking input directory for any new files..." -ForegroundColor Yellow
        Pop-Location
        Push-Location (Join-Path $ProjectRoot "input-pdfs")
        
        $InputFiles = Get-ChildItem -Include "*.mxl", "*.xml", "*.musicxml" | Where-Object { $_.CreationTime -gt $StartTime }
        if ($InputFiles) {
            Write-Host "Found new files in input directory:" -ForegroundColor Green
            foreach ($file in $InputFiles) {
                Write-Host "  - $($file.Name)" -ForegroundColor White
            }
        } else {
            Write-Host "No new files found" -ForegroundColor Gray
        }
    }
    
} catch {
    Write-Host "ERROR: $($_.Exception.Message)" -ForegroundColor Red
} finally {
    Pop-Location
}

Write-Host ""
Write-Host "=== Summary ===" -ForegroundColor Cyan
Write-Host "Batch conversion attempted with Audiveris" -ForegroundColor White
Write-Host "GUI method is proven to work for this PDF" -ForegroundColor Green
Write-Host "For reliable conversion, use: omr-launcher.ps1 -Action gui" -ForegroundColor Yellow