# B4TECH Outils : onglet « Logiciels » (installation par winget) et onglet « Pilotes » (Windows Update, fabricant, sauvegarde).
# Ce fichier est embarqué dans « B4TECH Outils.exe » (voir construire.sh). Il marche aussi seul : powershell -File B4TECH-Outils.ps1
param([switch]$Verifier, [string]$Capture, [string]$Code)
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Windows.Forms, System.Drawing
[System.Windows.Forms.Application]::EnableVisualStyles()
$Version = '1.0'

# Catégorie | Nom | identifiant winget | source | préréglages (E = Essentiels, T = Technicien) | clé du site
@@LISTE@@ -split "`r?`n" | Where-Object { $_ } | ForEach-Object {
  $c = $_.Split('|'); [pscustomobject]@{ Cat = $c[0]; Nom = $c[1]; Id = $c[2]; Source = $c[3]; Pre = $c[4]; Cle = $c[5] }
}

$Marine = [Drawing.Color]::FromArgb(15, 29, 69); $Jaune = [Drawing.Color]::FromArgb(255, 199, 44); $Violet = [Drawing.Color]::FromArgb(90, 42, 214)
$Fond = [Drawing.Color]::FromArgb(243, 246, 253); $Rouge = [Drawing.Color]::FromArgb(200, 50, 30); $Blanc = [Drawing.Color]::White
$Bord = [Drawing.Color]::FromArgb(227, 232, 242); $Gris = [Drawing.Color]::FromArgb(110, 120, 150); $Bleu = [Drawing.Color]::FromArgb(36, 70, 238)
$Gras = New-Object Drawing.Font('Segoe UI Semibold', 10.5); $Normal = New-Object Drawing.Font('Segoe UI', 10.5)
$Couleurs = @{ 'vcredist' = '#68217a'; 'vcredist86' = '#68217a'; 'dotnet' = '#512bd4'; 'dotnet9' = '#512bd4'; 'directx' = '#107c10'; 'temurin' = '#ff1464'; 'chrome' = '#4285f4'; 'firefox' = '#ff7139'; 'brave' = '#fb542b'; 'opera' = '#ff1b2d'; 'microsoft-365' = '#d83b01'; 'libreoffice' = '#18a303'; 'onlyoffice' = '#ff6f3d'; 'acrobat-reader' = '#ec1c24'; 'sumatrapdf' = '#f2b01e'; 'pdf24' = '#e53935'; 'thunderbird' = '#0a84ff'; 'vlc' = '#ff8800'; 'audacity' = '#0000cc'; 'obs' = '#302e31'; 'handbrake' = '#c8102e'; 'gimp' = '#5c5543'; 'inkscape' = '#000000'; 'paintnet' = '#1f6fd0'; 'irfanview' = '#d32f2f'; 'sharex' = '#2f9be7'; 'greenshot' = '#3cb043'; 'whatsapp' = '#25d366'; 'telegram' = '#26a5e4'; 'zoom' = '#0b5cff'; 'teams' = '#5059c9'; '7-zip' = '#000000'; 'notepad-plus-plus' = '#90e59a'; 'everything' = '#ff9800'; 'powertoys' = '#0078d4'; 'windirstat' = '#3f51b5'; 'bleachbit' = '#bf3b2c'; 'bcuninstaller' = '#455a64'; 'malwarebytes' = '#0d3ecc'; 'bitwarden' = '#175ddc'; 'keepassxc' = '#6cac4d'; 'veracrypt' = '#2b4c7e'; 'sysinternals' = '#0078d4'; 'intel-dsa' = '#0068b5'; 'nvidia-app' = '#76b900'; 'cpu-z' = '#7b1fa2'; 'hwmonitor' = '#c62828'; 'hwinfo' = '#00897b'; 'gpu-z' = '#2e7d32'; 'crystaldiskinfo' = '#1e88e5'; 'crystaldiskmark' = '#1565c0'; 'rufus' = '#2c8a3c'; 'ventoy' = '#3d7cc9'; 'etcher' = '#2f3640'; 'virtualbox' = '#183a61'; 'anydesk' = '#ef443b'; 'teamviewer' = '#0e8ee9'; 'wireshark' = '#1679a7'; 'advanced-ip-scanner' = '#e65100'; 'putty' = '#3949ab'; 'winscp' = '#1b5e20'; 'vscode' = '#007acc'; 'python' = '#3776ab'; 'git' = '#f05032'; 'klite' = '#1e88e5'; 'imageglass' = '#00a2ed'; 'spotify' = '#1db954'; 'discord' = '#5865f2'; 'googledrive' = '#1fa463'; 'dropbox' = '#0061ff'; 'onedrive' = '#0364b8'; 'revo' = '#e53935'; 'terminal' = '#2d2d2d'; 'pwsh' = '#2671be'; 'steam' = '#1b2838'; 'kaspersky-free' = '#00a88e'; 'kaspersky-standard' = '#00a88e'; 'kaspersky-plus' = '#00a88e'; 'kaspersky-premium' = '#00a88e'; 'avast' = '#ff7800'; 'avg' = '#1f9e3a'; 'avira' = '#e3001b'; 'bitdefender-free' = '#ed1c24'; 'bitdefender' = '#ed1c24'; 'norton' = '#222222'; 'eset' = '#0096a1' }
$Palette = '#2446ee', '#5a2ad6', '#ff6242', '#13a05f', '#0f1d45', '#e65100', '#00897b', '#c2185b'

# ---------- Outils de dessin : coins arrondis, double tampon ----------
function Arrondi([Drawing.RectangleF]$r, [float]$rad) {
  $p = New-Object Drawing.Drawing2D.GraphicsPath; $d = $rad * 2
  $p.AddArc($r.X, $r.Y, $d, $d, 180, 90); $p.AddArc($r.Right - $d, $r.Y, $d, $d, 270, 90)
  $p.AddArc($r.Right - $d, $r.Bottom - $d, $d, $d, 0, 90); $p.AddArc($r.X, $r.Bottom - $d, $d, $d, 90, 90); $p.CloseFigure(); $p }
function Rond($c, $rad) {
  $maj = { param($s, $e) if ($s.Width -gt 0 -and $s.Height -gt 0) { $s.Region = New-Object Drawing.Region((Arrondi (New-Object Drawing.RectangleF(0, 0, $s.Width, $s.Height)) 8)) } }
  $c.add_Resize($maj); & $maj $c $null }
$DB = [Windows.Forms.Control].GetProperty('DoubleBuffered', [Reflection.BindingFlags]'NonPublic,Instance')
function Lisse($c) { $DB.SetValue($c, $true, $null) }
function Initiales([string]$nom) {
  $w = @([regex]::Matches(($nom -replace '\(.*$', ''), '[A-Za-z0-9+]+') | ForEach-Object Value | Where-Object { $_ -notin 'et', 'and', 'y' })
  if (-not $w.Count) { return $nom.Substring(0, [Math]::Min(2, $nom.Length)) }
  if ($w.Count -eq 1) { $m = $w[0]; return ($m.Substring(0, 1).ToUpper() + $m.Substring(1, [Math]::Min(1, $m.Length - 1)).ToLower()) }
  ($w[0].Substring(0, 1) + $w[1].Substring(0, 1)).ToUpper() }

