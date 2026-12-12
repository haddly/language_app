# language_app

Self-contained, offline-first German study tools. Each app is a single HTML
file — just open it in a browser, no build step, no server, no dependencies.

## Apps

### Artikel-Trainer.html
Drills German vocabulary (ranks 2,501–10,000 by frequency, ~7,432 words).
- **Artikel-Trainer mode** — der/die/das quiz on unambiguous nouns, frequency-weighted.
- **Flashcards mode** — German → English on the full word list.
- Tap/answer to reveal the translation plus an authentic German + English example sentence for every word.

Word and sentence data was parsed from MostUsedWords.com's "German Frequency
Dictionary" (Books 2–4). The source PDFs themselves are **not** included here
since they're purchased, copyrighted material — only the extracted
word/translation/example data is embedded in the app.

### Idiom-Trainer.html
Drills German idioms and Umgangssprache (486 unique entries).
- Pick a direction: Deutsch → English or English → Deutsch.
- Tap to reveal the idiomatic equivalent, the literal translation, and an example sentence.

Idioms are combined from `german-idioms.md` (a running list, newest at the
bottom) and `geolino-redewendungen-a-z.md` (a full A–Z scrape from
[geo.de/geolino](https://www.geo.de/geolino/redewendungen/)), deduplicated by
phrase. `german-idioms.html` and `geolino-redewendungen-a-z.html` are
standalone, searchable reference views of those two source lists (not study
tools — just browsable tables).

## Progress tracking

Both apps track your progress locally in the browser (`localStorage`) using a
Leitner-style spaced-repetition system — words you get right move up a box
and come back less often (1/3/7/16/35-day intervals); words you miss drop
back to the bottom. Nothing is ever sent anywhere.

Because it's `localStorage`, progress is tied to the exact file + browser
you're using — it won't follow you to a copy of the file on another device.
To move it around, use the **export progress** / **import progress** links in
each app's footer:
- **Export** downloads a timestamped JSON snapshot of your progress.
- **Import** loads a snapshot back in and *merges* it with what's already
  there — for any given word/idiom, whichever copy is further along (higher
  Leitner box) wins, so importing an older backup can never undo progress
  you've made since.

## Files

| File | What it is |
|---|---|
| `Artikel-Trainer.html` | der/die/das + flashcard trainer |
| `Idiom-Trainer.html` | idiom/Umgangssprache trainer |
| `german-idioms.md` | running idiom list (source data) |
| `german-idioms.html` | searchable table view of the above |
| `geolino-redewendungen-a-z.md` | GEOlino A–Z idiom scrape (source data) |
| `geolino-redewendungen-a-z.html` | searchable, A–Z-navigable table view of the above |
| `android/` | Android app that bundles the four pages (see below) |

## Android app

`android/` wraps the two trainers and the two idiom lists into one offline
Android app ("Deutsch lernen"): a start screen with four tiles, each opening
the page in a web view. Progress is stored inside the app. Export saves the
JSON to the phone's Downloads folder, import opens the file picker.

Build it with `android/build.sh` (needs the Android SDK in
`~/Library/Android/sdk` with `platforms;android-35` and `build-tools;35.0.0`,
plus a JDK). It copies the current HTML pages from the repository root into
the app, so rebuild after adding idioms. The APK lands in
`android/dist/Deutsch-lernen.apk`; `android/build.sh install` installs it on a
phone connected over USB (USB debugging on).

The first build creates the signing key in `android/signing/` (not in git).
Keep it: an update must be signed with the same key, otherwise Android
refuses it, and uninstalling to get around that deletes the app's progress.
