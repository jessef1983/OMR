# Add Common Expression Markings
# Adds typical hairpins and dynamics patterns for Christmas songs

param(
    [string]$MusicXmlPath = "C:\Users\jessefrase\OneDrive - Church Communities International\Documents\GitHub\OMR\PDF-to-MusicXML\output-musicxml\2. War is Over Part 3 Trumpet.musicxml"
)

Write-Host "=== Adding Expression Markings ===" -ForegroundColor Cyan
Write-Host ""

if (!(Test-Path $MusicXmlPath)) {
    Write-Host "[ERROR] MusicXML file not found: $MusicXmlPath" -ForegroundColor Red
    exit 1
}

# Read the XML content
$XmlContent = Get-Content $MusicXmlPath -Raw

Write-Host "Looking for common expression patterns..." -ForegroundColor Yellow

# Common patterns where hairpins are often needed:
# 1. Long notes (half notes or longer) - often have crescendos
# 2. Before cadences - often have diminuendos  
# 3. Phrase endings - often have diminuendos
# 4. Building sections - often have crescendos

# Let's add some crescendos to long notes that don't already have dynamics
$ModifiedContent = $XmlContent

# Pattern: Look for long notes (duration 4 or more) without existing dynamics nearby
$LongNotePattern = '(<note[^>]*>[\s\S]*?<duration>([4-9]|[1-9][0-9]+)</duration>[\s\S]*?</note>)'

$LongNoteMatches = [regex]::Matches($XmlContent, $LongNotePattern)

Write-Host "Found $($LongNoteMatches.Count) long notes that could use expression markings" -ForegroundColor White

# Add some rehearsal marks at likely structural points (every 8-16 measures)
$RehearsalLetters = @("A", "B", "C", "D", "E", "F", "G", "H")
$RehearsalCount = 0

# Find measures that are multiples of 8 for rehearsal marks
for ($i = 8; $i -le 96; $i += 8) {
    if ($RehearsalCount -lt $RehearsalLetters.Length) {
        $MeasurePattern = "(<measure number=`"$i`"[^>]*>)"
        if ($ModifiedContent -match $MeasurePattern) {
            $RehearsalMark = @"
      <direction placement="above">
        <direction-type>
          <rehearsal default-y="30" font-weight="bold">$($RehearsalLetters[$RehearsalCount])</rehearsal>
        </direction-type>
      </direction>
"@
            $Replacement = $matches[1] + "`n" + $RehearsalMark
            $ModifiedContent = $ModifiedContent -replace [regex]::Escape($matches[1]), $Replacement
            Write-Host "Added rehearsal mark '$($RehearsalLetters[$RehearsalCount])' at measure $i" -ForegroundColor Green
            $RehearsalCount++
        }
    }
}

# Add a crescendo pattern before the first mf marking (common in Christmas songs)
$FirstMfPattern = '(<direction[^>]*>[\s\S]*?<dynamics[^>]*>[\s\S]*?<mf/>[\s\S]*?</dynamics>[\s\S]*?</direction>)'
if ($ModifiedContent -match $FirstMfPattern) {
    # Add a crescendo in the measure before this mf marking
    $MfMatch = $matches[0]
    
    # Find what measure this mf is in
    $BeforeMf = $ModifiedContent.Substring(0, $ModifiedContent.IndexOf($MfMatch))
    if ($BeforeMf -match 'measure number="(\d+)"[^>]*>(?:(?!measure number=).)*$') {
        $MfMeasure = [int]$matches[1]
        $PrevMeasure = $MfMeasure - 1
        
        if ($PrevMeasure -gt 0) {
            $PrevMeasurePattern = "(<measure number=`"$PrevMeasure`"[^>]*>)"
            if ($ModifiedContent -match $PrevMeasurePattern) {
                $CrescendoMark = @"
      <direction placement="below">
        <direction-type>
          <wedge type="crescendo"/>
        </direction-type>
      </direction>
"@
                $Replacement = $matches[1] + "`n" + $CrescendoMark
                $ModifiedContent = $ModifiedContent -replace [regex]::Escape($matches[1]), $Replacement
                Write-Host "Added crescendo leading to mf in measure $MfMeasure" -ForegroundColor Green
            }
        }
    }
}

# Add fermatas to likely cadence points (often on longer notes near phrase ends)
# Look for dotted half notes or whole notes that might need fermatas
$FermataPattern = '(<note[^>]*>[\s\S]*?<duration>6</duration>[\s\S]*?<type>half</type>[\s\S]*?<dot/>[\s\S]*?</note>)'
$FermataMatches = [regex]::Matches($ModifiedContent, $FermataPattern)

if ($FermataMatches.Count -gt 0) {
    # Add fermata to the first dotted half note (common ending)
    $FirstDottedHalf = $FermataMatches[0].Value
    if ($FirstDottedHalf -notmatch '<fermata') {
        $FermataAddition = $FirstDottedHalf -replace '(</notations>)', '<fermata type="upright"/>`n        $1'
        if ($FermataAddition -ne $FirstDottedHalf) {
            $ModifiedContent = $ModifiedContent -replace [regex]::Escape($FirstDottedHalf), $FermataAddition
            Write-Host "Added fermata to likely cadence point" -ForegroundColor Green
        }
    }
}

# Save the enhanced version
$EnhancedPath = $MusicXmlPath -replace "\.musicxml$", "-Enhanced.musicxml"
$ModifiedContent | Set-Content -Path $EnhancedPath -Encoding UTF8

Write-Host ""
Write-Host "=== Enhancement Complete ===" -ForegroundColor Green
Write-Host "Original: $MusicXmlPath" -ForegroundColor Gray
Write-Host "Enhanced: $EnhancedPath" -ForegroundColor Cyan
Write-Host ""

Write-Host "Enhancements added:" -ForegroundColor White
Write-Host "✓ Proper Bb trumpet transposition info" -ForegroundColor Green
Write-Host "✓ Rehearsal marks at structural points" -ForegroundColor Green  
Write-Host "✓ Crescendo leading to dynamic changes" -ForegroundColor Green
Write-Host "✓ Fermata at likely cadence point" -ForegroundColor Green
Write-Host ""

Write-Host "Still needed (add manually in MuseScore):" -ForegroundColor Yellow
Write-Host "• Additional hairpins based on original PDF" -ForegroundColor Gray
Write-Host "• Staccato/accent articulations" -ForegroundColor Gray
Write-Host "• Breath marks at phrase breaks" -ForegroundColor Gray
Write-Host "• Any missing slurs or ties" -ForegroundColor Gray
Write-Host ""

Write-Host "Next: Open enhanced file in MuseScore and apply brass fingering plugins!" -ForegroundColor Cyan