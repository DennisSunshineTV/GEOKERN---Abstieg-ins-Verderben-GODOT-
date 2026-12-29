class_name UiPalette
extends RefCounted
## Farben der Menüs. Dieselben Werte stehen in geokern_theme.tres.

const INK := Color(0.024, 0.027, 0.031)
const PAPER := Color(0.95, 0.935, 0.905)
const MUTED := Color(0.68, 0.67, 0.645)
const FAINT := Color(0.46, 0.455, 0.44)
const AMBER := Color(1.0, 0.61, 0.23)
## Verbessert, etwa eine neue Bestzeit.
const BETTER := Color(0.45, 0.9, 0.45)
## Geschaffte Level in den Kennzahlen.
const LEVEL := Color(0.5, 0.8, 1.0)
## Farbe und Schlankheit des Zeichens für Kernsplitter.
const SHARD := Color(1.0, 0.83, 0.2)
const SHARD_WIDTH := 0.5
## Schwierigkeitsgrad: Leicht grün, Normal gelb, Schwer rot.
const DIFFICULTY: Dictionary[SaveData.Difficulty, Color] = {
	SaveData.Difficulty.EASY: Color(0.45, 0.9, 0.45),
	SaveData.Difficulty.NORMAL: Color(1.0, 0.87, 0.25),
	SaveData.Difficulty.HARD: Color(1.0, 0.36, 0.3),
}