# ---------- Fenêtre et en-tête dégradé ----------
$f = New-Object Windows.Forms.Form
$f.Text = "B4TECH Outils $Version"; $f.Size = New-Object Drawing.Size(1120, 800); $f.StartPosition = 'CenterScreen'
$f.BackColor = $Fond; $f.Font = New-Object Drawing.Font('Segoe UI', 10); $f.MinimumSize = New-Object Drawing.Size(940, 660)
try { $f.Icon = [Drawing.Icon]::ExtractAssociatedIcon([Diagnostics.Process]::GetCurrentProcess().MainModule.FileName) } catch {}
$haut = New-Object Windows.Forms.Panel; $haut.Dock = 'Top'; $haut.Height = 96; Lisse $haut
$logoImg = $null
if ($B4Logo) { $logoImg = [Drawing.Image]::FromStream((New-Object IO.MemoryStream(, $B4Logo))) }
elseif ($PSScriptRoot -and (Test-Path (Join-Path $PSScriptRoot 'logo.png'))) { $logoImg = [Drawing.Image]::FromFile((Join-Path $PSScriptRoot 'logo.png')) }
$script:onglet = 0; $script:pastilles = @()
$haut.add_Paint({ param($s, $e)
  $g = $e.Graphics; $g.SmoothingMode = 'AntiAlias'; $g.TextRenderingHint = 'ClearTypeGridFit'
  $br = New-Object Drawing.Drawing2D.LinearGradientBrush((New-Object Drawing.Rectangle(0, 0, $s.Width, $s.Height)), $Marine, $Violet, 0.0); $g.FillRectangle($br, 0, 0, $s.Width, $s.Height)
  $g.FillEllipse((New-Object Drawing.SolidBrush([Drawing.Color]::FromArgb(28, 255, 255, 255))), ($s.Width - 260), -120, 300, 300)
  $g.FillPath([Drawing.Brushes]::White, (Arrondi (New-Object Drawing.RectangleF(20, 13, 70, 70)) 16))
  if ($logoImg) { $g.DrawImage($logoImg, 25, 18, 60, 60) }
  $g.DrawString('B4TECH Outils', (New-Object Drawing.Font('Segoe UI', 20, [Drawing.FontStyle]::Bold)), [Drawing.Brushes]::White, 104, 14)
  $g.DrawString('Logiciels gratuits et pilotes officiels, en quelques clics', (New-Object Drawing.Font('Segoe UI', 10.5)), (New-Object Drawing.SolidBrush($Jaune)), 107, 54)
  # Onglets en pastilles, à droite
  $script:pastilles = @(); $x = $s.Width - 24; $fo = New-Object Drawing.Font('Segoe UI Semibold', 11)
  foreach ($k in 1, 0) {
    $t = @('Logiciels', 'Pilotes')[$k]; $w = [int]$g.MeasureString($t, $fo).Width + 36; $x -= $w
    $r = New-Object Drawing.RectangleF($x, 28, $w, 40); $script:pastilles += , @($k, $r)
    if ($script:onglet -eq $k) { $g.FillPath((New-Object Drawing.SolidBrush($Jaune)), (Arrondi $r 20)); $c = $Marine }
    else { $g.FillPath((New-Object Drawing.SolidBrush([Drawing.Color]::FromArgb(40, 255, 255, 255))), (Arrondi $r 20)); $c = $Blanc }
    $sf = New-Object Drawing.StringFormat; $sf.Alignment = 'Center'; $sf.LineAlignment = 'Center'
    $g.DrawString($t, $fo, (New-Object Drawing.SolidBrush($c)), $r, $sf); $x -= 10 } })
$haut.add_MouseClick({ param($s, $e) foreach ($p in $script:pastilles) { if ($p[1].Contains($e.X, $e.Y)) { Montrer $p[0] } } })
$haut.add_MouseMove({ param($s, $e) $s.Cursor = $(if (@($script:pastilles | Where-Object { $_[1].Contains($e.X, $e.Y) }).Count) { 'Hand' } else { 'Default' }) })
$haut.add_Resize({ $haut.Invalidate() })

$corps = New-Object Windows.Forms.Panel; $corps.Dock = 'Fill'; $corps.BackColor = $Fond
$pL = New-Object Windows.Forms.Panel; $pL.Dock = 'Fill'; $pL.BackColor = $Fond
$pP = New-Object Windows.Forms.Panel; $pP.Dock = 'Fill'; $pP.BackColor = $Fond; $pP.Visible = $false; $pP.Padding = New-Object Windows.Forms.Padding(16, 14, 0, 14)
$corps.Controls.Add($pL); $corps.Controls.Add($pP)
function Montrer($i) { $script:onglet = $i; $pL.Visible = ($i -eq 0); $pP.Visible = ($i -eq 1); $haut.Invalidate(); [Windows.Forms.Application]::DoEvents() }

function Bouton($parent, $texte, $y, $couleur, $encre) {
  $b = New-Object Windows.Forms.Button; $b.Text = $texte; $b.Size = New-Object Drawing.Size(330, 42); $b.Location = New-Object Drawing.Point(14, $y)
  $b.FlatStyle = 'Flat'; $b.FlatAppearance.BorderSize = 0; $b.BackColor = $couleur; $b.ForeColor = $encre; $b.Font = $Gras; $b.Cursor = 'Hand'
  $a = $couleur.ToArgb(); if ($a -eq $Fond.ToArgb()) { $b.BackColor = $Blanc }
  $b.FlatAppearance.MouseOverBackColor = $(if ($a -eq $Jaune.ToArgb()) { [Drawing.Color]::FromArgb(255, 212, 90) } elseif ($a -eq $Marine.ToArgb()) { $Bleu } else { [Drawing.Color]::FromArgb(232, 237, 252) })
  $parent.Controls.Add($b); Rond $b 8; $b }
function Journal($parent, $y) {
  $j = New-Object Windows.Forms.TextBox; $j.Multiline = $true; $j.ReadOnly = $true; $j.ScrollBars = 'Vertical'; $j.BorderStyle = 'None'
  $j.Location = New-Object Drawing.Point(14, $y); $j.Size = New-Object Drawing.Size(330, (600 - $y)); $j.Anchor = 'Top,Bottom,Left'
  $j.Font = New-Object Drawing.Font('Consolas', 9); $j.BackColor = $Blanc; $parent.Controls.Add($j); $j }
function Ecrire($j, $t) { $j.AppendText($t + [Environment]::NewLine); [Windows.Forms.Application]::DoEvents() }
function Attendre($job) { while ($job.State -eq 'Running') { [Windows.Forms.Application]::DoEvents(); Start-Sleep -Milliseconds 200 }; $r = Receive-Job $job -ErrorAction SilentlyContinue; Remove-Job $job -Force; $r }
function Pastille($parent, $texte) {
  $b = New-Object Windows.Forms.Button; $b.Text = $texte; $b.AutoSize = $true; $b.AutoSizeMode = 'GrowAndShrink'; $b.Padding = New-Object Windows.Forms.Padding(10, 3, 10, 3)
  $b.Margin = New-Object Windows.Forms.Padding(0, 0, 8, 8); $b.FlatStyle = 'Flat'; $b.FlatAppearance.BorderSize = 1; $b.FlatAppearance.BorderColor = $Bord
  $b.BackColor = $Blanc; $b.ForeColor = $Marine; $b.Font = New-Object Drawing.Font('Segoe UI Semibold', 9.5); $b.Cursor = 'Hand'
  $b.FlatAppearance.MouseOverBackColor = [Drawing.Color]::FromArgb(232, 237, 252); $parent.Controls.Add($b); Rond $b 8; $b }

