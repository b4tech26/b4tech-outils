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

$Marine = [Drawing.Color]::FromArgb(15, 29, 69); $Jaune = [Drawing.Color]::FromArgb(255, 199, 44)
$Fond = [Drawing.Color]::FromArgb(243, 246, 253); $Rouge = [Drawing.Color]::FromArgb(200, 50, 30); $Blanc = [Drawing.Color]::White
$Gras = New-Object Drawing.Font('Segoe UI', 10.5, [Drawing.FontStyle]::Bold); $Normal = New-Object Drawing.Font('Segoe UI', 10.5)

# ---------- Fenêtre et en-tête ----------
$f = New-Object Windows.Forms.Form
$f.Text = "B4TECH Outils $Version"; $f.Size = New-Object Drawing.Size(1040, 760); $f.StartPosition = 'CenterScreen'
$f.BackColor = $Blanc; $f.Font = New-Object Drawing.Font('Segoe UI', 10); $f.MinimumSize = New-Object Drawing.Size(900, 640)
try { $f.Icon = [Drawing.Icon]::ExtractAssociatedIcon([Diagnostics.Process]::GetCurrentProcess().MainModule.FileName) } catch {}
$haut = New-Object Windows.Forms.Panel; $haut.Dock = 'Top'; $haut.Height = 86; $haut.BackColor = $Marine
$logoImg = $null
if ($B4Logo) { $logoImg = [Drawing.Image]::FromStream((New-Object IO.MemoryStream(, $B4Logo))) }
elseif ($PSScriptRoot -and (Test-Path (Join-Path $PSScriptRoot 'logo.png'))) { $logoImg = [Drawing.Image]::FromFile((Join-Path $PSScriptRoot 'logo.png')) }
if ($logoImg) { $pb = New-Object Windows.Forms.PictureBox; $pb.Image = $logoImg; $pb.SizeMode = 'Zoom'; $pb.Size = New-Object Drawing.Size(70, 70); $pb.Location = New-Object Drawing.Point(14, 8); $pb.BackColor = $Blanc; $haut.Controls.Add($pb) }
$t1 = New-Object Windows.Forms.Label; $t1.Text = 'B4TECH Outils'; $t1.ForeColor = $Blanc; $t1.Font = New-Object Drawing.Font('Segoe UI', 18, [Drawing.FontStyle]::Bold); $t1.AutoSize = $true; $t1.Location = New-Object Drawing.Point(96, 8)
$t2 = New-Object Windows.Forms.Label; $t2.Text = 'Logiciels gratuits et pilotes officiels, en quelques clics.  b4tech-cours.com'; $t2.ForeColor = $Jaune; $t2.AutoSize = $true; $t2.Location = New-Object Drawing.Point(99, 50)
$haut.Controls.AddRange(@($t1, $t2))

$onglets = New-Object Windows.Forms.TabControl; $onglets.Dock = 'Fill'; $onglets.Font = $Gras; $onglets.Padding = New-Object Drawing.Point(18, 6)
$pL = New-Object Windows.Forms.TabPage('Logiciels'); $pP = New-Object Windows.Forms.TabPage('Pilotes')
foreach ($p in @($pL, $pP)) { $p.BackColor = $Blanc; $p.Font = New-Object Drawing.Font('Segoe UI', 10) }
[void]$onglets.TabPages.Add($pL); [void]$onglets.TabPages.Add($pP)

function Bouton($parent, $texte, $y, $fond, $encre) {
  $b = New-Object Windows.Forms.Button; $b.Text = $texte; $b.Size = New-Object Drawing.Size(330, 40); $b.Location = New-Object Drawing.Point(14, $y)
  $b.FlatStyle = 'Flat'; $b.FlatAppearance.BorderSize = 0; $b.BackColor = $fond; $b.ForeColor = $encre; $b.Font = $Gras; $b.Cursor = 'Hand'
  $parent.Controls.Add($b); $b }
function Journal($parent, $y) {
  $j = New-Object Windows.Forms.TextBox; $j.Multiline = $true; $j.ReadOnly = $true; $j.ScrollBars = 'Vertical'
  $j.Location = New-Object Drawing.Point(14, $y); $j.Size = New-Object Drawing.Size(330, (560 - $y)); $j.Anchor = 'Top,Bottom,Left'
  $j.Font = New-Object Drawing.Font('Consolas', 9); $j.BackColor = $Blanc; $parent.Controls.Add($j); $j }
function Ecrire($j, $t) { $j.AppendText($t + [Environment]::NewLine); [Windows.Forms.Application]::DoEvents() }
function Attendre($job) { while ($job.State -eq 'Running') { [Windows.Forms.Application]::DoEvents(); Start-Sleep -Milliseconds 200 }; $r = Receive-Job $job -ErrorAction SilentlyContinue; Remove-Job $job -Force; $r }

