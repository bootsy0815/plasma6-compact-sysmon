# Kompaktes CPU & GPU Systemmonitor-Widget (KDE Plasma 6)

![Vorschau](Bildschirmfoto_20261230_201936.png)


Ein schlankes, frei skalierbares Systemmonitor-Plasmoid für **KDE Plasma 6**.

## Features
- **CPU:** Auslastung (%), Temperatur (°C), aktueller Takt (GHz) & Verlaufsgraph
- **GPU:** Auslastung (%), Temperatur (°C), VRAM-Belegung (GB) & Verlaufsgraph
- **RAM:** Belegter Arbeitsspeicher (GB & %) & Verlaufsgraph
- **Frei skalierbar:** Passt sich stufenlos jeder Widget-Größe an

## Installation
```bash
kpackagetool6 -t Plasma/Applet -i .
```
# Kompaktes CPU & GPU Systemmonitor-Widget (KDE Plasma 6)

![Vorschau](Bildschirmfoto_20261230_201936.png)

Ein schlankes, frei skalierbares Systemmonitor-Plasmoid für **KDE Plasma 6** (entwickelt und getestet unter **CachyOS**).

## Features
- **CPU:** Auslastung (%), Temperatur (°C), aktueller Takt (GHz) & Verlaufsgraph
- **GPU:** Auslastung (%), Temperatur (°C), VRAM-Belegung (GB) & Verlaufsgraph
- **RAM:** Belegter Arbeitsspeicher (GB & %) & Verlaufsgraph
- **Frei skalierbar:** Passt sich stufenlos jeder Widget-Größe an

---

## Installation unter CachyOS (KDE Plasma 6)

### 1. Voraussetzungen prüfen
Unter CachyOS sind alle benötigten KDE-Sensorpakete in der Regel bereits vorinstalliert. Falls Sensoren fehlen, installiere sie über `pacman`:

```bash
sudo pacman -S --needed ksystemstats libksysguard
```

### 2. Widget installieren (empfohlen über Release-Paket)
1. Lade unter [**Releases**](https://github.com) die Datei **`plasma6-compact-sysmon-v1.0.0.plasmoid`** herunter.
2. Mache auf deiner Arbeitsfläche einen **Rechtsklick -> Miniprogramme hinzufügen... -> Neue Miniprogramme herunterladen -> Aus lokaler Datei installieren...** und wähle die heruntergeladene `.plasmoid`-Datei aus.
3. Alternativ kannst du das Paket direkt im Terminal installieren:

```bash
kpackagetool6 -t Plasma/Applet -i ~/Downloads/plasma6-compact-sysmon-v1.0.0.plasmoid
```

### 3. Alternative Installation über Git
```bash
git clone https://github.com
cd plasma6-compact-sysmon
kpackagetool6 -t Plasma/Applet -i .
```

### 4. Widget auf den Desktop legen
Rechtsklick auf die Arbeitsfläche -> **Miniprogramme hinzufügen...** -> nach **Systemmonitor** bzw. **`org.custom.sysmon`** suchen und auf den Desktop ziehen.