# =================== Onglet Logiciels : grille de tuiles à cocher ===================
$arbre = New-Object Windows.Forms.Panel; $arbre.Dock = 'Fill'; $arbre.BackColor = $Fond
$filtres = New-Object Windows.Forms.Panel; $filtres.Dock = 'Top'; $filtres.Height = 150; $filtres.BackColor = $Fond
# Recherche (avec texte d'aide) et code du site
$boite = New-Object Windows.Forms.Panel; $boite.Location = New-Object Drawing.Point(20, 16); $boite.Size = New-Object Drawing.Size(420, 44); $boite.BackColor = $Blanc; Rond $boite 10
$boite.add_Paint({ param($s, $e) $g = $e.Graphics; $g.SmoothingMode = 'AntiAlias'; $pn = New-Object Drawing.Pen($Gris, 2); $g.DrawEllipse($pn, 14, 13, 13, 13); $g.DrawLine($pn, 25, 24, 30, 29) })
$q = New-Object Windows.Forms.TextBox; $q.BorderStyle = 'None'; $q.Font = New-Object Drawing.Font('Segoe UI', 11.5); $q.Location = New-Object Drawing.Point(42, 11); $q.Width = 360; $q.ForeColor = $Marine
$Aide = 'Chercher un logiciel ou une catégorie…'; $script:vide = $true; $q.Text = $Aide; $q.ForeColor = $Gris; $boite.Controls.Add($q)
$q.add_Enter({ if ($script:vide) { $script:vide = $false; $q.Text = ''; $q.ForeColor = $Marine } })
$q.add_Leave({ if (-not $q.Text) { $script:vide = $true; $q.Text = $Aide; $q.ForeColor = $Gris } })
$boite.add_Click({ $q.Focus() })
$lc = New-Object Windows.Forms.Label; $lc.Text = 'Code du site b4tech-cours.com'; $lc.AutoSize = $true; $lc.ForeColor = $Gris; $lc.Anchor = 'Top,Right'
$champCode = New-Object Windows.Forms.TextBox; $champCode.Font = New-Object Drawing.Font('Consolas', 11); $champCode.BorderStyle = 'FixedSingle'; $champCode.Size = New-Object Drawing.Size(230, 30); $champCode.Anchor = 'Top,Right'
$bCode = New-Object Windows.Forms.Button; $bCode.Text = 'Appliquer'; $bCode.Size = New-Object Drawing.Size(110, 32); $bCode.FlatStyle = 'Flat'; $bCode.FlatAppearance.BorderSize = 0; $bCode.BackColor = $Jaune; $bCode.ForeColor = $Marine; $bCode.Font = $Gras; $bCode.Cursor = 'Hand'; $bCode.Anchor = 'Top,Right'; Rond $bCode 8
$cats = New-Object Windows.Forms.FlowLayoutPanel; $cats.Location = New-Object Drawing.Point(20, 72); $cats.Size = New-Object Drawing.Size(900, 76); $cats.Anchor = 'Top,Left,Right'; $cats.BackColor = $Fond
$filtres.Controls.AddRange(@($boite, $lc, $champCode, $bCode, $cats))
function PlacerCode { $w = $filtres.ClientSize.Width; $lc.Location = New-Object Drawing.Point(($w - 362), 2); $champCode.Location = New-Object Drawing.Point(($w - 362), 22); $bCode.Location = New-Object Drawing.Point(($w - 128), 21); $cats.Width = $w - 40 }
$filtres.add_Resize({ PlacerCode })
$f.Add_Shown({ $f.ActiveControl = $champCode })

$grille = New-Object Windows.Forms.FlowLayoutPanel; $grille.Dock = 'Fill'; $grille.AutoScroll = $true; $grille.BackColor = $Fond; $grille.Padding = New-Object Windows.Forms.Padding(14, 4, 14, 14); Lisse $grille
$arbre.Controls.Add($grille); $arbre.Controls.Add($filtres)

# Tuile : logo rond aux initiales, nom, rond à cocher, bande « Ajouté »
$Peindre = { param($s, $e)
  $o = $s.Tag; $g = $e.Graphics; $g.SmoothingMode = 'AntiAlias'; $g.TextRenderingHint = 'ClearTypeGridFit'
  $r = New-Object Drawing.RectangleF(1, 1, ($s.Width - 3), ($s.Height - 3)); $ch = Arrondi $r 14
  $g.FillPath($(if ($o.Checked) { New-Object Drawing.SolidBrush([Drawing.Color]::FromArgb(246, 248, 255)) } else { [Drawing.Brushes]::White }), $ch)
  if ($o.Checked) { $g.SetClip($ch); $g.FillRectangle((New-Object Drawing.SolidBrush($Bleu)), 0, ($s.Height - 27), $s.Width, 27); $g.ResetClip()
    $sf = New-Object Drawing.StringFormat; $sf.Alignment = 'Center'; $sf.LineAlignment = 'Center'
    $g.DrawString('✓ Ajouté', (New-Object Drawing.Font('Segoe UI Semibold', 9.5)), [Drawing.Brushes]::White, (New-Object Drawing.RectangleF(0, ($s.Height - 27), $s.Width, 26)), $sf) }
  $pc = $(if ($o.Checked) { $Bleu } elseif ($o.Survol) { [Drawing.Color]::FromArgb(160, 178, 230) } else { $Bord })
  $g.DrawPath((New-Object Drawing.Pen($pc, $(if ($o.Checked) { 2 } else { 1 }))), $ch)
  $cx = [int](($s.Width - 60) / 2)
  $g.FillEllipse([Drawing.Brushes]::White, $cx, 16, 60, 60); $g.DrawEllipse((New-Object Drawing.Pen($Bord)), $cx, 16, 60, 60)
  $g.FillEllipse((New-Object Drawing.SolidBrush($o.Couleur)), ($cx + 6), 22, 48, 48)
  $sf = New-Object Drawing.StringFormat; $sf.Alignment = 'Center'; $sf.LineAlignment = 'Center'
  $g.DrawString($o.Init, (New-Object Drawing.Font('Segoe UI', 12, [Drawing.FontStyle]::Bold)), [Drawing.Brushes]::White, (New-Object Drawing.RectangleF(($cx + 6), 22, 48, 48)), $sf)
  $sf2 = New-Object Drawing.StringFormat; $sf2.Alignment = 'Center'; $sf2.Trimming = 'EllipsisWord'
  $g.DrawString($o.Court, $Gras, (New-Object Drawing.SolidBrush($Marine)), (New-Object Drawing.RectangleF(8, 84, ($s.Width - 16), 40)), $sf2)
  if ($o.Checked) { $g.FillEllipse((New-Object Drawing.SolidBrush($Bleu)), ($s.Width - 31), 10, 21, 21)
    $pn = New-Object Drawing.Pen([Drawing.Color]::White, 2.4); $g.DrawLines($pn, [Drawing.PointF[]]@((New-Object Drawing.PointF(($s.Width - 26), 20.5)), (New-Object Drawing.PointF(($s.Width - 22), 24.5)), (New-Object Drawing.PointF(($s.Width - 15), 16)))) }
  else { $g.DrawEllipse((New-Object Drawing.Pen([Drawing.Color]::FromArgb(184, 192, 214), 1.6)), ($s.Width - 31), 10, 21, 21) } }
