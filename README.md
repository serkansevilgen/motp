# Document-to-PDF Generator

A zero-friction pipeline for generating academic PDFs from Org-mode or Markdown files. Supports Windows, macOS, and Linux.

## Prerequisites

1.  **Pandoc**: The universal document converter.
    - [Download Pandoc](https://pandoc.org/installing.html)
2.  **A TeX distribution** (required for PDF generation via `xelatex`):
    - **Windows**: [MiKTeX](https://miktex.org/download)
    - **macOS**: [MacTeX](https://www.tug.org/mactex/) or `brew install --cask mactex-no-gui`
    - **Linux**: TeX Live (`sudo apt install texlive-xetex` or your distro's equivalent)
3.  **A text editor**:
    - **For Markdown**: [Typora](https://typora.io/) (WYSIWYG, feels like Word), or any text editor
    - **For Org-mode**: VS Code with the [vscode-org-mode](https://marketplace.visualstudio.com/items?itemName=vscode-org-mode.org-mode) extension

## Installation

### Windows
1.  Ensure Pandoc and MiKTeX are installed (their installers add them to PATH automatically).
2.  Keep `convert.bat` in a convenient location (e.g., your desktop).

### macOS
1.  Ensure Pandoc and MacTeX (or TeX Live) are installed.
2.  Make the scripts executable:
    ```bash
    chmod +x convert.sh convert-to-pdf.command
    ```
3.  Keep both `convert.sh` and `convert-to-pdf.command` together (e.g., on your desktop). The `.command` file needs `convert.sh` to work.

### Linux
1.  Ensure Pandoc and TeX Live are installed.
2.  Make the script executable:
    ```bash
    chmod +x convert.sh
    ```

## Usage

### Windows (Drag-and-Drop)
Drag your `.org` or `.md` file and drop it onto `convert.bat`. Both a PDF and a `.tex` file will be generated next to your file, and the PDF will open automatically.

### macOS (Drag-and-Drop)
Drag your `.org` or `.md` file onto `convert-to-pdf.command` in Finder. Both a PDF and a `.tex` file will be generated next to your file, and the PDF will open automatically.

### CLI (macOS / Linux)
```bash
./convert.sh your-file.org
./convert.sh your-file.md
```

## Supported Formats

| Format | Extension | Citation syntax | Editor recommendation |
|--------|-----------|----------------|-----------------------|
| Org-mode | `.org` | `[cite:@citekey]` | VS Code + vscode-org-mode |
| Markdown | `.md` | `[@citekey]` | Typora, VS Code, or any text editor |

## Bibliography Support

This tool uses Pandoc's `--citeproc` engine. To use citations:

1.  Create a `.bib` file (e.g., `references.bib`) in the same directory as your document.
2.  Reference it in your document:
    - **Org-mode**: Add `#+bibliography: references.bib`
    - **Markdown**: Add a YAML frontmatter block at the top:
      ```yaml
      ---
      bibliography: references.bib
      ---
      ```
3.  Use citation syntax:
    - **Org-mode**: `[cite:@citekey]`
    - **Markdown**: `[@citekey]`

The tool will automatically process the citations and append a "References" section at the end of your PDF.

## Citation Styles

To use a specific citation style (APA, IEEE, etc.):
1.  Download a `.csl` file from the [Zotero Style Repository](https://www.zotero.org/styles).
2.  Place it in the same directory as your document.
3.  The script will automatically detect and use it.

If no `.csl` file is found, Pandoc's default style (Chicago) is used.

## Conference LaTeX Templates

The script always generates a `.tex` file alongside the PDF. This is useful for conference submissions that require LaTeX source.

To use a conference document class (e.g., `IEEEtran`, `acmart`, `llncs`):

1.  Place the conference `.cls` file in the same directory as your document.
2.  Set the `documentclass` in your Markdown frontmatter:

    ```yaml
    ---
    title: My Conference Paper
    author: Jane Doe
    bibliography: references.bib
    documentclass: IEEEtran
    classoption: conference
    header-includes:
      - \usepackage{cite}
    ---
    ```

3.  Run the script as usual — the generated PDF will use the conference layout, and the `.tex` file is ready for submission.

Common conference classes:

| Conference | `documentclass` | `classoption` |
|-----------|-----------------|---------------|
| IEEE | `IEEEtran` | `conference` |
| ACM | `acmart` | `sigconf` |
| Springer LNCS | `llncs` | *(none)* |

## Output Files

Each run generates two files next to your source document:
- **`filename.pdf`** — Preview PDF, ready to read.
- **`filename.tex`** — Standalone LaTeX source, ready for conference submission or further editing.

## Configuration

The default conversion settings are:
- **Engine**: `xelatex` (supports Unicode and modern fonts).
- **Table of Contents**: Disabled by default in the org example (`#+OPTIONS: toc:nil`).
- **Citations**: Enabled via `--citeproc`.
- **Resource paths**: Automatically set to the document's directory, so relative image paths work correctly.
