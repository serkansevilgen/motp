# Document-to-PDF Generator

A zero-friction pipeline for generating academic PDFs from Org-mode or Markdown files. Supports Windows, macOS, and Linux.

This tool is designed for **simple, standard documents** — papers, reports, notes. It converts your text to both PDF and LaTeX via Pandoc. If you need fine-grained layout control, work directly on the generated `.tex` file (see [Beyond Simple Documents](#beyond-simple-documents)).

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
2.  Make the shell script executable:
    ```bash
    chmod +x convert.sh
    ```
3.  Keep `Convert to PDF.app` and `convert.sh` in the same folder.
4.  To rebuild the `.app` from source (optional):
    ```bash
    osacompile -o "Convert to PDF.app" "Convert to PDF.applescript"
    ```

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
Drag your `.org` or `.md` file onto `Convert to PDF.app` in Finder. Both a PDF and a `.tex` file will be generated next to your file, and the PDF will open automatically. You can also double-click the app for usage instructions.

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

## Known Limitations

This tool uses Pandoc (not Emacs or a LaTeX editor) for conversion. Pandoc is excellent for standard documents but does not support every feature of Org-mode or LaTeX-heavy Markdown. Below is what works and what doesn't.

### Org-mode limitations

| Feature | Status | Notes |
|---------|--------|-------|
| Standard syntax (`*bold*`, `/italic/`, lists, headings) | Works | |
| `#+TITLE`, `#+AUTHOR`, `#+DATE`, `#+OPTIONS` | Works | |
| `#+bibliography:` | Works | |
| Tables (basic org tables) | Works | But see table column widths below |
| `#+ATTR_LATEX:` (table environment, column widths, align) | **Ignored** | Pandoc does not read Emacs-specific attributes |
| `#+LATEX_HEADER:` | **Ignored** | Use Markdown YAML frontmatter `header-includes` instead |
| `#+LATEX_CLASS:` / `#+LATEX_CLASS_OPTIONS:` | **Ignored** | Use YAML `documentclass` / `classoption` instead |
| `#+CAPTION:` on tables | Partial | Caption text works, but placement may differ |
| Custom fonts (e.g., `TeX Gyre Termes`) | Works | But the font must be installed locally (see below) |
| Raw LaTeX inline (`\hangindent`, `\hspace`, etc.) | Works | Pandoc passes LaTeX commands through |

**If your Org file relies heavily on `#+ATTR_LATEX:` or `#+LATEX_HEADER:`, it was designed for Emacs org-export, not Pandoc.** Either keep using Emacs for that file, or convert it to Markdown with YAML frontmatter.

### Markdown limitations

| Feature | Status | Notes |
|---------|--------|-------|
| Standard syntax (bold, italic, links, lists, headings) | Works | |
| YAML frontmatter (`title`, `author`, `bibliography`, etc.) | Works | |
| Pipe tables (`| col | col |`) | Works | No column width control |
| Grid tables (`+----+----+`) | Works | Column widths proportional to source |
| `header-includes` for LaTeX preamble | Works | |
| `documentclass`, `classoption` | Works | |
| Raw LaTeX blocks (`` ```{=latex} ``) | Works | Passed through verbatim |
| HTML blocks (`` ```{=html} ``) | **Ignored** in PDF | Only rendered in HTML output |
| Precise table column widths | **Not supported** | Grid tables give approximate control only |
| Table styling (borders, cell colors, custom environments) | **Not supported** | Use raw LaTeX or edit the `.tex` file |
| Image sizing | Partial | `![caption](path){width=50%}` works |

### Custom fonts

If your document specifies a font via `\setmainfont{}` (in `header-includes`), that font must be installed on your system. Common academic fonts:

- **TeX Gyre Termes** (Times-like): `brew install --cask font-tex-gyre-termes` on macOS, or `sudo tlmgr install tex-gyre` on Linux
- **TeX Gyre Heros** (Helvetica-like): same package
- System fonts (Arial, Georgia, etc.) work if already installed

## Beyond Simple Documents

For documents that need precise layout control (CVs, posters, custom templates), **edit the generated `.tex` file directly**. The workflow becomes:

1.  Write your content in `.md` or `.org` (fast, readable).
2.  Run the script to generate the `.tex` file.
3.  Edit the `.tex` file for fine-tuning.
4.  Compile with `xelatex filename.tex` to produce the final PDF.

### Replicating `#+ATTR_LATEX:` in LaTeX

If you're coming from Emacs Org-mode, here's how to achieve the same results directly in LaTeX:

**Table column widths** — Org uses `#+ATTR_LATEX: :environment tabularx :width \textwidth :align @{}L{0.18}L{0.82}@{}`. In LaTeX:

```latex
% In the preamble, define the column type:
\newcolumntype{L}[1]{>{\raggedright\arraybackslash}p{#1\textwidth}}

% Then use it:
\begin{tabularx}{\textwidth}{@{}L{0.18}L{0.82}@{}}
2016 -- 2021 & \textbf{Ph.D. in Musicology}, Mimar Sinan Fine Arts... \\
Summer 2019  & \textbf{Doctoral Exchange Student}... \\
\end{tabularx}
```

**Image sizing and captions** — Org uses `#+ATTR_LATEX: :width 0.8\textwidth` and `#+CAPTION:`. In LaTeX:

```latex
\begin{figure}[htbp]
  \centering
  \includegraphics[width=0.8\textwidth]{image.png}
  \caption{Your caption here.}
  \label{fig:label}
\end{figure}
```

**Page-spanning tables** — Org uses `#+ATTR_LATEX: :environment xltabular`. In LaTeX:

```latex
\begin{xltabular}{\textwidth}{@{}L{0.18}L{0.82}@{}}
  % rows can span multiple pages
  2025 & "Conference talk title..." \\
  2024 & "Another talk..." \\
\end{xltabular}
```

**Hanging indents for bibliography entries** (without using `--citeproc`):

```latex
\hangindent=1.5em Author, A. (2023). \textit{Title}. Publisher.
```