$infob = New-Object Windows.Forms.ToolTip
$script:tuiles = New-Object Collections.ArrayList
foreach ($l in $Liste) {
  $hex = $Couleurs[$l.Cle]; if (-not $hex) { $hex = $Palette[([int][char]$l.Nom[0] + $l.Nom.Length) % $Palette.Count] }
  $o = [pscustomobject]@{ Checked = $false; Tag = $l; Survol = $false; Couleur = [Drawing.ColorTranslator]::FromHtml($hex); Init = (Initiales $l.Nom); Court = ($l.Nom -replace '\s*\(Office.*\)$', ''); Ctl = $null }
  $t = New-Object Windows.Forms.Panel; $t.Size = New-Object Drawing.Size(156, 152); $t.Margin = New-Object Windows.Forms.Padding(6); $t.BackColor = $Fond; $t.Cursor = 'Hand'; $t.Tag = $o; Lisse $t
  $o.Ctl = $t; $t.add_Paint($Peindre); $infob.SetToolTip($t, "$($l.Nom)  ·  $($l.Cat)")
  $t.add_MouseEnter({ param($s, $e) $s.Tag.Survol = $true; $s.Invalidate() }); $t.add_MouseLeave({ param($s, $e) $s.Tag.Survol = $false; $s.Invalidate() })
  $t.add_Click({ param($s, $e) $s.Tag.Checked = -not $s.Tag.Checked; $s.Invalidate(); Compter })
  [void]$script:tuiles.Add($o); $grille.Controls.Add($t) }

# Catégories et sélections rapides
$script:cat = ''
function Filtrer {
  if ($script:vide) { $m = '' } else { $m = $q.Text.Trim().ToLower() }
  $grille.SuspendLayout()
  foreach ($o in $script:tuiles) { $o.Ctl.Visible = ((-not $script:cat -or $o.Tag.Cat -eq $script:cat) -and (-not $m -or $o.Tag.Nom.ToLower().Contains($m) -or $o.Tag.Cat.ToLower().Contains($m))) }
  $grille.ResumeLayout() }
$q.add_TextChanged({ Filtrer })
$script:bcats = @()
foreach ($c in @('') + @($Liste | ForEach-Object Cat | Select-Object -Unique)) {
  $b = Pastille $cats $(if ($c) { $c } else { 'Tous' }); $b.Tag = $c; $script:bcats += $b
  $b.add_Click({ param($s, $e) $script:cat = $s.Tag
    foreach ($x in $script:bcats) { $on = ($x.Tag -eq $script:cat); $x.BackColor = $(if ($on) { $Marine } else { $Blanc }); $x.ForeColor = $(if ($on) { $Blanc } else { $Marine }) }
    Filtrer }) }
$script:bcats[0].BackColor = $Marine; $script:bcats[0].ForeColor = $Blanc

# Barre du bas : sélections, nombre choisi, mise à jour, installation
$basL = New-Object Windows.Forms.Panel; $basL.Dock = 'Bottom'; $basL.Height = 72; $basL.BackColor = $Blanc
$basL.add_Paint({ param($s, $e) $e.Graphics.DrawLine((New-Object Drawing.Pen($Bord)), 0, 0, $s.Width, 0) })
$selF = New-Object Windows.Forms.FlowLayoutPanel; $selF.Location = New-Object Drawing.Point(18, 20); $selF.Size = New-Object Drawing.Size(420, 40); $selF.BackColor = $Blanc
$bE = Pastille $selF '★  Essentiels'; $bT = Pastille $selF '✚  Technicien'; $bA = Pastille $selF 'Tout décocher'
$nb = New-Object Windows.Forms.Label; $nb.AutoSize = $true; $nb.Font = $Gras; $nb.ForeColor = $Marine; $nb.Anchor = 'Top,Right'
$bU = New-Object Windows.Forms.Button; $bU.Text = 'Tout mettre à jour'; $bU.Size = New-Object Drawing.Size(170, 44); $bU.FlatStyle = 'Flat'; $bU.FlatAppearance.BorderColor = $Marine; $bU.FlatAppearance.BorderSize = 2; $bU.BackColor = $Blanc; $bU.ForeColor = $Marine; $bU.Font = $Gras; $bU.Cursor = 'Hand'; $bU.Anchor = 'Top,Right'; Rond $bU 8
$bI = New-Object Windows.Forms.Button; $bI.Text = 'Installer'; $bI.Size = New-Object Drawing.Size(190, 44); $bI.FlatStyle = 'Flat'; $bI.FlatAppearance.BorderSize = 0; $bI.BackColor = $Jaune; $bI.ForeColor = $Marine; $bI.Font = New-Object Drawing.Font('Segoe UI', 11, [Drawing.FontStyle]::Bold); $bI.Cursor = 'Hand'; $bI.Anchor = 'Top,Right'; Rond $bI 8
$bI.FlatAppearance.MouseOverBackColor = [Drawing.Color]::FromArgb(255, 212, 90)
$basL.Controls.AddRange(@($selF, $nb, $bU, $bI))
function PlacerBas { $w = $basL.ClientSize.Width; $bI.Location = New-Object Drawing.Point(($w - 210), 14); $bU.Location = New-Object Drawing.Point(($w - 392), 14); $nb.Location = New-Object Drawing.Point(($w - 392 - $nb.Width - 18), 26) }
$basL.add_Resize({ PlacerBas })
$jL = New-Object Windows.Forms.TextBox; $jL.Multiline = $true   # journal gardé en mémoire (non affiché)
$barre = New-Object Windows.Forms.ProgressBar
$pL.Controls.Add($arbre); $pL.Controls.Add($basL)

function Feuilles { $script:tuiles }
function Compter { $k = @($script:tuiles | Where-Object Checked).Count; $nb.Text = "$k logiciel(s) choisi(s)"; $bI.Text = $(if ($k) { "Installer ($k)" } else { 'Installer' }); PlacerBas }
function Cocher([scriptblock]$test) { foreach ($o in $script:tuiles) { $o.Checked = [bool](& $test $o.Tag); $o.Ctl.Invalidate() }; Compter }
$bE.add_Click({ Cocher { param($t) $t.Pre -like '*E*' } }); $bT.add_Click({ Cocher { param($t) $t.Pre -like '*T*' } }); $bA.add_Click({ Cocher { param($t) $false } })
# Code du site : « B4.chrome.vlc.7-zip » (clés séparées par des points)
function AppliquerCode([string]$c) {
  $cles = @($c.Trim() -replace '^B4\.?', '' -split '\.' | Where-Object { $_ })
  if (-not $cles.Count) { return 0 }
  Cocher { param($t) $cles -contains $t.Cle }
  @($script:tuiles | Where-Object Checked).Count }
$bCode.add_Click({
  $k = AppliquerCode $champCode.Text
  if ($k) { Ecrire $jL "Code appliqué : $k logiciel(s) coché(s)." } else { [Windows.Forms.MessageBox]::Show("Code non reconnu. Copiez-le depuis la page Logiciels du site.", 'B4TECH Outils') | Out-Null } })

function Winget([string[]]$arguments) {
  $p = Start-Process winget -ArgumentList $arguments -WindowStyle Hidden -PassThru
  while (-not $p.HasExited) { [Windows.Forms.Application]::DoEvents(); Start-Sleep -Milliseconds 150 }
  $p.ExitCode }
