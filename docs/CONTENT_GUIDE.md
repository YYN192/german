# Content guide: adding a lesson

All German in Stufe lives in `assets/content/**.json`. The app and its
exercises contain no German words, apart from grammar forms: articles,
pronoun labels, verb endings and the Perfekt auxiliaries
(`docs/DECISIONS.md`, 2026-12-14, which also lists a few terms and fixed
samples). Adding **Lesson 2** means adding JSON files and nothing
else: no Dart code changes.

After any content change, run:

```bash
flutter test test/content
```

The integrity test (§8.4 of the brief) checks ids, references, noun
plurals, verb tables, cloze gaps, minimal pairs, gender rules, guides and
more. It names the file and item when something is wrong.

## 1. Files

`assets/content/course.json` is the index:

```json
{
  "contentVersion": "1.1.0",
  "lessons": [
    {
      "id": "lesson01",
      "title": "Unit 1 — First Steps",
      "subtitle": "Alphabet · Sounds · Articles · Pronouns · Present tense",
      "files": ["lesson01/nouns.json", "lesson01/verbs.json", "…"],
      "topics": [
        { "id": "alphabet", "title": "The German alphabet", "subtitle": "Letter names, umlauts and ß" }
      ]
    }
  ]
}
```

- Topics appear in the Learn tab in this order, and new items are
  introduced in this order.
- `files` lists every file of the lesson (a topic may also have its own
  `files`). Each file is loaded once.
- Bump `contentVersion` whenever content changes; it is written into
  backups.
- Also add the new folder to `pubspec.yaml` under `flutter: assets:`
  (e.g. `- assets/content/lesson02/`). That is a one-line asset listing, not
  code.
- **`newNoun`** (optional, per topic): what Today calls the topic's new
  items, e.g. `"newNoun": { "one": "letter", "other": "letters" }`, so the
  first page says "10 new letters". Without it Today says "items". The
  integrity test expects it on every topic.

### Today's header (`todaySurface`, optional)

Today shows the date and a greeting in German once the learner has been
introduced to their words, and in English before that (never mixed). The
words come from items, not from code:

```json
"todaySurface": {
  "weekdays": ["noun-montag", "…", "noun-sonntag"],
  "months": ["noun-januar", "…", "noun-dezember"],
  "greetings": [
    { "from": "05:00", "to": "11:00", "de": "Guten Morgen!",
      "requires": ["phrase-guten-morgen"] }
  ]
}
```

- `weekdays` (Monday first, 7) and `months` (January first, 12) are noun
  ids; Today uses their `lemma`. The date is German only when both the
  weekday's and the month's item are introduced.
- A greeting shows from `from` (inclusive) to `to` (exclusive), local
  time, in German once every id in `requires` is introduced. 22:00–04:59
  is always the English "It's late."
- The integrity test checks the counts, that the weekdays and months are
  nouns, and that every required id exists. A course without the block
  shows English only.

Each content file is a JSON object. It may contain any of these keys; the
loader merges them all:

| Key | What it holds |
|---|---|
| `items` | Content items (nouns, verbs, …; see §2) |
| `guides` | Guide cards per topic (§4) |
| `sentences` | Sentence bank for cloze, the sentence builder and translation (§3.1) |
| `caseSentences` | Accusative sentences for E28 (§3.4) |
| `errors` | "Spot the error" bank (§3.2) |
| `pronounSwaps` | E17 sentences (§3.3) |
| `situations` | E19 du/ihr/Sie situations |
| `subjectContexts` | E18 "which sie?" sentences |
| `animalFamilies` | E24 families |
| `spellingWords` | Words for the spelling dictation (E08) |
| `timeBands` | Part-of-day bands (E20) |
| `compassPoints` | The eight direction noun ids, clockwise from north (E21) |

## 2. Items

Every item has:

| Field | Notes |
|---|---|
| `kind` | `noun`, `verb`, `word`, `letter`, `soundRule`, `minimalPair`, `genderRule`, `phrase`, `chunk`, `sequenceSet`, `pronoun` |
| `id` | Stable, kebab-case, **never reused** (progress is keyed on it). Convention: `noun-<lemma>`, `verb-<infinitive>`, `word-<word>` with ä→ae, ö→oe, ü→ue, ß→ss |
| `topicIds` | One or more topic ids from `course.json`. An item in several topics is **one** item with several ids |
| `english` | The English gloss shown in prompts. Make it unambiguous: two items must not share an English gloss unless their German answer is the same |
| `englishAlternatives` | Other glosses (used to keep multiple-choice distractors fair) |
| `added` | `true` for German written for Stufe rather than taken from the course material |

