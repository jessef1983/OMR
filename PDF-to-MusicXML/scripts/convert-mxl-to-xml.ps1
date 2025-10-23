# Convert MXL to MusicXML
# Extracts compressed MXL files to uncompressed MusicXML format

param(
    [string]$InputMxlPath,
    [string]$OutputMusicXmlPath
)

Write-Host "Converting MXL to MusicXML..." -ForegroundColor Yellow

if (!(Test-Path $InputMxlPath)) {
    Write-Host "[ERROR] MXL file not found: $InputMxlPath" -ForegroundColor Red
    exit 1
}

try {
    # MXL files are ZIP archives containing XML files
    # We need to extract the main XML file
    
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    
    # Open the MXL (ZIP) file
    $ZipFile = [System.IO.Compression.ZipFile]::OpenRead($InputMxlPath)
    
    # Look for the main MusicXML file (usually has .xml extension)
    $MainXmlEntry = $null
    foreach ($entry in $ZipFile.Entries) {
        if ($entry.Name -match "\.xml$" -and $entry.Name -notmatch "META-INF") {
            $MainXmlEntry = $entry
            break
        }
    }
    
    if ($MainXmlEntry) {
        # Extract the XML content
        $Stream = $MainXmlEntry.Open()
        $Reader = [System.IO.StreamReader]::new($Stream)
        $XmlContent = $Reader.ReadToEnd()
        $Reader.Close()
        $Stream.Close()
        
        # Write to output file
        [System.IO.File]::WriteAllText($OutputMusicXmlPath, $XmlContent, [System.Text.Encoding]::UTF8)
        
        Write-Host "[SUCCESS] Converted to: $OutputMusicXmlPath" -ForegroundColor Green
        
        # Show file info
        $OutputInfo = Get-Item $OutputMusicXmlPath
        Write-Host "  Original MXL size: $((Get-Item $InputMxlPath).Length) bytes" -ForegroundColor Gray
        Write-Host "  Extracted XML size: $($OutputInfo.Length) bytes" -ForegroundColor Gray
    } else {
        Write-Host "[ERROR] No XML file found in MXL archive" -ForegroundColor Red
        exit 1
    }
    
    $ZipFile.Dispose()
    
} catch {
    Write-Host "[ERROR] Conversion failed: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}