function OccupeL($oui) { foreach ($b in @($bE, $bT, $bA, $bI, $bU, $bCode)) { $b.Enabled = -not $oui }; $arbre.Enabled = -not $oui; $f.UseWaitCursor = $oui }
# ---------- Avancement animé de l'installation : une ligne par logiciel, pourcentage, roue qui tourne ----------
$Piste = [Drawing.Color]::FromArgb(221, 227, 242); $Vert = [Drawing.Color]::FromArgb(19, 160, 95); $Bleu = [Drawing.Color]::FromArgb(36, 70, 238)
$pro = New-Object Windows.Forms.Panel; $pro.Dock = 'Fill'; $pro.BackColor = $Fond; $pro.Visible = $false
$proListe = New-Object Windows.Forms.Panel; $proListe.Dock = 'Fill'; $proListe.AutoScroll = $true; $proListe.BackColor = $Fond
$proHaut = New-Object Windows.Forms.Panel; $proHaut.Dock = 'Top'; $proHaut.Height = 104; $proHaut.BackColor = $Blanc
$proTitre = New-Object Windows.Forms.Label; $proTitre.Font = New-Object Drawing.Font('Segoe UI', 14, [Drawing.FontStyle]::Bold); $proTitre.ForeColor = $Marine; $proTitre.AutoSize = $true; $proTitre.Location = New-Object Drawing.Point(18, 12)
$proTotal = New-Object Windows.Forms.Label; $proTotal.AutoSize = $true; $proTotal.Location = New-Object Drawing.Point(20, 46); $proTotal.ForeColor = $Marine
$proPiste = New-Object Windows.Forms.Panel; $proPiste.Location = New-Object Drawing.Point(20, 74); $proPiste.Height = 14; $proPiste.BackColor = $Piste; $proPiste.Anchor = 'Top,Left,Right'
$proPlein = New-Object Windows.Forms.Panel; $proPlein.Dock = 'Left'; $proPlein.Width = 0; $proPlein.BackColor = $Jaune; $proPiste.Controls.Add($proPlein)
$bRetour = New-Object Windows.Forms.Button; $bRetour.Text = 'Retour à la liste'; $bRetour.Size = New-Object Drawing.Size(170, 36); $bRetour.Anchor = 'Top,Right'
$bRetour.FlatStyle = 'Flat'; $bRetour.FlatAppearance.BorderSize = 0; $bRetour.BackColor = $Marine; $bRetour.ForeColor = $Blanc; $bRetour.Font = $Gras; $bRetour.Visible = $false
$proHaut.Controls.AddRange(@($proTitre, $proTotal, $proPiste, $bRetour))
$pro.Controls.Add($proListe); $pro.Controls.Add($proHaut)
function Largeurs {
  $proPiste.Width = [Math]::Max(100, $proHaut.ClientSize.Width - 40); $bRetour.Location = New-Object Drawing.Point(($proHaut.ClientSize.Width - 190), 12)
  $w = [Math]::Max(300, $proListe.ClientSize.Width - 36 - [Windows.Forms.SystemInformation]::VerticalScrollBarWidth)
  foreach ($r in $proListe.Controls) { $r.Width = $w } }
$pro.add_Resize({ Largeurs }); $proListe.add_Resize({ Largeurs })
$bRetour.add_Click({ $pro.Visible = $false; $arbre.Visible = $true })
$script:lignes = New-Object Collections.ArrayList; $script:tour = 0; $Roue = '◐', '◓', '◑', '◒'

function NouvelleLigne($l, $i) {
  $w = [Math]::Max(300, $proListe.ClientSize.Width - 36)
  $r = New-Object Windows.Forms.Panel; $r.BackColor = $Blanc; $r.Location = New-Object Drawing.Point(18, (14 + $i * 64)); $r.Size = New-Object Drawing.Size($w, 54); $r.Anchor = 'Top,Left,Right'
  $ic = New-Object Windows.Forms.Label; $ic.Text = '○'; $ic.Font = New-Object Drawing.Font('Segoe UI Symbol', 15); $ic.ForeColor = [Drawing.Color]::Silver; $ic.Location = New-Object Drawing.Point(10, 10); $ic.Size = New-Object Drawing.Size(32, 32)
  $nm = New-Object Windows.Forms.Label; $nm.Text = $l.Nom; $nm.Font = $Gras; $nm.ForeColor = $Marine; $nm.AutoSize = $true; $nm.Location = New-Object Drawing.Point(48, 7)
  $st = New-Object Windows.Forms.Label; $st.Text = 'En attente'; $st.ForeColor = [Drawing.Color]::Gray; $st.TextAlign = 'MiddleRight'; $st.Size = New-Object Drawing.Size(260, 22); $st.Location = New-Object Drawing.Point(($w - 276), 7); $st.Anchor = 'Top,Right'
  $tr = New-Object Windows.Forms.Panel; $tr.BackColor = $Piste; $tr.Location = New-Object Drawing.Point(48, 34); $tr.Size = New-Object Drawing.Size(($w - 64), 8); $tr.Anchor = 'Top,Left,Right'
  $pl = New-Object Windows.Forms.Panel; $pl.Dock = 'Left'; $pl.Width = 0; $pl.BackColor = $Jaune; $tr.Controls.Add($pl)
  $r.Controls.AddRange(@($st, $nm, $ic, $tr)); $proListe.Controls.Add($r)
  @{ Ic = $ic; St = $st; Tr = $tr; Pl = $pl; Cible = 0.0; Vu = 0.0; Phase = 'En attente'; Etat = 'attente' } }

# Chaque image : les barres glissent vers leur cible, la roue tourne, la barre générale suit.
$anim = New-Object Windows.Forms.Timer; $anim.Interval = 90
$anim.add_Tick({
  $script:tour++; $somme = 0.0
  foreach ($x in $script:lignes) {
    if ($x.Vu -lt $x.Cible) { $x.Vu = [Math]::Min($x.Cible, $x.Vu + [Math]::Max(0.4, ($x.Cible - $x.Vu) * 0.18)) }
    $x.Pl.Width = [int]($x.Tr.ClientSize.Width * $x.Vu / 100)
    if ($x.Etat -eq 'cours') { $x.Ic.Text = $Roue[$script:tour % 4]; $x.Ic.ForeColor = $Bleu; $x.St.Text = '{0} · {1} %' -f $x.Phase, [int]$x.Vu }
    $somme += $x.Vu }
  if ($script:lignes.Count) {
    $g = $somme / $script:lignes.Count; $proPlein.Width = [int]($proPiste.ClientSize.Width * $g / 100)
    $fini = @($script:lignes | Where-Object { $_.Etat -in 'ok', 'deja', 'echec' }).Count
    $proTotal.Text = '{0} sur {1} logiciel(s) terminé(s)   ·   {2} %' -f $fini, $script:lignes.Count, [int]$g } })

function Finir($x, $etat) {
  $x.Etat = $etat; $x.Cible = 100; $x.Vu = 100; $x.Pl.Width = $x.Tr.ClientSize.Width
  switch ($etat) {
    'ok'    { $x.Ic.Text = '✔'; $x.Ic.ForeColor = $Vert; $x.Pl.BackColor = $Vert; $x.St.Text = 'Installé · 100 %'; $x.St.ForeColor = $Vert }
    'deja'  { $x.Ic.Text = '✔'; $x.Ic.ForeColor = $Bleu; $x.Pl.BackColor = $Bleu; $x.St.Text = 'Déjà installé'; $x.St.ForeColor = $Bleu }
    'web'   { $x.Ic.Text = '➜'; $x.Ic.ForeColor = $Violet; $x.Pl.BackColor = $Violet; $x.St.Text = 'Site officiel ouvert'; $x.St.ForeColor = $Violet }
    'echec' { $x.Ic.Text = '✖'; $x.Ic.ForeColor = $Rouge; $x.Pl.BackColor = $Rouge; $x.St.Text = 'Échec'; $x.St.ForeColor = $Rouge } } }