# =================== Onglet Logiciels ===================
$arbre = New-Object Windows.Forms.TreeView; $arbre.CheckBoxes = $true; $arbre.Dock = 'Fill'; $arbre.BackColor = $Fond; $arbre.BorderStyle = 'None'
$arbre.Font = $Gras; $arbre.ItemHeight = 26; $arbre.FullRowSelect = $true
foreach ($g in ($Liste | Group-Object Cat)) { $n = $arbre.Nodes.Add($g.Name); foreach ($l in $g.Group) { $e = $n.Nodes.Add($l.Nom); $e.Tag = $l; $e.NodeFont = $Normal } }
$arbre.ExpandAll(); if ($arbre.Nodes.Count) { $arbre.Nodes[0].EnsureVisible() }
$script:enCours = $false
$dL = New-Object Windows.Forms.Panel; $dL.Dock = 'Right'; $dL.Width = 360
$lc = New-Object Windows.Forms.Label; $lc.Text = 'Code du site b4tech-cours.com :'; $lc.AutoSize = $true; $lc.Location = New-Object Drawing.Point(16, 12); $dL.Controls.Add($lc)
$champCode = New-Object Windows.Forms.TextBox; $champCode.Location = New-Object Drawing.Point(14, 34); $champCode.Size = New-Object Drawing.Size(220, 28); $champCode.Font = New-Object Drawing.Font('Consolas', 10); $dL.Controls.Add($champCode)
$bCode = New-Object Windows.Forms.Button; $bCode.Text = 'Appliquer'; $bCode.Location = New-Object Drawing.Point(240, 33); $bCode.Size = New-Object Drawing.Size(104, 29); $bCode.FlatStyle = 'Flat'; $bCode.BackColor = $Jaune; $bCode.ForeColor = $Marine; $bCode.Font = $Gras; $dL.Controls.Add($bCode)
$bE = Bouton $dL 'Sélection « Essentiels »' 76 $Fond $Marine
$bT = Bouton $dL 'Sélection « Technicien »' 122 $Fond $Marine
$bA = Bouton $dL 'Tout décocher' 168 $Fond $Marine
$bI = Bouton $dL 'Installer la sélection' 224 $Jaune $Marine
$bU = Bouton $dL 'Tout mettre à jour' 270 $Marine $Blanc
$nb = New-Object Windows.Forms.Label; $nb.AutoSize = $true; $nb.Location = New-Object Drawing.Point(16, 318); $dL.Controls.Add($nb)
$barre = New-Object Windows.Forms.ProgressBar; $barre.Size = New-Object Drawing.Size(330, 14); $barre.Location = New-Object Drawing.Point(14, 342); $dL.Controls.Add($barre)
$jL = Journal $dL 364
$pL.Controls.Add($arbre); $pL.Controls.Add($dL)

function Feuilles { foreach ($n in $arbre.Nodes) { foreach ($c in $n.Nodes) { $c } } }
function Compter { $k = @(Feuilles | Where-Object Checked).Count; $nb.Text = "$k logiciel(s) coché(s)" }
function Parents { foreach ($n in $arbre.Nodes) { $n.Checked = @($n.Nodes | Where-Object { -not $_.Checked }).Count -eq 0 } }
function Cocher([scriptblock]$test) { $script:enCours = $true; foreach ($c in (Feuilles)) { $c.Checked = [bool](& $test $c.Tag) }; Parents; $script:enCours = $false; Compter }
$arbre.add_AfterCheck({ param($s, $e)
  if ($script:enCours) { return }; $script:enCours = $true
  if (-not $e.Node.Tag) { foreach ($c in $e.Node.Nodes) { $c.Checked = $e.Node.Checked } }
  $script:enCours = $false; Compter })