### noun

```json
{ "kind": "noun", "id": "noun-kind", "topicIds": ["alphabet_words", "gender_das"],
  "lemma": "Kind", "gender": "neuter", "number": "both",
  "plural": "Kinder", "pluralPattern": "er",
  "english": "child", "englishAlternatives": ["kid"],
  "ruleIds": ["rule-das-young"],
  "examples": [ { "de": "Das Kind spielt.", "en": "The child is playing.",
                  "cloze": [ { "gap": "Das Kind" } ] } ] }
```

- `gender`: `masculine` / `feminine` / `neuter`. Omit it only for plural-only
  nouns (`"number": "pluralOnly"`).
- `number`: `both`, `singularOnly` or `pluralOnly`.
- `plural` is required when `number` is `both`, unless the plural is not
  practised (`"practisePlural": false`, e.g. months). `pluralAlternatives`
  lists other accepted plurals.
- `pluralPattern` must match the singular → plural change: `e`, `umlautE`,
  `er`, `umlautEr`, `en` (-n or -en), `nen` (-in → -innen), `s`, `none`,
  `umlautOnly`, `irregular`. The test derives it and complains if it
  differs.
- `hint`: a category hint when the English is ambiguous (`"school/grammar"`).
- `ruleIds`: gender rules this noun illustrates **or breaks**. If it breaks
  one, it must be in that rule's `exceptionNounIds`.
- `examples[].cloze[].gap`: an exact substring of the sentence that is fair
  to gap. Only gap nominative *der/die/das* phrases or article-less nouns;
  never nouns after prepositions or in the accusative/dative.
- `properNoun: true` → gender practice only (brands, mountains, countries).
  `usuallyNoArticle: true` for countries and cities.
- `isTransferOnly: true` → never scheduled; used to test a gender rule on an
  unseen word (E06). Transfer nouns need only `lemma`, `gender`, `english`
  and `ruleIds`.
- `nominalisedFrom`: for *das Lesen* etc., the source word (`"lesen"`),
  used by E23.

### verb

```json
{ "kind": "verb", "id": "verb-lesen", "topicIds": ["verbs_vowel_change"],
  "infinitive": "lesen", "english": "to read", "group": "eToIe",
  "present": { "ich": ["lese"], "du": ["liest"], "erSieEs": ["liest"],
               "wir": ["lesen"], "ihr": ["lest"], "sieSie": ["lesen"] },
  "principalParts": { "praeteritum": "las", "partizip2": "gelesen", "auxiliary": "haben" } }
```

- `group`: `regular`, `sibilantStem`, `dentalStem`, `elnStem`, `aToAe`,
  `eToI`, `eToIe`, `irregular` (the *teaching* category).
- `present`: every person, each a list of accepted forms; the first is
  canonical (`"du": ["bäckst", "backst"]`).
- The test checks every non-irregular table against the rule engine.
  If a verb has a cell the rules cannot produce, list it in `overrides`
  (`"overrides": { "du": "nimmst", "erSieEs": "nimmt" }`).
- `meaningOnly: true` → only meaning/production are practised.
- `principalParts` (Präteritum, Partizip II, auxiliary `haben`/`sein`)
  gives the verb a Perfekt card (E29) and puts it in the topic `perfekt`:
  every verb with principal parts must carry that topic id, and the test
  checks both directions. Leave the parts out when the auxiliary depends
  on region or meaning (*stehen*, *schwimmen*, *bummeln*).
  `"principalPartsAdded": true` marks parts written for Stufe rather than
  taken from the course material.

### word, phrase, chunk, pronoun

```json
{ "kind": "word", "id": "word-gut", "topicIds": ["sound_words"], "german": "gut",
  "pos": "adjective", "english": "good; well" }
{ "kind": "phrase", "id": "phrase-wie-heisst-du", "topicIds": ["du_sie"],
  "german": "Wie heißt du?", "register": "informal",
  "english": "What's your name? (informal)", "pairId": "phrase-wie-heissen-sie" }
{ "kind": "chunk", "id": "chunk-aus-der-schweiz", "topicIds": ["countries"],
  "german": "Ich komme aus der Schweiz.", "english": "I'm from Switzerland.",
  "note": "…" }
{ "kind": "pronoun", "id": "pron-wir", "topicIds": ["pronouns"], "pronoun": "wir",
  "person": "wir", "english": "we" }
```

`pos`: `adjective`, `adverb`, `number`, `pronoun`, `function`,
`interjection`. `register`: `informal`, `formal`, `neutral`; paired phrases
point at each other with `pairId`. `accepted` lists other correct answers.

