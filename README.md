# Cyberpunk Incident Report Framework

A LaTeX package (`cyberpunk-report.sty`) plus a PowerShell build script for producing
neon-on-black, cyberpunk-styled incident report PDFs from small declarative spec files.

Each report is split into two files:

- a **spec** (`specs/<Name>.spec.tex`) — the actual content, written with the
  framework's commands, and
- a thin **entry file** (`reports/<Name>.tex`) — a wrapper that loads the package
  and inputs the spec. Per-report extras (e.g. `listings` setup) go here.

## Requirements

- Windows PowerShell 5.1+ (or PowerShell 7)
- A LaTeX distribution providing `pdflatex`. MiKTeX with automatic package
  installation is the tested setup; TeX Live works too.
- Packages used: `tcolorbox`, `tikz`, `xcolor`, `tabularx`, `xltabular`,
  `bxcjkjatype` (Japanese text support), and other common packages — MiKTeX
  installs these on first build.

## Quick start

```powershell
git clone https://github.com/tousifhabib/CyberPunkIncidentReportFramework.git
cd CyberPunkIncidentReportFramework
powershell -ExecutionPolicy Bypass -File .\build-reports.ps1 -RepoRoot example
```

The example PDF lands in `example\build\pdf\Example_Incident_Report.pdf`.

## Using it from a reports repository

Add this repo as a submodule and keep your entry files in `reports/` and your
specs in `specs/`:

```
my-reports/
  framework/            <- this repo, as a git submodule
  reports/My_Report.tex
  specs/My_Report.spec.tex
  build.ps1             <- thin wrapper, see below
```

Entry file (`reports/My_Report.tex`):

```tex
\documentclass[a4paper]{article}
\makeatletter
\def\input@path{{framework/}{specs/}}
\makeatother
\usepackage{cyberpunk-report}

\begin{document}
\input{My_Report.spec.tex}
\end{document}
```

Wrapper (`build.ps1`):

```powershell
param([string]$Report = "all")
& "$PSScriptRoot\framework\build-reports.ps1" -Report $Report -RepoRoot $PSScriptRoot
```

Then `.\build.ps1` builds every report and `.\build.ps1 My_Report` builds one.
PDFs are collected in `build\pdf\`; per-report aux/log files go to `build\aux\<name>\`.

## Build script reference

```powershell
.\build-reports.ps1 [-Report all|<name>] [-RepoRoot <dir>] [-ReportsDir reports]
                    [-BuildDir build] [-PdfLatex <path to pdflatex.exe>]
```

- `pdflatex` is resolved from `PATH`, then from the default MiKTeX install path.
- Each report gets two explicit `pdflatex` passes (reliable on MiKTeX without
  `latexmk`).
- The script runs `pdflatex` from `-RepoRoot` so the `\input@path` entries in the
  entry files resolve.

## Authoring reference

### Required header fields

```tex
\ReportReset
\ReportTitle{...}
\ReportSubtitle{...}
\ReportDateLabel{Date} % or Date Range
\ReportDateValue{...}
\ReportStatus{Resolved}
\ReportProtocolState{CLOSED}
```

### Metadata rows

One `\MetadataRow{label}{value}` per row; add rows only when needed. Common
labels: `Reported By`, `Escalated By`, `Resolved By`, `Investigated By`,
`System`, `Date`, `Date Range`, `Severity`, `Status`.

```tex
\MetadataRow{Reported By}{Alex Doe}
\MetadataRow{Status}{\ReportResolvedStatus}
```

### Structure

```tex
\RenderReportHeader
\ReportSection{01 // INCIDENT SUMMARY}
\ReportSubsection{Phase 1 --- File System Analysis}
```

### Block types

All blocks take an optional frame color (default `neonblue`).

- `ReportNarrativeBlock` — plain narrative text.
- `ReportBulletBlock` — bullet list.
- `ReportNumberedBlock` — numbered steps.
- `ReportTableBlock` — table-heavy block (wrap a `tabularx`).
- `ReportLongTableBlock` — multi-page table (`xltabular` based).
- `ReportCodeSnippetBlock` — centered code/path snippet.
- `ReportBlock` — generic escape hatch for mixed content.

```tex
\begin{ReportNarrativeBlock}[neonblue]
{\color{textsoft}Short narrative text.}
\end{ReportNarrativeBlock}

\begin{ReportBulletBlock}[warningyellow]
\item First point
\item Second point
\end{ReportBulletBlock}

\begin{ReportTableBlock}[hotpink]
\begin{tabularx}{\textwidth}{@{}L{0.4\textwidth}L{0.5\textwidth}@{}}
...
\end{tabularx}
\end{ReportTableBlock}
```

### Inline helpers

`\cybercode{...}` (green code), `\cyberpath{...}` (blue path), `\cyberwarn{...}`,
`\cyberhot{...}`, `\cybercyan{...}`, `\cyberacid{...}`,
`\ReportResolvedStatus`, `\ReportOpenStatus`.

### Colors

`neonpink`, `hotpink`, `neonblue`, `electricblue`, `neongreen`, `acidgreen`,
`neonpurple`, `neonred`, `warningyellow`, `textwhite`, `textsoft`, `textdim`.

### Footer

```tex
\ReportFooterNote{Prepared on March 18, 2026 from direct analysis ...}
\ReportFinalStatusLine{SYSTEM STATUS // INCIDENT PROTOCOL CLOSED // ALL SYSTEMS NOMINAL}
```

### Naming and encoding

- Entry files: `reports/<Name>.tex`; specs: `specs/<Name>.spec.tex`.
- Save specs as UTF-8. Japanese text is supported by default (`bxcjkjatype`);
  do not add per-report Japanese packages.
