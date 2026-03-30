@echo off
setlocal

if "%~1"=="" (
    echo Usage: Drag and drop an .org or .md file onto this script to convert it to PDF.
    pause
    exit /b 1
)

:: Validate that the input file exists
if not exist "%~1" (
    echo Error: File not found: %~1
    pause
    exit /b 1
)

:: Validate that the input file is .org or .md
if /i "%~x1"==".org" goto :valid
if /i "%~x1"==".md" goto :valid
echo Error: "%~nx1" is not a supported file type.
echo Please drag and drop a .org or .md file.
pause
exit /b 1

:valid
echo Building PDF and LaTeX from %~nx1...

:: Check if Pandoc is installed
where pandoc >nul 2>nul
if %errorlevel% neq 0 (
    echo Error: Pandoc is not installed or not in PATH.
    echo Please install it from https://pandoc.org/installing.html
    pause
    exit /b 1
)

:: Check if xelatex is installed
where xelatex >nul 2>nul
if %errorlevel% neq 0 (
    echo Error: xelatex not found.
    echo Please install MiKTeX from https://miktex.org/download
    pause
    exit /b 1
)

:: Change to the file's directory so relative paths (bib, images) resolve
cd /d "%~dp1"

:: Check if a referenced .bib file exists (works for both org and md)
for /f "tokens=2 delims=: " %%B in ('findstr /i "bibliography:" "%~1"') do (
    if not exist "%%B" (
        echo Warning: Bibliography file "%%B" not found next to your file.
        echo          Citations may not render correctly.
        echo.
    )
)

:: Auto-detect a .csl file in the same directory
set "CSL_ARG="
for %%C in ("%~dp1*.csl") do (
    echo Using citation style: %%~nxC
    set "CSL_ARG=--csl=%%C"
    goto :run_pandoc
)

:run_pandoc
echo.

:: Generate PDF
echo [1/2] Generating PDF...
pandoc "%~1" -o "%~dpn1.pdf" --pdf-engine=xelatex --citeproc --resource-path="%~dp1" %CSL_ARG%
set PDF_ERR=%errorlevel%

:: Generate standalone LaTeX
echo [2/2] Generating LaTeX...
pandoc "%~1" -o "%~dpn1.tex" --standalone --citeproc --resource-path="%~dp1" %CSL_ARG%
set TEX_ERR=%errorlevel%

echo.
if %PDF_ERR% equ 0 if %TEX_ERR% equ 0 (
    echo Success!
    echo   PDF:   "%~dpn1.pdf"
    echo   LaTeX: "%~dpn1.tex"
    echo.
    echo Opening PDF...
    start "" "%~dpn1.pdf"
    goto :done
)

if %PDF_ERR% neq 0 (
    echo Error: PDF generation failed. Check your file and MiKTeX installation.
    if %TEX_ERR% equ 0 (
        echo   ^(LaTeX file was generated successfully: "%~dpn1.tex"^)
    )
) else (
    echo PDF generated successfully: "%~dpn1.pdf"
    echo Error: LaTeX generation failed.
)

:done
pause
