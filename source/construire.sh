#!/bin/bash
# construire.sh : fabrique « B4TECH-Outils.exe » (Logiciels + Pilotes) et « B4TECH-Diagnostic.exe » (test d'un PC d'occasion)
# depuis WSL, avec le compilateur C# et PowerShell déjà dans Windows (rien à télécharger). Même script, deux modes.
set -e
cd "$(dirname "$0")"
W="$(cmd.exe /c 'echo %TEMP%' 2>/dev/null | tr -d '\r')\\b4outils"; B="$(wslpath "$W")"
mkdir -p "$B"
cp B4TECHOutils.cs app.manifest b4tech.ico ../logo.png "$B/"
SMA=$(cd /mnt/c/Windows/Microsoft.NET/assembly/GAC_MSIL/System.Management.Automation && ls -d v4.0_*)
for MODE in outils diag; do
  NOM=$([ $MODE = diag ] && echo B4TECH-Diagnostic || echo B4TECH-Outils)
  python3 - "$B" "$MODE" <<'PY'
import sys
s = open('B4TECH-Outils.modele.ps1', encoding='utf-8-sig').read().replace('@@LISTE@@', open('liste.txt', encoding='utf-8').read()).replace('@@MODE@@', sys.argv[2])
open(sys.argv[1] + '/app-' + sys.argv[2] + '.ps1', 'w', encoding='utf-8-sig').write(s)   # PowerShell 5.1 : UTF-8 avec BOM
PY
  (cd "$B" && "/mnt/c/Windows/Microsoft.NET/Framework64/v4.0.30319/csc.exe" /nologo /target:winexe /platform:anycpu /optimize \
    "/out:$W\\$NOM.exe" "/win32icon:$W\\b4tech.ico" "/win32manifest:$W\\app.manifest" \
    "/reference:C:\\Windows\\Microsoft.NET\\assembly\\GAC_MSIL\\System.Management.Automation\\$SMA\\System.Management.Automation.dll" \
    /reference:System.Windows.Forms.dll "/resource:$W\\app-$MODE.ps1,app.ps1" "/resource:$W\\logo.png,logo.png" "$W\\B4TECHOutils.cs" | tr -d '\r')
  ls -la "$B/$NOM.exe"
done
