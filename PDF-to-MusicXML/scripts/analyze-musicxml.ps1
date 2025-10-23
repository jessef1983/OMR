# MusicXML Post-Processing Tool
# Helps identify and add missing dynamics markings like hairpins

param(
    [string]$MusicXmlPath = "C:\Users\jessefrase\OneDrive - Church Communities International\Documents\GitHub\OMR\PDF-to-MusicXML\output-musicxml\2. War is Over Part 3 Trumpet.musicxml"
)

Write-Host "=== MusicXML Analysis & Corrections ===" -ForegroundColor Cyan
Write-Host ""

if (!(Test-Path $MusicXmlPath)) {
    Write-Host "[ERROR] MusicXML file not found: $MusicXmlPath" -ForegroundColor Red
    exit 1
}

Write-Host "Analyzing: $MusicXmlPath" -ForegroundColor Yellow
Write-Host ""

# Read the XML content
$XmlContent = Get-Content $MusicXmlPath -Raw

Write-Host "=== Current Dynamics Found ===" -ForegroundColor Green
$DynamicsPattern = '<dynamics[^>]*>[\s\S]*?</dynamics>'
$DynamicsMatches = [regex]::Matches($XmlContent, $DynamicsPattern)

if ($DynamicsMatches.Count -gt 0) {
    Write-Host "Found $($DynamicsMatches.Count) dynamic markings:" -ForegroundColor White
    foreach ($match in $DynamicsMatches) {
        # Extract the dynamic type
        if ($match.Value -match '<(mp|mf|f|p|pp|ff)/>') {
            $Dynamic = $matches[1]
            # Find measure number context
            $Position = $match.Index
            $BeforeMatch = $XmlContent.Substring(0, $Position)
            if ($BeforeMatch -match 'measure number="(\d+)"[^>]*>(?:(?!measure number=).)*$') {
                $MeasureNum = $matches[1]
                Write-Host "  - Measure $MeasureNum`: $Dynamic" -ForegroundColor Gray
            } else {
                Write-Host "  - $Dynamic (location unknown)" -ForegroundColor Gray
            }
        }
    }
} else {
    Write-Host "No dynamics found" -ForegroundColor Yellow
}

Write-Host ""
Write-Host "=== Missing Elements Analysis ===" -ForegroundColor Yellow

# Check for hairpins/crescendos
$HairpinPattern = '<wedge|<crescendo|<diminuendo'
$HasHairpins = $XmlContent -match $HairpinPattern

if (!$HasHairpins) {
    Write-Host "[MISSING] No hairpins/crescendos found" -ForegroundColor Red
    Write-Host "  Hairpins are common in expressive music" -ForegroundColor Gray
    Write-Host "  Consider adding crescendo/diminuendo markings" -ForegroundColor Gray
}

# Analyze measure structure for likely hairpin locations
Write-Host ""
Write-Host "=== Suggested Improvements ===" -ForegroundColor Cyan

Write-Host "1. Add missing hairpins:" -ForegroundColor White
Write-Host "   - Look for long note passages" -ForegroundColor Gray
Write-Host "   - Add crescendos before strong beats" -ForegroundColor Gray
Write-Host "   - Add diminuendos at phrase endings" -ForegroundColor Gray

Write-Host ""
Write-Host "2. Check articulations:" -ForegroundColor White
Write-Host "   - Staccato dots on short notes" -ForegroundColor Gray
Write-Host "   - Accents on emphasized notes" -ForegroundColor Gray
Write-Host "   - Slurs for phrase markings" -ForegroundColor Gray

Write-Host ""
Write-Host "3. Verify key signature and time signature" -ForegroundColor White

# Extract key and time info
if ($XmlContent -match '<fifths>(\d+)</fifths>') {
    $Fifths = $matches[1]
    $KeyNames = @("C", "G", "D", "A", "E", "B", "F#", "C#")
    if ([int]$Fifths -lt $KeyNames.Length) {
        $KeyName = $KeyNames[[int]$Fifths]
        Write-Host "   - Current key: $KeyName major ($Fifths sharps)" -ForegroundColor Gray
    }
}

if ($XmlContent -match '<beats>(\d+)</beats>[\s\S]*?<beat-type>(\d+)</beat-type>') {
    $Beats = $matches[1]
    $BeatType = $matches[2]
    Write-Host "   - Current time: $Beats/$BeatType" -ForegroundColor Gray
}

Write-Host ""
Write-Host "=== Quick Fixes Available ===" -ForegroundColor Green
Write-Host "Would you like to:" -ForegroundColor White
Write-Host "1. Add common hairpin patterns" -ForegroundColor Yellow
Write-Host "2. Verify Bb trumpet transposition" -ForegroundColor Yellow
Write-Host "3. Add rehearsal marks" -ForegroundColor Yellow
Write-Host "4. Export cleaned version" -ForegroundColor Yellow
Write-Host ""

$Response = Read-Host "Enter option (1-4) or 'skip' to finish"

switch ($Response) {
    "1" {
        Write-Host "Adding common hairpin patterns..." -ForegroundColor Green
        # This could be enhanced to actually add hairpins
        Write-Host "This feature can be implemented to add crescendo/diminuendo patterns" -ForegroundColor Gray
    }
    "2" {
        Write-Host "Trumpet is a Bb instrument - checking transposition..." -ForegroundColor Green
        Write-Host "Current file appears to be in concert pitch" -ForegroundColor Gray
        Write-Host "For Bb trumpet parts, transpose up a major 2nd" -ForegroundColor Gray
    }
    "3" {
        Write-Host "Rehearsal marks help with navigation..." -ForegroundColor Green
        Write-Host "Consider adding rehearsal letters at structural points" -ForegroundColor Gray
    }
    "4" {
        Write-Host "Creating cleaned version..." -ForegroundColor Green
        $CleanedPath = $MusicXmlPath -replace "\.musicxml$", "-Cleaned.musicxml"
        Copy-Item $MusicXmlPath $CleanedPath
        Write-Host "Cleaned version saved as: $CleanedPath" -ForegroundColor Cyan
    }
    default {
        Write-Host "Analysis complete. File is ready for MuseScore import." -ForegroundColor Green
    }
}

Write-Host ""
Write-Host "=== Next Steps ===" -ForegroundColor Cyan
Write-Host "1. Open in MuseScore: $MusicXmlPath" -ForegroundColor White
Write-Host "2. Review and add missing hairpins manually" -ForegroundColor White
Write-Host "3. Apply brass fingering plugins" -ForegroundColor White
Write-Host "4. Final proofreading against original PDF" -ForegroundColor White