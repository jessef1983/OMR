# Tesseract Installation Guide for Audiveris

## The Problem
Audiveris shows "collection of languages is empty" because it needs Tesseract OCR engine to recognize text in music scores.

## Solution: Install Tesseract OCR

### Method 1: Direct Download (Recommended)
1. Go to: https://github.com/UB-Mannheim/tesseract/wiki
2. Download the latest Windows installer (usually named like `tesseract-ocr-w64-setup-x.x.x.exe`)
3. **Important**: During installation, make sure to check "Additional language data" and select at least "English"
4. Install to default location: `C:\Program Files\Tesseract-OCR\`

### Method 2: Using Package Manager
If you have Chocolatey installed:
```powershell
choco install tesseract
```

If you have Scoop installed:
```powershell
scoop install tesseract
```

### Method 3: Manual Language Files
If Tesseract is installed but missing language files:
1. Go to: https://github.com/tesseract-ocr/tessdata_fast
2. Download `eng.traineddata`
3. Copy to: `C:\Program Files\Tesseract-OCR\tessdata\`

## After Installation
1. **Restart Audiveris completely** (close and reopen)
2. Test with a simple PDF music score
3. The "languages collection empty" error should be resolved

## Verification
Run this PowerShell command to check if Tesseract is properly installed:
```powershell
& "C:\Program Files\Tesseract-OCR\tesseract.exe" --list-langs
```

You should see at least "eng" in the output.

## Still Having Issues?
- Check Audiveris Tools → Options for OCR settings
- Ensure PATH environment variable includes Tesseract directory
- Try reinstalling Tesseract with all language packs selected