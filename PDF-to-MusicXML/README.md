# PDF to MusicXML Conversion with Audiveris

This project uses Audiveris, an open-source optical music recognition (OMR) software, to convert PDF sheet music into MusicXML format.

## Setup Instructions

### 1. Install Audiveris

**Option A: Download Pre-built Binary (Recommended)**
1. Go to https://github.com/Audiveris/audiveris/releases
2. Download the latest release (audiveris-x.x.x-windows.zip)
3. Extract to a folder like `C:\Program Files\Audiveris`
4. Add the Audiveris `bin` folder to your PATH environment variable

**Option B: Build from Source**
```powershell
# Requires Java 17+ and Git
git clone https://github.com/Audiveris/audiveris.git
cd audiveris
./gradlew build
```

### 2. Verify Installation

```powershell
# Test Audiveris installation
audiveris -help
```

### 3. Project Structure

```
PDF-to-MusicXML/
├── input-pdfs/          # Place your PDF files here
├── output-musicxml/     # Converted MusicXML files appear here
├── scripts/            # Conversion scripts
├── config/             # Audiveris configuration files
└── README.md           # This file
```

## Usage

### Quick Conversion
```powershell
# Convert a single PDF
.\scripts\convert-pdf.ps1 -InputPdf "input-pdfs\sheet-music.pdf"

# Convert all PDFs in input folder
.\scripts\convert-all-pdfs.ps1
```

### Advanced Options
```powershell
# Convert with custom settings
.\scripts\convert-pdf.ps1 -InputPdf "input-pdfs\sheet-music.pdf" -Quality "high" -Language "en"
```

## Audiveris Features

- **Optical Music Recognition**: Converts scanned sheet music to digital format
- **Multiple Output Formats**: MusicXML, MIDI, PDF
- **Batch Processing**: Convert multiple files at once
- **Manual Correction**: Interactive editing for better accuracy
- **Various Input Formats**: PDF, PNG, JPG, TIFF

## Tips for Best Results

1. **High-Quality Scans**: Use 300+ DPI for PDF sources
2. **Clean Images**: Ensure good contrast and minimal noise
3. **Standard Notation**: Works best with traditional music notation
4. **Manual Review**: Always check output for accuracy

## Troubleshooting

### Common Issues
- **Java not found**: Ensure Java 17+ is installed and in PATH
- **Low accuracy**: Try higher DPI scans or manual cleanup
- **Missing symbols**: Some modern notation may not be recognized

### Support
- Audiveris Documentation: https://audiveris.github.io/audiveris/
- GitHub Issues: https://github.com/Audiveris/audiveris/issues