# Taille du fichier d'installation (en tâche de fond) : adresse lue dans « winget show » (ligne avant l'empreinte SHA256), puis requête HEAD.
$TailleJob = {
  param($id, $src)
  if ($src -ne 'winget') { return [int64]0 }
  $t = @(winget show --id $id --exact --source winget --accept-source-agreements --disable-interactivity 2>$null)
  for ($k = 1; $k -lt $t.Count; $k++) {
    if ($t[$k] -match '\b[0-9A-Fa-f]{64}\b' -and $t[$k - 1] -match '(https?://\S+)') {
      try { return [int64](Invoke-WebRequest $Matches[1] -Method Head -UseBasicParsing -TimeoutSec 15).Headers['Content-Length'] } catch { return [int64]0 } } }
  [int64]0 }

# Octets reçus par les cartes réseau : la différence pendant l'installation donne l'avancement du téléchargement.
function Recu { $t = [int64]0; foreach ($n in [Net.NetworkInformation.NetworkInterface]::GetAllNetworkInterfaces()) { if ($n.OperationalStatus -eq 'Up' -and $n.NetworkInterfaceType -ne 'Loopback') { try { $t += $n.GetIPStatistics().BytesReceived } catch {} } }; $t }
function InstallerUn($l, $x) {
  $x.Etat = 'cours'; $x.Phase = 'Préparation'; $x.Cible = 3; $x.St.ForeColor = $Marine
  $t0 = Get-Date; $r0 = Recu; $total = $null; $vieux = [int64]0; $actif = $t0; $dl = $false; $dlFin = $null
  $job = Start-Job -ScriptBlock $TailleJob -ArgumentList $l.Id, $l.Source
  $p = Start-Process winget -ArgumentList @('install', '--id', $l.Id, '--exact', '--source', $l.Source, '--silent', '--accept-package-agreements', '--accept-source-agreements', '--disable-interactivity') -WindowStyle Hidden -PassThru
  $n = 0
  while (-not $p.HasExited) {
    [Windows.Forms.Application]::DoEvents(); Start-Sleep -Milliseconds 60; $n++
    if ($n % 6) { continue }   # mesure toutes les ~0,4 s ; l'animation reste fluide
    if ($null -eq $total -and $job.State -ne 'Running') { $total = [int64](@(Receive-Job $job -ErrorAction SilentlyContinue) | Select-Object -Last 1) }
    $recu = (Recu) - $r0; $maintenant = Get-Date
    if ($recu - $vieux -gt 150KB) { $actif = $maintenant; if ($recu -gt 1MB) { $dl = $true } }
    $vieux = $recu
    if ($dl -and -not $dlFin) {
      $mo = '{0:N0} Mo' -f ($recu / 1MB)
      if ($total -gt 0) { $mo = '{0:N0} / {1:N0} Mo' -f ([Math]::Min($recu, $total) / 1MB), ($total / 1MB) }
      $x.Phase = "Téléchargement $mo"
      if ($total -gt 0) { $x.Cible = [Math]::Max($x.Cible, 3 + 67 * [Math]::Min(1, $recu / $total)) } else { $x.Cible = [Math]::Max($x.Cible, 3 + 62 * (1 - [Math]::Exp(-$recu / 150MB))) }
      if (($total -gt 0 -and $recu -ge $total * 0.98) -or ($maintenant - $actif).TotalSeconds -gt 3) { $dlFin = $maintenant } }
    if ($dlFin) { $x.Phase = 'Installation'; $x.Cible = [Math]::Max($x.Cible, 70 + 29 * (1 - [Math]::Exp(-($maintenant - $dlFin).TotalSeconds / 20))) }
    elseif (-not $dl -and ($maintenant - $t0).TotalSeconds -gt 8) { $x.Phase = 'Installation'; $x.Cible = [Math]::Max($x.Cible, 95 * (1 - [Math]::Exp(-(($maintenant - $t0).TotalSeconds - 8) / 45))) } }
  Remove-Job $job -Force -ErrorAction SilentlyContinue
  $p.ExitCode }

$bI.add_Click({
  if (-not (Get-Command winget -ErrorAction SilentlyContinue)) { [Windows.Forms.MessageBox]::Show("winget est absent. Installez « App Installer » depuis le Microsoft Store, puis relancez.", 'B4TECH Outils') | Out-Null; return }
  $choix = @(Feuilles | Where-Object Checked | ForEach-Object Tag)
  if (-not $choix.Count) { [Windows.Forms.MessageBox]::Show('Cochez au moins un logiciel.', 'B4TECH Outils') | Out-Null; return }
  OccupeL $true; $jL.Clear(); $barre.Maximum = $choix.Count; $barre.Value = 0; $ok = 0; $deja = 0; $web = 0; $err = @()
  $proListe.Controls.Clear(); $script:lignes.Clear()
  for ($i = 0; $i -lt $choix.Count; $i++) { [void]$script:lignes.Add((NouvelleLigne $choix[$i] $i)) }
  $proTitre.Text = 'Installation en cours…'; $bRetour.Visible = $false; $arbre.Visible = $false; $pro.Visible = $true; Largeurs; $anim.Start()
  for ($i = 0; $i -lt $choix.Count; $i++) {
    $l = $choix[$i]; $x = $script:lignes[$i]
    $proListe.ScrollControlIntoView($proListe.Controls[$i])
    Ecrire $jL "→ $($l.Nom)…"
    if ($l.Source -eq 'web') { Start-Process $l.Id; Finir $x 'web'; Ecrire $jL '   site officiel ouvert'; $web++; $barre.Value++; continue }   # Kaspersky, ESET… : absents de winget
    $code2 = InstallerUn $l $x
    if ($code2 -eq 0) { Finir $x 'ok'; Ecrire $jL '   installé'; $ok++ }
    elseif ($code2 -in -1978335189, -1978335135) { Finir $x 'deja'; Ecrire $jL '   déjà installé'; $deja++ }
    else { Finir $x 'echec'; Ecrire $jL ('   échec (code 0x{0:X8})' -f $code2); $err += $l.Nom }
    $barre.Value++
  }
  for ($k = 0; $k -lt 8; $k++) { [Windows.Forms.Application]::DoEvents(); Start-Sleep -Milliseconds 90 }
  $anim.Stop(); $proPlein.Width = $proPiste.ClientSize.Width
  $proTotal.Text = '{0} installé(s), {1} déjà présent(s), {2} échec(s)   ·   100 %' -f $ok, $deja, $err.Count
  if ($web) { $proTotal.Text += "   ·   $web site(s) ouvert(s) : terminez l'installation dans le navigateur" }
  $proTitre.Text = $(if ($err) { 'Terminé, avec des erreurs' } else { 'Terminé !' }); $bRetour.Visible = $true
  Ecrire $jL ''; Ecrire $jL "Terminé : $ok installé(s), $deja déjà présent(s), $($err.Count) échec(s)."
  if ($err) { Ecrire $jL ('À refaire : ' + ($err -join ', ')) }
  OccupeL $false })
