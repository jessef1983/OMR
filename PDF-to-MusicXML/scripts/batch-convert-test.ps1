# Enhanced Batch Conversion Test
# More explicit batch conversion with better output handling

param(
    [string]$InputPdf = "2. War is Over Part 3 Trumpet.pdf"
)

Write-Host "=== Enhanced Audiveris Batch Conversion ===" -ForegroundColor Cyan
Write-Host ""

$ProjectRoot = "C:\Users\jessefrase\OneDrive - Church Communities International\Documents\GitHub\OMR\PDF-to-MusicXML"
$InputPath = Join-Path $ProjectRoot "input-pdfs\$InputPdf"
$OutputDir = Join-Path $ProjectRoot "output-musicxml"

# Verify setup
if (!(Test-Path $InputPath)) {
    Write-Host "[ERROR] PDF not found: $InputPath" -ForegroundColor Red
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
    Write-Host "[OK] Created output directory: $OutputDir" -ForegroundColor Green
}

$BaseName = [System.IO.Path]::GetFileNameWithoutExtension($InputPdf)
Write-Host "[OK] Processing: $BaseName" -ForegroundColor Green
Write-Host ""

# Try multiple batch approaches
Write-Host "=== Approach 1: Basic Batch Export ===" -ForegroundColor Yellow

# Change to output directory
Push-Location $OutputDir

try {
    # Method 1: Simple batch with -export flag
    Write-Host "Command: `"$AudiverisExe`" -batch -export `"$InputPath`"" -ForegroundColor Gray
    
    $Process1 = Start-Process -FilePath $AudiverisExe -ArgumentList "-batch", "-export", "`"$InputPath`"" -Wait -PassThru -NoNewWindow
    Write-Host "Exit code: $($Process1.ExitCode)" -ForegroundColor Gray
    
    # Check for output
    $OutputFiles = Get-ChildItem -Path $OutputDir -Include "*.mxl", "*.xml", "*.musicxml" -ErrorAction SilentlyContinue
    if ($OutputFiles) {
        Write-Host "[SUCCESS] Files created in output directory:" -ForegroundColor Green
        foreach ($file in $OutputFiles) {
            Write-Host "  - $($file.Name) ($($file.Length) bytes)" -ForegroundColor Gray
        }
    } else {
        Write-Host "[INFO] No files in output directory yet..." -ForegroundColor Yellow
        
        # Try Method 2: Explicit output specification
        Write-Host ""
        Write-Host "=== Approach 2: Explicit Output Path ===" -ForegroundColor Yellow
        
        $OutputFile = Join-Path $OutputDir "$BaseName.mxl"
        Write-Host "Command: `"$AudiverisExe`" -batch -export -output `"$OutputFile`" `"$InputPath`"" -ForegroundColor Gray
        
        $Process2 = Start-Process -FilePath $AudiverisExe -ArgumentList "-batch", "-export", "-output", "`"$OutputFile`"", "`"$InputPath`"" -Wait -PassThru -NoNewWindow
        Write-Host "Exit code: $($Process2.ExitCode)" -ForegroundColor Gray
        
        if (Test-Path $OutputFile) {
            $FileInfo = Get-Item $OutputFile
            Write-Host "[SUCCESS] Created: $OutputFile" -ForegroundColor Green
            Write-Host "  Size: $($FileInfo.Length) bytes" -ForegroundColor Gray
            Write-Host "  Created: $($FileInfo.CreationTime)" -ForegroundColor Gray
        } else {
            # Try Method 3: Different working directory
            Write-Host ""
            Write-Host "=== Approach 3: From Input Directory ===" -ForegroundColor Yellow
            
            Pop-Location
            Push-Location (Split-Path $InputPath -Parent)
            
            Write-Host "Working from: $(Get-Location)" -ForegroundColor Gray
            Write-Host "Command: `"$AudiverisExe`" -batch -export `"$InputPdf`"" -ForegroundColor Gray
            
            $Process3 = Start-Process -FilePath $AudiverisExe -ArgumentList "-batch", "-export", "`"$InputPdf`"" -Wait -PassThru -NoNewWindow
            Write-Host "Exit code: $($Process3.ExitCode)" -ForegroundColor Gray
            
            # Look for any new MusicXML files in current directory
            $NewFiles = Get-ChildItem -Include "*.mxl", "*.xml", "*.musicxml" -ErrorAction SilentlyContinue
            if ($NewFiles) {
                Write-Host "[SUCCESS] Files found in input directory:" -ForegroundColor Green
                foreach ($file in $NewFiles) {
                    Write-Host "  - $($file.Name) ($($file.Length) bytes)" -ForegroundColor Gray
                    
                    # Move to output directory
                    $DestPath = Join-Path $OutputDir $file.Name
                    Move-Item $file.FullName $DestPath -Force
                    Write-Host "    Moved to: $DestPath" -ForegroundColor Cyan
                }
            }
        }
    }
    
} catch {
    Write-Host "[ERROR] Batch conversion failed: $($_.Exception.Message)" -ForegroundColor Red
} finally {
    Pop-Location
}

# Final check for any output files
Write-Host ""
Write-Host "=== Final Results ===" -ForegroundColor Cyan
$FinalFiles = Get-ChildItem -Path $OutputDir -Include "*.mxl", "*.xml", "*.musicxml" -ErrorAction SilentlyContinue
if ($FinalFiles) {
    Write-Host "[SUCCESS] Output files in $OutputDir" -ForegroundColor Green
    foreach ($file in $FinalFiles) {
        Write-Host "  ✓ $($file.Name) ($($file.Length) bytes, $($file.CreationTime))" -ForegroundColor Gray
    }
} else {
    Write-Host "[INFO] No output files found" -ForegroundColor Yellow
    Write-Host "The GUI method worked, so try using Audiveris manually for reliable results." -ForegroundColor White
}

Write-Host ""
Write-Host "=== Batch vs GUI Comparison ===" -ForegroundColor Cyan
Write-Host "GUI Method: ✅ Worked perfectly (we saw the conversion output)" -ForegroundColor Green
Write-Host "Batch Method: ⚠️  May need different parameters or working directory" -ForegroundColor Yellow
Write-Host ""
Write-Host "For production use, consider GUI method or investigate Audiveris batch documentation." -ForegroundColor White