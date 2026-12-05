$ErrorActionPreference = 'Stop'
$commit = '65da82e2acf370e35743a716ed161e45dcc9bbb9'
$base = "https://raw.githubusercontent.com/marcocigolotti-tech/missione-puccini-open-day/$commit"
$dest = Join-Path $PSScriptRoot 'Missione_Scienze_Autonoma.zip'
$tmp = Join-Path ([System.IO.Path]::GetTempPath()) ([guid]::NewGuid().ToString())
New-Item -ItemType Directory -Path $tmp | Out-Null
try {
  $files = @('index.html','bambina.png','bambino.png','ciotola.png','barattolo.png','setaccio.png','becher.png','cucchiaio.png','imbuto.png','fornello.png','ghiaia.png','segatura.png','sabbia.png','sale.png','piattino.png','acqua.png','calore.png','ciotola_banco.png','becher_banco.png','barattolo_miscela.png','barattolo_vuoto.png','tappo.png')
  foreach ($file in $files) { Invoke-WebRequest -UseBasicParsing -Uri "$base/scienze/$file" -OutFile (Join-Path $tmp $file) }
  Invoke-WebRequest -UseBasicParsing -Uri "$base/logo_istituto_trasparente.png" -OutFile (Join-Path $tmp 'logo_istituto_trasparente.png')
  $index = Join-Path $tmp 'index.html'
  $html = [IO.File]::ReadAllText($index)
  $html = $html.Replace('La Sfida dei Miscugli | Missione Puccini','Missione Scienze - La Sfida dei Miscugli').Replace('<a href="../index.html"><img src="../logo_istituto_trasparente.png" alt=""> Missione Puccini · Home</a>','<span><img src="logo_istituto_trasparente.png" alt=""> Missione Scienze</span>')
  if ($html.Contains('../index.html') -or $html.Contains('../logo_istituto_trasparente.png')) { throw 'Percorsi originali non sostituiti.' }
  [IO.File]::WriteAllText($index,$html,(New-Object System.Text.UTF8Encoding($false)))
  Compress-Archive -Path "$tmp\*" -DestinationPath $dest -Force
  Write-Host "ZIP creato: $dest"
} finally { Remove-Item -Recurse -Force $tmp }
