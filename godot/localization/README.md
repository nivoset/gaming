# Translating The Gazette

The end-of-mission newspaper, player record and replay controls use [gazette.csv](gazette.csv). Every row belongs to the shared vocabulary or to a particular map. The game chooses the events to report. The spreadsheet supplies different ways to describe each event.

## Add a language

1. Open the file as UTF-8 comma-separated text in a spreadsheet. Keep the first four columns in order (`scope,key,variant,en`).
2. Add a language column on the right, for example `fr` or `fr_CA`. Translate from English. Leave a cell blank to use the base language or English. For a Canadian French player the game first tries `fr_CA`, then `fr`, then `en`, independently for each row.
3. Keep tokens such as `#item#`, `#coin_name#` and `{window}` exactly as written, including how often each occurs. Move them as needed for word order. A translation with mismatched tokens is skipped with a warning.
4. Save as UTF-8 CSV, keeping quotes around fields containing commas. Restart the game to reload the file. From the Godot project directory, run `godot --path . --language fr_CA` and finish a job. The default is Godot's active locale.

## Reuse a phrase or change it for one map

The combination of scope, key and variant uniquely identifies a row. Whole rows may be sorted. Keep variant IDs stable so that the same random seed picks the same alternatives.

| Scope | Key | Variant | English | Spanish |
| --- | --- | --- | --- | --- |
| shared | headline.missing | v02 | Where is the #item#? | ¿Dónde está la #item#? |
| gallery | term.item | | Glass Moth | Polilla de Cristal |
| conservatory | term.item | | Moon Orchid | Orquídea Lunar |
| museum | term.item | | Founders’ Cup | Copa de los Fundadores |

The shared question becomes “Where is the Moon Orchid?” at the Conservatory. If the grammar of a language requires a different article for one object, copy the shared row to that map with the same key and variant, then adjust its wording. A map override replaces the whole row, so carry across the translations you want to keep.

- Use `shared` for common lines. Supported map scopes are `gallery`, `conservatory`, `maplewood`, `college`, `museum` and `bank`.
- Give each additional `headline.*` or `rule.*` alternative a new ID such as `v05`. Reusing a shared ID within a map replaces that alternative for that map alone. Keep the underlying event the same for every alternative.
- Leave the variant blank for `term.*` (reusable names), `text.*` (labels and fixed phrases) and `source.*` (names already supplied by a mission). Keep English `source.*` cells identical to the original in-game wording for lookup.
- A rule can include another rule. For instance, `#coin#` selects a witness account that itself uses `#coin_name#`. Avoid references that lead back to the same rule.

## Verify and export

Run `godot --headless --path . --fixed-fps 60 --script res://tests/gazette.gd` to check sample editions in English and Spanish, regional fallback and map overrides. Check the rendered page for longer translations. Keep `gazette.csv.import` set to **Keep File** and include `localization/*.csv` in export presets. The game reads the raw spreadsheet and generates articles offline.