$bE.add_Click({ Cocher { param($t) $t.Pre -like '*E*' } }); $bT.add_Click({ Cocher { param($t) $t.Pre -like '*T*' } }); $bA.add_Click({ Cocher { param($t) $false } })
# Code du site : « B4.chrome.vlc.7-zip » (clés séparées par des points)
function AppliquerCode([string]$c) {
  $cles = @($c.Trim() -replace '^B4\.?', '' -split '\.' | Where-Object { $_ })
  if (-not $cles.Count) { return 0 }
  Cocher { param($t) $cles -contains $t.Cle }
  @(Feuilles | Where-Object Checked).Count }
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
  OccupeL $true; $jL.Clear(); $barre.Maximum = $choix.Count; $barre.Value = 0; $ok = 0; $deja = 0; $err = @()
  $proListe.Controls.Clear(); $script:lignes.Clear()
  for ($i = 0; $i -lt $choix.Count; $i++) { [void]$script:lignes.Add((NouvelleLigne $choix[$i] $i)) }
  $proTitre.Text = 'Installation en cours…'; $bRetour.Visible = $false; $arbre.Visible = $false; $pro.Visible = $true; Largeurs; $anim.Start()
  for ($i = 0; $i -lt $choix.Count; $i++) {
    $l = $choix[$i]; $x = $script:lignes[$i]
    $proListe.ScrollControlIntoView($proListe.Controls[$i])
    Ecrire $jL "→ $($l.Nom)…"
    $code2 = InstallerUn $l $x
    if ($code2 -eq 0) { Finir $x 'ok'; Ecrire $jL '   installé'; $ok++ }
    elseif ($code2 -in -1978335189, -1978335135) { Finir $x 'deja'; Ecrire $jL '   déjà installé'; $deja++ }
    else { Finir $x 'echec'; Ecrire $jL ('   échec (code 0x{0:X8})' -f $code2); $err += $l.Nom }
    $barre.Value++
  }
  for ($k = 0; $k -lt 8; $k++) { [Windows.Forms.Application]::DoEvents(); Start-Sleep -Milliseconds 90 }
  $anim.Stop(); $proPlein.Width = $proPiste.ClientSize.Width
  $proTotal.Text = '{0} installé(s), {1} déjà présent(s), {2} échec(s)   ·   100 %' -f $ok, $deja, $err.Count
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

$info = New-Object Windows.Forms.Label; $info.Dock = 'Top'; $info.Height = 54; $info.BackColor = $Fond; $info.Padding = New-Object Windows.Forms.Padding(12, 6, 6, 6)
$info.Font = $Gras; $info.ForeColor = $Marine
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
$milieu = New-Object Windows.Forms.Panel; $milieu.Dock = 'Fill'; $milieu.Controls.Add($liste); $milieu.Controls.Add($info)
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
$f.Controls.Add($onglets); $f.Controls.Add($haut)
Compter
Ecrire $jL 'Cochez les logiciels, ou collez le code du site, puis « Installer la sélection ».'
Ecrire $jP 'Cliquez sur « 1. Analyser le PC ».'
if ($pageFab) { Ecrire $jP "Fabricant détecté : $($cs.Manufacturer)" } else { Ecrire $jP "Fabricant non reconnu ($($cs.Manufacturer))." }
if ($Code) { $champCode.Text = $Code; [void](AppliquerCode $Code) }
if ($Verifier) {
  "Logiciels : $(@(Feuilles).Count) ; cochés par le code : $(@(Feuilles | Where-Object Checked).Count) ; PC : $($cs.Manufacturer) $Modele $Serie"
  $f.Add_Shown({ if ($Capture) { foreach ($i in 0, 1) { $onglets.SelectedIndex = $i; [Windows.Forms.Application]::DoEvents(); $bm = New-Object Drawing.Bitmap($f.Width, $f.Height); $f.DrawToBitmap($bm, (New-Object Drawing.Rectangle(0, 0, $f.Width, $f.Height))); $bm.Save(($Capture -replace '\.png$', "-$i.png")) }
    # Démonstration de l'avancement (rien n'est installé)
    try {
    $onglets.SelectedIndex = 0; $script:lignes.Clear(); $demo = @(Feuilles | Select-Object -First 5 | ForEach-Object Tag); for ($i = 0; $i -lt $demo.Count; $i++) { [void]$script:lignes.Add((NouvelleLigne $demo[$i] $i)) }
    Finir $script:lignes[0] 'ok'; Finir $script:lignes[1] 'deja'
    $script:lignes[2].Etat = 'cours'; $script:lignes[2].Phase = 'Téléchargement 48,2 Mo'; $script:lignes[2].Cible = 46
    $proTitre.Text = 'Installation en cours…'; $arbre.Visible = $false; $pro.Visible = $true; Largeurs; $anim.Start()
    $t = Get-Date; while (((Get-Date) - $t).TotalSeconds -lt 2) { [Windows.Forms.Application]::DoEvents(); Start-Sleep -Milliseconds 30 }
    $bm = New-Object Drawing.Bitmap($f.Width, $f.Height); $f.DrawToBitmap($bm, (New-Object Drawing.Rectangle(0, 0, $f.Width, $f.Height))); $bm.Save(($Capture -replace '\.png$', '-2.png')); $anim.Stop() } catch { "ERREUR démo : $_ ligne $($_.InvocationInfo.ScriptLineNumber)" | Out-File ($Capture -replace '\.png$', '.err') } }; $f.Close() })
}
[void]$f.ShowDialog()