### letter, soundRule, minimalPair

```json
{ "kind": "letter", "id": "letter-h", "topicIds": ["alphabet"], "glyph": "H",
  "spokenName": "Ha", "ipa": "haː", "hint": "\"hah\"", "english": "H",
  "confusableIds": [] }
{ "kind": "soundRule", "id": "sr-final-g", "topicIds": ["sounds"], "spelling": "-g (end)",
  "position": "wordFinal", "ipa": "k", "hint": "final g sounds like k",
  "english": "-g (end) → [k]", "examples": ["Ta[g]"], "confusableIds": ["sr-g", "sr-ig"] }
{ "kind": "minimalPair", "id": "mp-zahlen-zaehlen", "topicIds": ["sounds"],
  "a": "zahlen", "b": "zählen", "aEnglish": "to pay", "bEnglish": "to count",
  "english": "to pay / to count", "contrast": "a vs ä", "soundRuleId": "sr-ae-long",
  "aIsLessonWord": true, "bIsLessonWord": true }
```

- `spokenName` is what text-to-speech says (never the bare glyph).
- Sound-rule `examples` mark the demonstrated letters with `[ ]`.
  `length` (`long`/`short`) marks vowel rules for the long/short quiz.
  `confusableIds` are the other sounds offered as options.
- Minimal pairs must be ≤ 2 edits apart; set `"wideEdit": true` if a pair
  deliberately differs more.

### genderRule, sequenceSet

```json
{ "kind": "genderRule", "id": "rule-die-suffixes", "topicIds": ["gender_die"],
  "gender": "feminine", "english": "Nouns ending in -ie, -heit, … are die",
  "reliability": "always", "suffixes": ["ie", "heit", "keit", "ung", "schaft", "ei"],
  "exampleNounIds": ["noun-uebung"], "exceptionNounIds": [], "note": "…" }
{ "kind": "sequenceSet", "id": "seq-weekdays", "topicIds": ["calendar"],
  "english": "The days of the week", "orderedItemIds": ["noun-montag", "…"] }
```

`reliability`: `always`, `almostAlways`, `usually`, `tendency`. Every noun
listed must carry the rule in its `ruleIds`, and vice versa.

## 3. Banks

### 3.1 sentences

```json
{ "id": "sent-34", "de": "Er liest ein Buch.", "en": "He is reading a book.",
  "accepted": [], "verbId": "verb-lesen", "person": "erSieEs",
  "nounIds": ["noun-buch"],
  "almost": [ { "text": "…", "reason": "…" } ],
  "mistakes": [ { "text": "…", "reason": "…" } ],
  "builder": false }
```

Only these curated sentences are used for translation (E27); nothing is
generated. `accepted` = other correct translations; `almost` = answers
graded "almost" with a reason; `mistakes` = common wrong answers with a
reason. `builder: true` makes it a word-tile exercise (E26) where word
order is the point. `clozeOnly: true` limits a sentence to verb cloze.

### 3.2 errors (E16)

```json
{ "id": "err-01", "sentence": "Du heißst Anna.", "correct": false,
  "wrongToken": "heißst", "fix": "heißt", "reason": "Stem in -ß: du adds only -t.",
  "verbId": "verb-heissen", "person": "du" }
```

Link each entry to a `verbId` + `person`, a `nounId` or a `phraseId`.
An entry about the accusative also gets `"grammar": "accusative"`, one
about the Perfekt `"grammar": "perfekt"`: only that card of the item uses
it, never its article or present-tense cards. For a Perfekt entry the
test checks that the corrected sentence has the verb's auxiliary for the
entry's `person` and its Partizip II.

### 3.4 caseSentences (E28, the accusative)

```json
{ "id": "acc-13", "de": "Ich habe einen Bruder.", "en": "I have a brother.",
  "nounId": "noun-bruder", "gap": "einen", "verbId": "verb-haben", "person": "ich" }
```

- `gap` is the article right before the object noun, exactly as written:
  `den`/`die`/`das`, `einen`/`eine`/`ein` or `keinen`/`keine`/`kein`. The
  test checks it is the accusative of the noun's gender and that the
  sentence contains `"<gap> <lemma>"`.
- Every noun with a case sentence gets an accusative card, and must carry
  the topic id `case_accusative` (the test checks both directions).
- Keep at least a quarter of the sentences feminine, neuter or plural:
  they are the traps that stop "always add -n".
- Leave out weak nouns (*der Junge → den Jungen*, *der Student*,
  *der Name*): the test rejects them.
