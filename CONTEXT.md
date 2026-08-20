# Context

## Begriffe

- Sitzung: Der flüchtige Arbeitsstand des aktuellen Kassierens. Er startet leer und wird nicht dauerhaft gespeichert.
- Position: Ein einzelner Posten in der Sitzung, der durch einen Tap auf einen Button hinzugefügt wird.
- Positionsliste: Die sichtbare Liste der erfassten Positionen in der Sitzung. _Avoid_: Verlauf
- Button: Eine konfigurierbare Kachel mit Bezeichnung, Preis, Vorzeichen, Icon, Tab-Zuordnung und Größenstufe. _Avoid_: Positionsbutton, Kachel
- Tab: Eine benannte Gruppe von Buttons, zwischen der oben gewechselt wird. _Avoid_: Seite, Filter
- Iconset: Eine auswählbare Sammlung von Icons im Bearbeitungsmodus. _Avoid_: Icon-Pack, Symbolsatz
- Farbpreset: Eine vordefinierte Buttonfarbe, die im Bearbeitungsmodus ausgewählt werden kann.
- Bearbeitungsmodus: Der Modus zum Anlegen, Bearbeiten, Löschen und Anordnen von Buttons.
- Raster: Das mobile Anordnungsraster für Buttons mit drei Größenstufen, sodass klein 1x1, mittel 2x1 und groß 2x2 belegt. _Avoid_: Grid
- Sog-Flug: Die Animation beim Antippen eines Buttons, bei der eine Ghost-Kopie des Buttons abhebt, während des Flugs zur Positionsliste vom Button-Aussehen ins Zeilen-Aussehen der Positionsliste morpht und dabei zunehmend beschleunigt in die Positionsliste gesogen wirkt, bevor die Position tatsächlich committet wird. _Avoid_: Ghost-Flight, Fluganimation, Ghost-Card
