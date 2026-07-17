<div align="center">
  <img src="Resources/AppIcon-1024.png" width="128" height="128" alt="Icône de l’application EthernetBar">
  <h1>EthernetBar</h1>
  <p><strong>Un moniteur Ethernet natif et discret pour la barre des menus de macOS.</strong></p>

  [![macOS 13+](https://img.shields.io/badge/macOS-13%2B-111111?logo=apple)](https://www.apple.com/fr/macos/)
  [![Swift 5.10](https://img.shields.io/badge/Swift-5.10-F05138?logo=swift&logoColor=white)](https://www.swift.org/)
  [![Licence : MIT](https://img.shields.io/badge/Licence-MIT-2ea44f.svg)](LICENSE)
  ![Sans télémétrie](https://img.shields.io/badge/télémétrie-aucune-blue)

  [English](README.md) · [简体中文](README.zh-CN.md) · **Français**
</div>

macOS affiche nativement l’état du Wi-Fi dans la barre des menus, mais pas celui d’une connexion LAN filaire. EthernetBar comble ce manque avec une icône sobre qui indique immédiatement si une liaison Ethernet physique est active. Un clic donne accès au débit et aux informations de l’interface.

## Aperçu

| Connecté | Déconnecté |
|:---:|:---:|
| ![Icône Ethernet connecté](Images/normal.png) | ![Icône Ethernet déconnecté](Images/abort.png) |
| `<···>` — au moins une liaison physique est active | `<·/·>` — des interfaces existent, mais toutes les liaisons sont inactives |

## Fonctionnalités

- Détection fiable de la liaison physique des adaptateurs Ethernet intégrés, USB et Thunderbolt
- Glyphes monochromes distincts pour les états connecté, déconnecté et indisponible
- Agrégation automatique de plusieurs interfaces Ethernet
- État par interface et sélection manuelle de l’interface affichée
- Débits montant et descendant en temps réel
- Affichage et copie en un clic des adresses IPv4, IPv6 et MAC
- Indication indépendante de la disponibilité d’Internet par le réseau filaire
- Lancement à l’ouverture de session
- Changement instantané entre l’anglais, le chinois simplifié, le français, le russe, le japonais et le coréen
- Implémentation native SwiftUI/AppKit sans dépendance d’exécution tierce
- Aucun compte, aucune publicité, aucune télémétrie et aucun historique de trafic

## Installation et utilisation

### Installer une version locale

1. Téléchargez et ouvrez le dernier DMG, ou créez-le avec `./scripts/build-dmg.sh`.
2. Faites glisser `EthernetBar.app` sur le raccourci `Applications`.
3. Lancez EthernetBar. L’application reste dans la barre des menus et n’apparaît pas dans le Dock.
4. Si macOS bloque cette version locale non notarée, ouvrez **Réglages Système → Confidentialité et sécurité**, puis choisissez **Ouvrir quand même**.

### Comprendre l’icône

- `<···>` : au moins une interface Ethernet dispose d’une liaison physique active.
- `<·/·>` : du matériel Ethernet est détecté, mais aucune liaison n’est active.
- `?` : aucune interface Ethernet n’est détectée.

Cliquez sur l’icône pour choisir une interface et consulter son état, ses débits et ses adresses. L’option **Lancer à l’ouverture de session** se trouve dans le même panneau.

> EthernetBar distingue la liaison physique du câble de l’accès à Internet. Un câble peut être branché alors que le réseau en amont ou Internet reste indisponible.

## Fonctionnement

EthernetBar ne considère pas `IFF_UP` ou `IFF_RUNNING` comme la preuve d’un câble connecté : sous macOS, ces indicateurs peuvent rester actifs même lorsque la liaison physique est inactive.

1. `SystemConfiguration` découvre les interfaces Ethernet, leurs noms et leurs adresses matérielles.
2. `getifaddrs` fournit les indicateurs, les adresses IP et les compteurs d’octets.
3. Une petite passerelle en C interroge `SIOCGIFMEDIA` ; seule la combinaison `IFM_AVALID + IFM_ACTIVE` confirme une liaison physique.
4. La différence entre les compteurs, échantillonnés chaque seconde, donne les débits actuels.
5. `NWPathMonitor` mesure séparément la disponibilité d’Internet par le réseau filaire.
6. L’état global est connecté dès qu’**une** interface Ethernet possède une liaison physique active.

```text
SystemConfiguration ── métadonnées ───────────┐
getifaddrs ── adresses et compteurs ──────────┼─> NetworkMonitor ─> panneau SwiftUI
SIOCGIFMEDIA ── état de la liaison physique ──┤                  └> icône de menu
NWPathMonitor ── disponibilité d’Internet ────┘
```

Tout est traité localement. EthernetBar n’inspecte pas le contenu des paquets, ne contacte aucun serveur et ne conserve aucun historique d’utilisation.

## Compiler depuis les sources

Prérequis :

- macOS 13 Ventura ou version ultérieure
- Xcode 15 ou version ultérieure avec les outils en ligne de commande
- Swift 5.10 ou version ultérieure
- Python 3 et Pillow uniquement pour régénérer l’icône de l’application

```bash
git clone git@github.com:lambdaxs/EthernetBar.git
cd EthernetBar
./scripts/build-app.sh
open dist/EthernetBar.app
```

Pour créer une image disque Universal 2 avec installation par glisser-déposer :

```bash
./scripts/build-dmg.sh
```

Les scripts créent une application Universal 2 compatible avec les Mac Apple Silicon et Intel, ajoutent l’icône et appliquent une signature locale ad hoc. Pour une installation sans avertissement, utilisez un certificat Apple Developer ID et faites notarier l’application.

Pour développer, ouvrez `Package.swift` avec Xcode. Les tests du modèle d’état s’exécutent avec :

```bash
swift test
```

## Structure du projet

```text
Sources/EthernetBar/    Interface SwiftUI, surveillance et modèles
Sources/CEthernetLink/  Passerelle C vers SIOCGIFMEDIA
Tests/                  Tests des états et de leur agrégation
Resources/              Icône de l’application et Info.plist
Images/                 Captures réelles utilisées dans ce README
scripts/                Empaquetage de l’application et préparation de l’icône
```

## Contribuer

Les issues et pull requests sont les bienvenues. Veillez à préserver le fonctionnement entièrement local et, si vous modifiez la détection de liaison, testez si possible avec du matériel Ethernet réel.

## Licence

EthernetBar est distribué sous [licence MIT](LICENSE).