$pL.Controls.Add($pro); $pro.BringToFront()
$bU.add_Click({
  OccupeL $true; $jL.Clear(); Ecrire $jL 'Mise à jour de tous les logiciels connus de winget…'; $barre.Style = 'Marquee'
  $c3 = Winget @('upgrade', '--all', '--silent', '--include-unknown', '--accept-package-agreements', '--accept-source-agreements', '--disable-interactivity')
  $barre.Style = 'Blocks'; Ecrire $jL ('Terminé (code {0}).' -f $c3); OccupeL $false })

# =================== Onglet Pilotes ===================
$cs = Get-CimInstance Win32_ComputerSystem; $bios = Get-CimInstance Win32_BIOS; $os = Get-CimInstance Win32_OperatingSystem
$Modele = $cs.Model; $Serie = "$($bios.SerialNumber)".Trim()
function PageFabricant {
  $m = $cs.Manufacturer
  if ($Modele -match 'Virtual|VMware|VirtualBox|QEMU|KVM') { return $null }
  if ($m -match 'Dell') { if ($Serie) { return "https://www.dell.com/support/home/fr-fr/product-support/servicetag/$Serie/drivers" }; return 'https://www.dell.com/support/home/fr-fr' }
  if ($m -match 'HP|Hewlett') { return 'https://support.hp.com/fr-fr/drivers' }
  if ($m -match 'Lenovo') { return 'https://pcsupport.lenovo.com/fr/fr' }
  if ($m -match 'ASUS') { return 'https://www.asus.com/fr/support/download-center/' }
  if ($m -match 'Acer') { return 'https://www.acer.com/fr-fr/support/drivers-and-manuals' }
  if ($m -match 'Micro-Star|MSI') { return 'https://fr.msi.com/support' }
  if ($m -match 'Gigabyte') { return 'https://www.gigabyte.com/fr/Support' }
  if ($m -match 'ASRock') { return 'https://www.asrock.com/support/index.fr.asp' }
  if ($m -match 'Samsung') { return 'https://www.samsung.com/fr/support/' }
  if ($m -match 'Toshiba|Dynabook') { return 'https://fr.dynabook.com/support/' }
  if ($m -match 'Microsoft') { return 'https://support.microsoft.com/fr-fr/surface' }
  return $null }
$pageFab = PageFabricant

$info = New-Object Windows.Forms.Label; $info.Dock = 'Top'; $info.Height = 74; $info.BackColor = $Blanc; $info.Padding = New-Object Windows.Forms.Padding(18, 10, 6, 6)
$info.Font = New-Object Drawing.Font('Segoe UI Semibold', 11.5); $info.ForeColor = $Marine
$sep = New-Object Windows.Forms.Panel; $sep.Dock = 'Top'; $sep.Height = 12; $sep.BackColor = $Fond
$info.Text = "$($cs.Manufacturer)  ·  $Modele  ·  n° de série : $(if ($Serie) { $Serie } else { 'inconnu' })`n$($os.Caption)  ·  version $($os.Version)"
$liste = New-Object Windows.Forms.ListView; $liste.View = 'Details'; $liste.CheckBoxes = $true; $liste.FullRowSelect = $true
$liste.Dock = 'Fill'; $liste.BackColor = $Blanc; $liste.BorderStyle = 'None'; $liste.Font = $Normal
[void]$liste.Columns.Add('Élément', 420); [void]$liste.Columns.Add('Type', 140); [void]$liste.Columns.Add('État', 120); $liste.ShowGroups = $true
$gPb = New-Object Windows.Forms.ListViewGroup('pb', 'Appareils sans pilote ou en erreur'); $gWu = New-Object Windows.Forms.ListViewGroup('wu', 'Pilotes officiels proposés par Windows Update')
[void]$liste.Groups.Add($gPb); [void]$liste.Groups.Add($gWu)
$dP = New-Object Windows.Forms.Panel; $dP.Dock = 'Right'; $dP.Width = 360
$bScan = Bouton $dP '1. Analyser le PC' 14 $Jaune $Marine
$bInst = Bouton $dP '2. Installer les pilotes cochés' 60 $Marine $Blanc
$bFab = Bouton $dP 'Site du fabricant' 120 $Fond $Marine
$bSave = Bouton $dP 'Sauvegarder les pilotes' 166 $Fond $Marine
$bRest = Bouton $dP 'Restaurer des pilotes' 212 $Fond $Marine
$bDev = Bouton $dP 'Gestionnaire de périphériques' 258 $Fond $Marine
$barreP = New-Object Windows.Forms.ProgressBar; $barreP.Size = New-Object Drawing.Size(330, 14); $barreP.Location = New-Object Drawing.Point(14, 312); $dP.Controls.Add($barreP)
$jP = Journal $dP 336
$milieu = New-Object Windows.Forms.Panel; $milieu.Dock = 'Fill'; $milieu.Controls.Add($liste); $milieu.Controls.Add($sep); $milieu.Controls.Add($info)
$pP.Controls.Add($milieu); $pP.Controls.Add($dP)
if (-not $pageFab) { $bFab.Enabled = $false; $bFab.Text = 'Site du fabricant (non trouvé)' }
function OccupeP($oui) { foreach ($b in @($bScan, $bInst, $bFab, $bSave, $bRest, $bDev)) { $b.Enabled = -not $oui }; if (-not $oui -and -not $pageFab) { $bFab.Enabled = $false }; $f.UseWaitCursor = $oui; $barreP.Style = $(if ($oui) { 'Marquee' } else { 'Blocks' }) }

$bScan.add_Click({
  OccupeP $true; $jP.Clear(); $liste.Items.Clear()
  Ecrire $jP 'Recherche des appareils en erreur…'
  $pb2 = @(Get-CimInstance Win32_PnPEntity | Where-Object { $_.ConfigManagerErrorCode -and $_.ConfigManagerErrorCode -ne 0 })
  foreach ($d in $pb2) {
    $it = New-Object Windows.Forms.ListViewItem($(if ($d.Name) { $d.Name } else { $d.PNPDeviceID })); [void]$it.SubItems.Add($(if ($d.PNPClass) { $d.PNPClass } else { 'Inconnu' })); [void]$it.SubItems.Add("Code $($d.ConfigManagerErrorCode)")
    $it.Group = $gPb; $it.ForeColor = $Rouge; [void]$liste.Items.Add($it) }
  Ecrire $jP "  $($pb2.Count) appareil(s) en erreur."
  Ecrire $jP 'Recherche des pilotes sur Windows Update (1 à 3 minutes)…'
  $job = Start-Job { $s = New-Object -ComObject Microsoft.Update.Session; $q = $s.CreateUpdateSearcher(); $q.Online = $true
    $r = $q.Search("IsInstalled=0 and Type='Driver' and IsHidden=0")
    foreach ($u in $r.Updates) { [pscustomobject]@{ Titre = $u.Title; Id = $u.Identity.UpdateID; Classe = $u.DriverClass } } }
  $res = @(Attendre $job)
  foreach ($u in $res) {
    $it = New-Object Windows.Forms.ListViewItem($u.Titre); [void]$it.SubItems.Add($(if ($u.Classe) { $u.Classe } else { 'Pilote' })); [void]$it.SubItems.Add('À installer')
    $it.Group = $gWu; $it.Checked = $true; $it.Tag = $u.Id; [void]$liste.Items.Add($it) }
  Ecrire $jP "  $($res.Count) pilote(s) officiel(s) proposé(s)."
  if (-not $res.Count -and $pb2.Count -and $pageFab) { Ecrire $jP '  Pour les appareils en erreur : « Site du fabricant ».' }
  OccupeP $false })
