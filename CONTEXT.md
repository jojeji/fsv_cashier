# Context

## Begriffe

- Veranstaltung: Ein benannter Kassenzeitraum, in dem abgeschlossene Buchungen gesammelt und ausgewertet werden.
- Buchungsentwurf: Der noch nicht abgeschlossene aktuelle Kassiervorgang. Er startet leer, kann verworfen oder als Buchung abgeschlossen werden.
- Buchung: Ein abgeschlossener Kassiervorgang mit einer oder mehreren Positionen, Zeitpunkt und Summe. Buchungen bleiben innerhalb ihrer Veranstaltung erhalten.
- Sitzung: _Veraltet._ Im UI wird dafür künftig Buchungsentwurf verwendet.
- Position: Ein einzelner Posten in der Sitzung, der durch einen Tap auf einen Button hinzugefügt wird.
- Positionsliste: Die sichtbare Liste der erfassten Positionen in der Sitzung. _Avoid_: Verlauf
- Positionsdarstellung: Die lokale Einstellung, ob gleiche Positionen in der Positionsliste aufaddiert oder einzeln untereinander angezeigt werden. Standard ist Aufaddieren.
- Button: Eine konfigurierbare Kachel mit Bezeichnung, Preis, Vorzeichen, Icon, Tab-Zuordnung und Größenstufe. _Avoid_: Positionsbutton, Kachel
- Tab: Eine benannte Gruppe von Buttons, zwischen der oben gewechselt wird. _Avoid_: Seite, Filter
- Iconset: Eine auswählbare Sammlung von Icons im Bearbeitungsmodus. _Avoid_: Icon-Pack, Symbolsatz
- Farbpreset: Eine vordefinierte Buttonfarbe, die im Bearbeitungsmodus ausgewählt werden kann.
- Auswertung: Zusammenfassung einer Veranstaltung nach Anzahl und Umsatz je Position sowie Gesamtsumme.
- Bearbeitungsmodus: Der Modus zum Anlegen, Bearbeiten, Löschen und Anordnen von Buttons.
- Raster: Das mobile Anordnungsraster für Buttons mit drei Größenstufen, sodass klein 1x1, mittel 2x1 und groß 2x2 belegt. _Avoid_: Grid
- Sog-Flug: Die Animation beim Antippen eines Buttons, bei der eine Ghost-Kopie des Buttons abhebt, während des Flugs zur Positionsliste vom Button-Aussehen ins Zeilen-Aussehen der Positionsliste morpht und dabei zunehmend beschleunigt in die Positionsliste gesogen wirkt, bevor die Position tatsächlich committet wird. _Avoid_: Ghost-Flight, Fluganimation, Ghost-Card
