# ADR 0001: Reorderable Raster mit searchable Material Icon Picker

## Status

Accepted

## Context

Die App braucht eine einfache, mobile Bedienung für schnell anlegbare Positionen. Buttons sollen frei angelegt, umsortiert und in drei Größen dargestellt werden. Zusätzlich soll die Icon-Auswahl nicht auf eine kleine, kuratierte Liste begrenzt sein.

## Decision

Wir verwenden ein reorderbares Raster mit klar sichtbarem Hintergrundraster im Bearbeitungsmodus. Positionsbuttons werden per Langdruck verschoben. Für Icons verwenden wir einen Suchdialog mit der Material-Icon-Sammlung.

## Consequences

- Die Bedienung bleibt im Alltag schnell, weil der normale Modus vom Bearbeitungsmodus getrennt ist.
- Das Raster bleibt flexibel genug für unterschiedlich große Buttons, ohne freie Platzierung zu erzwingen.
- Die Icon-Auswahl wird deutlich breiter und alltagstauglicher, ohne dass wir selbst eine Icon-Kollektion pflegen müssen.
- Die Umsetzung ist etwas abhängiger von externen Flutter-Paketen, dafür aber klarer und weniger hakelig als eine eigene Suche.