- A pronoun object uses `"pronounId"` instead of `"nounId"`, and `gap` is
  the object pronoun, which must appear once in the sentence:
  `{ "id": "acc-p01", "de": "Kennst du mich?", "en": "Do you know me?",
  "pronounId": "pron-ich", "gap": "mich", … }`. The pronoun item carries its
  object form, `"accusative": "mich"`, and the topic id `case_accusative`;
  the test wants two sentences per pronoun.

### 3.3 Other banks

```json
"pronounSwaps": [ { "id": "swap-01", "sentence": "Der Computer ist neu.",
                    "subject": "Der Computer", "answer": "Er",
                    "pronounId": "pron-er", "nounId": "noun-computer" } ]
"situations": [ { "id": "sit-01", "situation": "Your best friend", "answer": "du", "reason": "…" } ]
"subjectContexts": [ { "id": "ctx-01", "sentence": "Sie kommen aus Sofia.",
                       "context": "You're talking to your teacher.", "meaning": "formal" } ]
"animalFamilies": [ { "id": "family-pferd", "umbrellaId": "noun-pferd", "maleId": "noun-hengst",
                      "femaleId": "noun-stute", "youngId": "noun-fohlen" } ]
"timeBands": [ { "fromHour": 6, "toHour": 10, "itemId": "noun-morgen" } ]
"compassPoints": [ "noun-norden", "noun-nordosten", "noun-osten", "noun-suedosten",
                   "noun-sueden", "noun-suedwesten", "noun-westen", "noun-nordwesten" ]
```

The learner's own cards (Library → ＋ My card) use the same item shape
(`noun` or `freeCard`, `topicIds: ["my_cards"]`, `userMade: true`) but live
in the database table `user_items`, not in these files.

## 4. Guides

One guide per topic, 3–8 cards, each ≤ 90 words of English. The first
card is a `tryFirst` question and the last a `practise` card.

```json
{ "topicId": "alphabet", "cards": [
  { "type": "tryFirst", "prompt": "How do you think Germans say W?",
    "options": ["double-u", "vay", "wee"], "answer": 1,
    "explanation": "…", "audio": "…", "revealAudio": "We" },
  { "type": "text", "title": "Umlauts", "body": "Text with **bold** and *italic*.",
    "examples": [ { "de": "Käse", "en": "cheese" } ] },
  { "type": "table", "title": "…", "columns": ["Singular", "Plural"],
    "rows": [["der Mann", "die Männer"]], "audioColumns": [0, 1], "note": "…" },
  { "type": "reference", "ref": "letters", "title": "Letter names" },
  { "type": "verbTable", "title": "e → ie", "verbIds": ["verb-lesen", "verb-sehen"] },
  { "type": "practise", "exercises": ["E09", "E08"] } ] }
```

- `audio` plays with the question; `revealAudio` after the answer.
- `reference` renders from content: `letters`, `soundRules`, `genderRules`
  (with optional `gender`), `verbList` (with `ids`).
- `verbTable` renders conjugation tables with the endings highlighted.

## 5. Worked example: Lesson 2

Say Lesson 2 adds the topic "Family" with two nouns and one verb.

1. Create `assets/content/lesson02/family.json`:

   ```json
   {
     "items": [
       { "kind": "noun", "id": "noun-tochter", "topicIds": ["family"],
         "lemma": "Tochter", "gender": "feminine", "number": "both",
         "plural": "Töchter", "pluralPattern": "umlautOnly",
         "english": "daughter", "ruleIds": ["rule-die-female-beings"] },
       { "kind": "noun", "id": "noun-sohn", "topicIds": ["family"],
         "lemma": "Sohn", "gender": "masculine", "number": "both",
         "plural": "Söhne", "pluralPattern": "umlautE",
         "english": "son", "ruleIds": ["rule-der-male-beings"] },
       { "kind": "verb", "id": "verb-besuchen", "topicIds": ["family"],
         "infinitive": "besuchen", "english": "to visit", "group": "regular",
         "present": { "ich": ["besuche"], "du": ["besuchst"], "erSieEs": ["besucht"],
                      "wir": ["besuchen"], "ihr": ["besucht"], "sieSie": ["besuchen"] } }
     ],
     "guides": [
       { "topicId": "family", "cards": [
         { "type": "tryFirst", "prompt": "Tochter: which article?",
           "options": ["der", "die", "das"], "answer": 1,
           "explanation": "die: female beings are die." },
         { "type": "text", "title": "Family words", "body": "…" },
         { "type": "practise", "exercises": ["E01", "E03", "E04", "E05"] } ] }
     ]
   }
   ```

   Note: *der Sohn* already exists in Lesson 1 as a **transfer** noun
   (`noun-sohn`). Ids must be unique, so either promote the existing item
   (remove `isTransferOnly`, add the topic id) or pick a new id. Never reuse
   an id for a different word.

