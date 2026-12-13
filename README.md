# Steampunk Addon for Techage

Steampunk-Kupfer für Minetest Game (Luanti). Braucht `default` und `doors`,
optional `techage` und `mesecons`.

Installation: Ordner `steampunk_addon_ta` nach `mods/` kopieren und in der Welt aktivieren.

## Kupferteile (4 Oxidationsstufen, alle auch gewachst)
Gitter, gemeißeltes Kupfer, Lampe, Tür, Falltür, Kette, Stangen, Laterne,
Blitzableiter (nur Deko).

- **Oxidation:** nur per Rechtsklick mit dem Wassereimer, je Klick eine Stufe. Der Eimer
  bleibt voll. Mit Schleichtaste gießt du wie gewohnt Wasser aus.
- **Wachsen:** Rechtsklick mit Maschinenwachs (oder in der Werkbank kombinieren).
- **Abschaben:** Rechtsklick mit einer Axt: erst Wachs, dann je eine Stufe.
- **Lampe:** Rechtsklick schaltet; oxidiert leuchtet sie schwächer.
  Mit Mesecons schaltet jeder Impuls um.

## Steampunk
- Zahnrad, großes Zahnrad, Messing-Zahnrad: drehen sich nach dem Platzieren, Rechtsklick = stoppen/starten
- Schornstein: Rechtsklick = Rauch an/aus
- Dampfpfeife: Rechtsklick = pfeifen
- Dampfrohr (Deko), Wanduhr (zeigt die Spielzeit)

## Techage
Lampe, Zahnräder und Schornstein verstehen `on`, `off`, `state`; die Pfeife
pfeift bei `on`. Die Nummer steht im Infotext.

**Manometer:** Rechtsklick, Nummer der Zielmaschine eintragen und wählen:
- *Zustand*: gelb = standby, grün = running, rot = Störung/blockiert/kein Strom
- *Füllstand (load)*: Zeiger von 0 bis "Vollausschlag". Akkubox liefert Prozent
  (100 eintragen), Tanks/Silos ggf. ihren eigenen Wertebereich.

## Rezepte (K = Kupferbarren, Z = Zinnbarren, R = Zahnrädchen, - = leer)
| Ergebnis | Werkbank (Zeilen durch / getrennt) |
|---|---|
| 4 Zahnrädchen | -K- / KZK / -K- |
| 8 Wachs | Kohle + Papier (formlos) |
| 8 Gitter | -K- / K-K / -K- |
| 4 Gemeißeltes Kupfer | KK / KR |
| 2 Lampen | KRK / R Fackel R / KRK |
| Tür | KR / KK / KK |
| 2 Falltüren | KRK / KKK |
| 6 Ketten | Z / K / Z |
| 16 Stangen | K-K / K-K / K-K |
| Laterne | -R- / Z Fackel Z / -K- |
| Blitzableiter | K / K / K |
| 4 Zahnräder | -R- / R Stahlbarren R / -R- |
| Großes Zahnrad | RRR / R Stahlblock R / RRR |
| 4 Messing-Zahnräder | -R- / R Goldbarren R / -R- |
| 12 Dampfrohre | KKK / --- / KKK |
| 2 Schornsteine | B K B / B - B / B - B (B = Ziegelblock) |
| Dampfpfeife | - Gold - / -K- / RKR |
| Wanduhr | -K- / KRK / - Gold - |
| Manometer (nur mit Techage) | K Glas K / R Vakuumröhre R / -K- |
