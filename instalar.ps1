$ErrorActionPreference = 'Stop'
$proj = $PSScriptRoot
Set-Location $proj

function Find-Python {
  foreach ($c in @('py','python')) {
    $cmd = Get-Command $c -ErrorAction SilentlyContinue
    if ($cmd) {
      try {
        $v = & $cmd.Source --version 2>&1
        if ("$v" -match 'Python 3\.(\d+)' -and [int]$Matches[1] -ge 9) { return $cmd.Source }
      } catch {}
    }
  }
  $p = Get-ChildItem "$env:LOCALAPPDATA\Programs\Python\Python3*\python.exe" -ErrorAction SilentlyContinue |
       Sort-Object FullName -Descending | Select-Object -First 1
  if ($p) { return $p.FullName }
  return $null
}

Write-Host "=== Radar de Teatros - Instalacao ===" -ForegroundColor Cyan

# 1) Python
$py = Find-Python
if (-not $py) {
  Write-Host "Python nao encontrado. Instalando (pode demorar alguns minutos)..." -ForegroundColor Yellow
  if (-not (Get-Command winget -ErrorAction SilentlyContinue)) {
    Write-Host "winget nao disponivel. Instale o Python em https://www.python.org/downloads/ (marque 'Add to PATH') e rode este instalador de novo." -ForegroundColor Red
    Start-Process "https://www.python.org/downloads/"
    exit 1
  }
  winget install --id Python.Python.3.12 -e --silent --accept-package-agreements --accept-source-agreements
  $py = Find-Python
  if (-not $py) {
    Write-Host "Python foi instalado, mas nao foi localizado. Feche esta janela e rode instalar.bat de novo." -ForegroundColor Red
    exit 1
  }
}
Write-Host "Python OK: $py" -ForegroundColor Green

# 2) Ambiente virtual + dependencias
if (-not (Test-Path ".venv\Scripts\python.exe")) {
  Write-Host "Criando ambiente virtual..."
  & $py -m venv .venv
}
$vpy = Join-Path $proj ".venv\Scripts\python.exe"
& $vpy -m pip install --upgrade pip --quiet
if ((Test-Path "requirements.txt") -and ((Get-Item "requirements.txt").Length -gt 0)) {
  Write-Host "Instalando dependencias..."
  & $vpy -m pip install -r requirements.txt
} else {
  Write-Host "requirements.txt vazio ou ausente: nada a instalar."
}

# 3) Pasta do banco de dados do usuario
$dados = Join-Path ([Environment]::GetFolderPath('MyDocuments')) 'Banco-localiza-teatro'
New-Item -ItemType Directory -Path $dados -Force | Out-Null
Set-Content -Path (Join-Path $proj 'dados_dir.txt') -Value $dados -Encoding ASCII
Write-Host "Pasta de dados: $dados" -ForegroundColor Green

# 4) Atalho na area de trabalho
$desktop = [Environment]::GetFolderPath('Desktop')
$ws = New-Object -ComObject WScript.Shell
$lnk = $ws.CreateShortcut((Join-Path $desktop 'Localiza Teatros.lnk'))
$lnk.TargetPath = Join-Path $proj 'abrir.bat'
$lnk.WorkingDirectory = $proj
$lnk.WindowStyle = 7
$lnk.Description = 'Abre o Radar de Teatros'
$lnk.Save()
Write-Host "Atalho criado na area de trabalho: Localiza Teatros" -ForegroundColor Green

Write-Host ""
Write-Host "Pronto! De dois cliques em 'Localiza Teatros' na area de trabalho." -ForegroundColor Cyan