2. In the gender rules file, add the new nouns to the rules'
   `exampleNounIds` (the test checks both directions).

3. Add the lesson to `course.json`:

   ```json
   { "id": "lesson02", "title": "Unit 2 — Family", "subtitle": "…",
     "files": ["lesson02/family.json"],
     "topics": [ { "id": "family", "title": "Family", "subtitle": "…",
                   "newNoun": { "one": "word", "other": "words" } } ] }
   ```

4. Add `- assets/content/lesson02/` to `pubspec.yaml`, bump
   `contentVersion`, and run `flutter test test/content`.

5. Render the optional audio for the new strings (section 6) and listen
   to the new minimal-pair words and any new letter names.

The new topic appears in Learn, its nouns and verb get the same facets and
exercises as Lesson 1 items, and existing progress is untouched.

## 6. Audio ("Stufe voices")

The app speaks with the phone's voice by default. Settings → Speech →
Voice → **Stufe voices** switches the course to recordings bundled with
the app (`assets/audio/`). They have to be rendered for every new string,
and `flutter test` fails until they are (`test/content/audio_coverage_test.dart`
names the missing text).

After changing any German in the content:

```bash
tool/tts/render.sh
```

What the command does:

1. Lists every string the app can speak, by running every exercise
   generator over the real curriculum. Output: `tool/tts/speakable.json`.
2. Renders only the strings that are new or changed, with Qwen3-TTS on
   the Mac. Each takes about 2 seconds; the full set takes about an hour.
3. Checks each clip with Whisper and retries up to 6 takes.
4. Writes `assets/audio/<voice>/<hash>.ogg` and
   `assets/audio/manifest.json`.

The first run downloads about 13 GB of models into `build/tts/`. It needs
no account and no key. Failures are listed in `tool/tts/report.txt`, and
the command exits with an error when there are any.

- **Write German exactly as it is spoken.** The audio is keyed on the exact
  text, after trimming and collapsing spaces. Changing a comma means a new
  clip.
- **Letters and minimal-pair words** are rendered at the end of a carrier
  sentence ("Hör genau hin. Hütte.") and cut out. The automatic check
  cannot judge a lone letter, so listen to new ones before releasing.
- **Two voices:**
  - Jonas (`de-m1`) speaks everything.
  - Lena (`de-f1`) also speaks the minimal-pair words and letter names,
    which the listening drills rotate. Both voices are defined in
    `tool/tts/voices.json`, each from one reference clip in
    `tool/tts/voices/`. Never re-design a voice without re-rendering all of
    its clips.
- **Size:** about 5.5 MB per lesson-sized set of strings.
- **Text the app cannot know in advance** (your own cards) always uses
  the phone's voice.
- **Gender rules and sequences** have English titles. They are never
  spoken (`hasGermanSpeech` is false), so they get no audio.


## 7. Changing published content

From phase C4 of `docs/CLOUD_DECISION.md`, content is published as
**packs** that the app downloads, so a change reaches learners who already
have cards for it. Until then these rules are good practice; from C4 the
validator enforces them against the last published version.

| You want to | Do this | What the learner sees |
|---|---|---|
| Fix a typo, a translation, an example or a note | Edit the item; keep its `id` | Nothing changes in their schedule |
| Change an answer (a noun's article or plural, a verb form, a word's German) | Edit it and raise the item's `rev` by 1 | The card comes back now, once, with "Corrected: der → die"; its history is kept |
| Remove an item | Set `"retired": true`; never delete it | The card is suspended and leaves the counts |
| Rename, split or merge items | Give the new items new ids and add `"old-id": "new-id"` to the pack's `redirects` | Their cards and history move to the new id |
| Bring a retired item back | Remove `"retired"` | The old card returns with its history |

- **Never reuse an id**, not even a retired one.
- **Version numbers** in `course.json`: patch (1.4.0 → 1.4.1) for fixes,
  minor (1.4 → 1.5) for new items or lessons, major (1 → 2) for a format
  change that needs a newer app (`minAppVersion`).
- **Answer fields** are the German the learner produces or picks. The
  English gloss, notes and guides are not answer fields. Phase C1 lists
  the answer fields of each kind and bank in the validator.
- **A changed German string needs a new audio clip** (§6).
