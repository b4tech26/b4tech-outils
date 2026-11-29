<p align="center"><img src="logo.png" width="140" alt="B4TECH"></p>

# B4TECH Outils

Programme gratuit pour **installer des logiciels gratuits en une fois** et **trouver les pilotes officiels** d'un PC Windows 10 ou 11.
Il accompagne les cours gratuits de maintenance informatique de [b4tech-cours.com](https://b4tech-cours.com).

## Télécharger

👉 **[B4TECH-Outils.exe](https://github.com/b4tech26/b4tech-outils/releases/download/v1.0/B4TECH-Outils.exe)** (dernière version)

Windows peut afficher « Windows a protégé votre ordinateur » : cliquez sur **Informations complémentaires**, puis **Exécuter quand même**.

## Onglet « Logiciels »

- 86 logiciels, dont les antivirus (Kaspersky, Avast, AVG, Avira, Bitdefender, Norton, ESET), par catégories : navigateurs, bureautique, multimédia, outils, sécurité, diagnostic…
- Sélections rapides **Essentiels** et **Technicien**.
- **Avancement animé** : une ligne par logiciel, avec la phase (téléchargement, installation) et le pourcentage, plus une barre générale.
- **Code du site** : cochez vos logiciels sur [la page Logiciels](https://b4tech-cours.com/logiciels), copiez le code, collez-le dans le programme.
- Chaque logiciel s'installe depuis **sa source officielle** avec [winget](https://learn.microsoft.com/fr-fr/windows/package-manager/winget/), l'outil de Microsoft intégré à Windows : le fichier est vérifié avant l'installation, sans programmes ajoutés.

## Onglet « Pilotes »

- Affiche la marque, le modèle et le numéro de série du PC.
- Liste les appareils sans pilote et les **pilotes officiels proposés par Windows Update** ; crée un point de restauration avant de les installer.
- Ouvre la page de pilotes du fabricant (Dell, HP, Lenovo, ASUS, Acer, MSI…).
- Sauvegarde les pilotes avant un formatage, et les restaure après.

## B4TECH Diagnostic (programme à part, avant de vendre un PC d'occasion)

👉 **[B4TECH-Diagnostic.exe](https://github.com/b4tech26/b4tech-outils/releases/download/v1.0/B4TECH-Diagnostic.exe)** · tests dans le navigateur : [b4tech-cours.com/diagnostic](https://b4tech-cours.com/diagnostic)


- Tests automatiques : processeur (vitesse de calcul), RAM (barrettes, test mémoire Windows), disques (santé, usure, heures d'utilisation), batterie (usure, cycles, autonomie), Wi-Fi et Bluetooth, Internet, carte graphique, Windows (activation, Secure Boot, TPM).
- Tests guidés : écran en plein écran (pixels morts), clavier AZERTY (chaque touche s'allume), ports USB (la clé est détectée dans chaque port).
- **Note sur 100** et **rapport** à imprimer ou à donner à l'acheteur.

## Sécurité et code source

Le programme est un petit lanceur C# qui exécute le script PowerShell du dossier [`source`](source). Il ne collecte aucune donnée et n'envoie rien à B4TECH.
Pour le fabriquer soi-même : `source/construire.sh` (compilateur C# et PowerShell fournis avec Windows).

© B4TECH — [b4tech-cours.com](https://b4tech-cours.com)
