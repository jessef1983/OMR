# Clean Batch Conversion Script
# Converts PDF to MusicXML and optionally cleans up intermediate files
#
# Usage:
#   .\batch-convert.ps1                                    # Clean conversion (default)
#   .\batch-convert.ps1 -KeepIntermediateFiles            # Keep .omr and .log files
#   .\batch-convert.ps1 -InputPdf "my-score.pdf"          # Convert specific PDF

param(
    [string]$InputPdf = "2. War is Over Part 3 Trumpet.pdf",
    [switch]$KeepIntermediateFiles = $false
)

$ProjectRoot = "C:\Users\jessefrase\OneDrive - Church Communities International\Documents\GitHub\OMR\PDF-to-MusicXML"
$InputDir = Join-Path $ProjectRoot "input-pdfs"
$OutputDir = Join-Path $ProjectRoot "output-musicxml"
$InputPath = Join-Path $InputDir $InputPdf

Write-Host "=== Audiveris Batch Conversion (Clean Version) ===" -ForegroundColor Cyan
if ($KeepIntermediateFiles) {
    Write-Host "Mode: Keeping intermediate files (.omr, .log)" -ForegroundColor Yellow
} else {
    Write-Host "Mode: Clean conversion (removing .omr and .log files)" -ForegroundColor Yellow
}
Write-Host ""

# Verify setup
if (!(Test-Path $InputPath)) {
    Write-Host "[ERROR] PDF not found: $InputPath" -ForegroundColor Red
    Write-Host "Available PDFs:" -ForegroundColor Yellow
    Get-ChildItem -Path $InputDir -Filter "*.pdf" | ForEach-Object { Write-Host "  - $($_.Name)" -ForegroundColor Gray }
    exit 1
}

$AudiverisExe = "C:\Program Files\Audiveris\Audiveris.exe"
if (!(Test-Path $AudiverisExe)) {
    Write-Host "[ERROR] Audiveris not found: $AudiverisExe" -ForegroundColor Red
    exit 1
}

# Ensure output directory exists
if (!(Test-Path $OutputDir)) {
    New-Item -ItemType Directory -Path $OutputDir -Force | Out-Null
}

$BaseName = [System.IO.Path]::GetFileNameWithoutExtension($InputPdf)
$ExpectedMxl = Join-Path $InputDir "$BaseName.mxl"
$ExpectedOmr = Join-Path $InputDir "$BaseName.omr"
$FinalMusicXml = Join-Path $OutputDir "$BaseName.musicxml"

Write-Host "[OK] Input PDF: $InputPath" -ForegroundColor Green
Write-Host "[OK] Audiveris: $AudiverisExe" -ForegroundColor Green
Write-Host ""

# Remove any existing output files to ensure fresh conversion
if (Test-Path $ExpectedMxl) {
    Remove-Item $ExpectedMxl -Force
    Write-Host "Removed existing MXL file" -ForegroundColor Gray
}
if (Test-Path $ExpectedOmr) {
    Remove-Item $ExpectedOmr -Force
    Write-Host "Removed existing OMR file" -ForegroundColor Gray
}
if (Test-Path $FinalMusicXml) {
    Remove-Item $FinalMusicXml -Force
    Write-Host "Removed existing MusicXML file" -ForegroundColor Gray
}

Write-Host "Running Audiveris batch conversion..." -ForegroundColor Yellow
Write-Host "Command: `"$AudiverisExe`" -batch -export `"$InputPath`"" -ForegroundColor Gray
Write-Host ""