$bInst.add_Click({
  $ids = @($liste.Items | Where-Object { $_.Checked -and $_.Tag } | ForEach-Object { $_.Tag })
  if (-not $ids.Count) { [Windows.Forms.MessageBox]::Show("Cliquez d'abord sur « Analyser le PC », puis cochez des pilotes Windows Update.", 'B4TECH Outils') | Out-Null; return }
  if ([Windows.Forms.MessageBox]::Show("Installer $($ids.Count) pilote(s) ?`nUn point de restauration sera créé avant.", 'B4TECH Outils', 'YesNo', 'Question') -ne 'Yes') { return }
  OccupeP $true; Ecrire $jP ''; Ecrire $jP "Installation de $($ids.Count) pilote(s)…"
  $job = Start-Job -ArgumentList (, $ids) { param($ids)
    try { Checkpoint-Computer -Description 'Avant B4TECH Outils' -RestorePointType DEVICE_DRIVER_INSTALL -ErrorAction Stop; 'Point de restauration créé.' } catch { 'Point de restauration non créé.' }
    $s = New-Object -ComObject Microsoft.Update.Session; $q = $s.CreateUpdateSearcher(); $q.Online = $true
    $r = $q.Search("IsInstalled=0 and Type='Driver' and IsHidden=0"); $col = New-Object -ComObject Microsoft.Update.UpdateColl
    foreach ($u in $r.Updates) { if ($ids -contains $u.Identity.UpdateID) { if (-not $u.EulaAccepted) { $u.AcceptEula() }; [void]$col.Add($u) } }
    if (-not $col.Count) { 'Aucun pilote à installer.'; return }
    $d = $s.CreateUpdateDownloader(); $d.Updates = $col; [void]$d.Download()
    $i = $s.CreateUpdateInstaller(); $i.Updates = $col; $x = $i.Install()
    for ($k = 0; $k -lt $col.Count; $k++) { $c = $x.GetUpdateResult($k).ResultCode; "$(if ($c -eq 2) { 'OK  ' } else { "ÉCHEC ($c)" }) $($col.Item($k).Title)" }
    if ($x.RebootRequired) { 'REDÉMARRAGE NÉCESSAIRE' } }
  $out = @(Attendre $job); foreach ($l in $out) { Ecrire $jP "  $l" }; OccupeP $false
  if ($out -contains 'REDÉMARRAGE NÉCESSAIRE') { [Windows.Forms.MessageBox]::Show('Pilotes installés. Redémarrez le PC pour terminer.', 'B4TECH Outils') | Out-Null } })
$bFab.add_Click({ Start-Process $pageFab; Ecrire $jP "Ouverture : $pageFab"; if ($Serie) { Ecrire $jP "Numéro de série à saisir : $Serie" } })
$bDev.add_Click({ Start-Process devmgmt.msc })
$bSave.add_Click({
  $dlg = New-Object Windows.Forms.FolderBrowserDialog; $dlg.Description = 'Dossier de sauvegarde des pilotes (une clé USB par exemple)'
  if ($dlg.ShowDialog() -ne 'OK') { return }
  $dest = Join-Path $dlg.SelectedPath ("Pilotes-$env:COMPUTERNAME-" + (Get-Date -Format 'yyyy-MM-dd')); New-Item -ItemType Directory -Force -Path $dest | Out-Null
  OccupeP $true; Ecrire $jP ''; Ecrire $jP "Sauvegarde dans $dest…"
  $job = Start-Job -ArgumentList $dest { param($d) pnputil /export-driver * $d | Select-Object -Last 3 }
  foreach ($l in @(Attendre $job)) { if ($l) { Ecrire $jP "  $l" } }; OccupeP $false; Ecrire $jP 'Sauvegarde terminée.' })
$bRest.add_Click({
  $dlg = New-Object Windows.Forms.FolderBrowserDialog; $dlg.Description = 'Dossier qui contient les pilotes sauvegardés (fichiers .inf)'
  if ($dlg.ShowDialog() -ne 'OK') { return }
  $src = $dlg.SelectedPath; OccupeP $true; Ecrire $jP ''; Ecrire $jP "Restauration depuis $src…"
  $job = Start-Job -ArgumentList $src { param($s) pnputil /add-driver (Join-Path $s '*.inf') /subdirs /install | Select-Object -Last 4 }
  foreach ($l in @(Attendre $job)) { if ($l) { Ecrire $jP "  $l" } }; OccupeP $false; Ecrire $jP 'Restauration terminée. Redémarrez si Windows le demande.' })

# ---------- Lancement ----------
$f.Controls.Add($corps); $f.Controls.Add($haut)
Compter
Ecrire $jL 'Cochez les logiciels, ou collez le code du site, puis « Installer la sélection ».'
Ecrire $jP 'Cliquez sur « 1. Analyser le PC ».'
if ($pageFab) { Ecrire $jP "Fabricant détecté : $($cs.Manufacturer)" } else { Ecrire $jP "Fabricant non reconnu ($($cs.Manufacturer))." }
if ($Code) { $champCode.Text = $Code; [void](AppliquerCode $Code) }
if ($Verifier) {
  "Logiciels : $(@(Feuilles).Count) ; cochés par le code : $(@(Feuilles | Where-Object Checked).Count) ; PC : $($cs.Manufacturer) $Modele $Serie"
  if ($Capture) { $f.TopMost = $true }
  $f.Add_Shown({ if ($Capture) { foreach ($i in 0, 1) { Montrer $i; [Windows.Forms.Application]::DoEvents(); [Windows.Forms.Application]::DoEvents(); Start-Sleep -Milliseconds 300; [Windows.Forms.Application]::DoEvents(); $bm = New-Object Drawing.Bitmap($f.Width, $f.Height); [Drawing.Graphics]::FromImage($bm).CopyFromScreen($f.Location, [Drawing.Point]::Empty, $f.Size); $bm.Save(($Capture -replace '\.png$', "-$i.png")) }
    # Démonstration de l'avancement (rien n'est installé)
    try {
    Montrer 0; $script:lignes.Clear(); $demo = @(Feuilles | Select-Object -First 5 | ForEach-Object Tag); for ($i = 0; $i -lt $demo.Count; $i++) { [void]$script:lignes.Add((NouvelleLigne $demo[$i] $i)) }
    Finir $script:lignes[0] 'ok'; Finir $script:lignes[1] 'deja'
    $script:lignes[2].Etat = 'cours'; $script:lignes[2].Phase = 'Téléchargement 48,2 Mo'; $script:lignes[2].Cible = 46
    $proTitre.Text = 'Installation en cours…'; $arbre.Visible = $false; $pro.Visible = $true; Largeurs; $anim.Start()
    $t = Get-Date; while (((Get-Date) - $t).TotalSeconds -lt 2) { [Windows.Forms.Application]::DoEvents(); Start-Sleep -Milliseconds 30 }
    [Windows.Forms.Application]::DoEvents(); Start-Sleep -Milliseconds 300; [Windows.Forms.Application]::DoEvents(); $bm = New-Object Drawing.Bitmap($f.Width, $f.Height); [Drawing.Graphics]::FromImage($bm).CopyFromScreen($f.Location, [Drawing.Point]::Empty, $f.Size); $bm.Save(($Capture -replace '\.png$', '-2.png')); $anim.Stop() } catch { "ERREUR démo : $_ ligne $($_.InvocationInfo.ScriptLineNumber)" | Out-File ($Capture -replace '\.png$', '.err') } }; $f.Close() })
}
[void]$f.ShowDialog()
