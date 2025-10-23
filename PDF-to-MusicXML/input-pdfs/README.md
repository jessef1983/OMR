# Place your PDF sheet music files here

This folder is for input PDF files that you want to convert to MusicXML.

## Supported Files
- **.pdf** - Scanned or digitally created sheet music
- High resolution (300+ DPI) recommended for best results
- Clear, high-contrast notation works best

## Usage
1. Copy your PDF files to this folder
2. Run conversion: `.\scripts\convert-pdf.ps1 -InputPdf "filename.pdf"`
3. Or batch convert: `.\scripts\convert-all-pdfs.ps1`

## Tips for Best Results
- Use clean, high-resolution scans
- Ensure good contrast between notes and background  
- Standard music notation works better than handwritten
- Single-page PDFs often work better than multi-page

## Example Files
Place files like:
- `symphony-no1.pdf`
- `brass-quintet-movement1.pdf` 
- `horn-solo-piece.pdf`

The converted MusicXML files will appear in the `output-musicxml` folder.