try {
    $StartTime = Get-Date
    
    # Run Audiveris batch conversion
    $Process = Start-Process -FilePath $AudiverisExe -ArgumentList "-batch", "-export", "`"$InputPath`"" -Wait -PassThru -NoNewWindow
    
    $EndTime = Get-Date
    $Duration = $EndTime - $StartTime
    
    Write-Host "Conversion completed in $([math]::Round($Duration.TotalSeconds, 1)) seconds" -ForegroundColor Gray
    Write-Host "Exit code: $($Process.ExitCode)" -ForegroundColor Gray
    Write-Host ""
    
    if ($Process.ExitCode -eq 0) {
        Write-Host "[SUCCESS] Audiveris completed without errors" -ForegroundColor Green
        
        # Check for output files in input directory (where Audiveris puts them)
        if (Test-Path $ExpectedMxl) {
            $MxlInfo = Get-Item $ExpectedMxl
            Write-Host "[FOUND] Compressed MXL: $ExpectedMxl" -ForegroundColor Green
            Write-Host "  Size: $($MxlInfo.Length) bytes" -ForegroundColor Gray
            Write-Host "  Created: $($MxlInfo.CreationTime)" -ForegroundColor Gray
            
            # Convert MXL to MusicXML
            Write-Host "[CONVERTING] MXL to MusicXML format..." -ForegroundColor Yellow
            
            try {
                # Load the MXL conversion script and execute it
                $ConvertScript = Join-Path (Split-Path $PSScriptRoot -Parent) "scripts\convert-mxl-to-xml.ps1"
                & $ConvertScript -InputMxlPath $ExpectedMxl -OutputMusicXmlPath $FinalMusicXml
                
                if (Test-Path $FinalMusicXml) {
                    $XmlInfo = Get-Item $FinalMusicXml
                    Write-Host "[SUCCESS] Created MusicXML: $FinalMusicXml" -ForegroundColor Green
                    Write-Host "  Uncompressed size: $($XmlInfo.Length) bytes" -ForegroundColor Gray
                    
                    # Remove the intermediate MXL file (with retry for file locks)
                    $RetryCount = 0
                    $MaxRetries = 3
                    while ($RetryCount -lt $MaxRetries) {
                        try {
                            Remove-Item $ExpectedMxl -Force -ErrorAction Stop
                            Write-Host "[CLEANED] Removed intermediate MXL file" -ForegroundColor Gray
                            break
                        } catch {
                            $RetryCount++
                            if ($RetryCount -lt $MaxRetries) {
                                Start-Sleep -Seconds 1
                            } else {
                                Write-Host "[WARNING] Could not remove MXL file (file may be locked)" -ForegroundColor Yellow
                            }
                        }
                    }
                } else {
                    Write-Host "[ERROR] MusicXML conversion failed" -ForegroundColor Red
                    # Fallback: move MXL file as-is
                    $FallbackPath = Join-Path $OutputDir "$BaseName.mxl"
                    Move-Item -Path $ExpectedMxl -Destination $FallbackPath -Force
                    Write-Host "[FALLBACK] Moved MXL file to: $FallbackPath" -ForegroundColor Yellow
                }
            } catch {
                Write-Host "[ERROR] Conversion error: $($_.Exception.Message)" -ForegroundColor Red
                # Fallback: move MXL file as-is
                $FallbackPath = Join-Path $OutputDir "$BaseName.mxl"
                Move-Item -Path $ExpectedMxl -Destination $FallbackPath -Force
                Write-Host "[FALLBACK] Moved MXL file to: $FallbackPath" -ForegroundColor Yellow
            }
        } else {
            Write-Host "[WARNING] No MXL file found at: $ExpectedMxl" -ForegroundColor Yellow
        }
        
        # Handle intermediate files based on user preference
        if (Test-Path $ExpectedOmr) {
            if ($KeepIntermediateFiles) {
                $OmrInfo = Get-Item $ExpectedOmr
                Write-Host "[KEPT] OMR project: $($OmrInfo.Name) ($($OmrInfo.Length) bytes)" -ForegroundColor Gray
            } else {
                Remove-Item $ExpectedOmr -Force
                Write-Host "[CLEANED] Removed OMR project file" -ForegroundColor Gray
            }
        }
        
        # Handle log files
        $LogFiles = Get-ChildItem -Path $InputDir -Filter "$BaseName*.log" -ErrorAction SilentlyContinue
        if ($LogFiles) {
            if ($KeepIntermediateFiles) {
                $LatestLog = $LogFiles | Sort-Object CreationTime -Descending | Select-Object -First 1
                Write-Host "[KEPT] Latest log: $($LatestLog.Name)" -ForegroundColor Gray
            } else {
                foreach ($log in $LogFiles) {
                    Remove-Item $log.FullName -Force
                }
                Write-Host "[CLEANED] Removed $($LogFiles.Count) log file(s)" -ForegroundColor Gray
            }
        }
        
    } else {
        Write-Host "[ERROR] Audiveris failed with exit code: $($Process.ExitCode)" -ForegroundColor Red
    }
    
} catch {
    Write-Host "[ERROR] Conversion failed: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}

# Final summary
Write-Host ""
Write-Host "=== Conversion Summary ===" -ForegroundColor Cyan

# Check for MusicXML output first, then fallback to MXL
if (Test-Path $FinalMusicXml) {
    $OutputInfo = Get-Item $FinalMusicXml
    Write-Host "[SUCCESS] MusicXML ready: $FinalMusicXml" -ForegroundColor Green
    Write-Host "  Format: Uncompressed MusicXML (.musicxml)" -ForegroundColor White
    Write-Host "  File size: $($OutputInfo.Length) bytes" -ForegroundColor White
    $FinalOutputPath = $FinalMusicXml
} else {
    $FallbackMxl = Join-Path $OutputDir "$BaseName.mxl"
    if (Test-Path $FallbackMxl) {
        $OutputInfo = Get-Item $FallbackMxl
        Write-Host "[SUCCESS] MusicXML ready: $FallbackMxl" -ForegroundColor Green
        Write-Host "  Format: Compressed MusicXML (.mxl)" -ForegroundColor White
        Write-Host "  File size: $($OutputInfo.Length) bytes" -ForegroundColor White
        $FinalOutputPath = $FallbackMxl
    } else {
        Write-Host "[ERROR] Conversion did not produce expected output" -ForegroundColor Red
        $FinalOutputPath = $null
    }
}

if ($FinalOutputPath) {
    Write-Host ""
    Write-Host "Next steps:" -ForegroundColor Yellow
    Write-Host "1. Open in MuseScore: $FinalOutputPath" -ForegroundColor Gray
    Write-Host "2. Apply brass fingering plugins" -ForegroundColor Gray
    Write-Host "3. Save annotated score" -ForegroundColor Gray
}

Write-Host ""
Write-Host "Batch conversion completed!" -ForegroundColor Green