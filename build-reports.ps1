param(
    [string]$Report = "all",
    [string]$RepoRoot = ".",
    [string]$ReportsDir = "reports",
    [string]$BuildDir = "build",
    [string]$PdfLatex
)

$ErrorActionPreference = "Stop"

$RepoRoot = (Resolve-Path $RepoRoot).Path

if (-not $PdfLatex) {
    $cmd = Get-Command pdflatex -ErrorAction SilentlyContinue
    if ($cmd) {
        $PdfLatex = $cmd.Source
    } else {
        $miktexDefault = "C:\Program Files\MiKTeX\miktex\bin\x64\pdflatex.exe"
        if (Test-Path $miktexDefault) {
            $PdfLatex = $miktexDefault
        } else {
            throw "pdflatex was not found on PATH or at '$miktexDefault'. Install MiKTeX/TeX Live or pass -PdfLatex."
        }
    }
}

$reportsPath = Join-Path $RepoRoot $ReportsDir
if (-not (Test-Path $reportsPath)) {
    throw "Reports directory '$reportsPath' does not exist."
}

$targets = if ($Report -eq "all") {
    @(Get-ChildItem -Path $reportsPath -Filter "*.tex" -File | Sort-Object Name)
} else {
    $name = if ($Report.ToLower().EndsWith(".tex")) { $Report } else { "$Report.tex" }
    $target = Join-Path $reportsPath $name
    if (-not (Test-Path $target)) {
        throw "Report '$Report' was not found in '$reportsPath'."
    }
    @(Get-Item $target)
}

if ($targets.Count -eq 0) {
    throw "No .tex entry files were found in '$reportsPath'."
}

$buildRoot = Join-Path $RepoRoot $BuildDir
$auxRoot = Join-Path $buildRoot "aux"
$pdfRoot = Join-Path $buildRoot "pdf"
New-Item -ItemType Directory -Force -Path $auxRoot, $pdfRoot | Out-Null

# pdflatex must run from the repo root so the \input@path entries declared in
# each entry file (e.g. {framework/}{specs/}) resolve.
Push-Location $RepoRoot
try {
    foreach ($target in $targets) {
        $outputDir = Join-Path $auxRoot $target.BaseName
        New-Item -ItemType Directory -Force -Path $outputDir | Out-Null

        # Two explicit passes: reliable on MiKTeX without latexmk.
        foreach ($pass in 1..2) {
            & $PdfLatex `
                -interaction=nonstopmode `
                -halt-on-error `
                -output-directory "$outputDir" `
                "$($target.FullName)"

            if ($LASTEXITCODE -ne 0) {
                throw "Build failed for '$($target.Name)' on pass $pass. See the .log file in '$outputDir'."
            }
        }

        Copy-Item -Force `
            (Join-Path $outputDir "$($target.BaseName).pdf") `
            (Join-Path $pdfRoot "$($target.BaseName).pdf")
    }
}
finally {
    Pop-Location
}

Write-Host "Built $($targets.Count) report(s). PDFs collected in '$pdfRoot'."
