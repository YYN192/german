# German pronunciation audio: decision (2026-10-02)

Status: **implemented 2026-10-03 as an optional voice source**; see
[Implementation](#implementation-2026-10-03), which overrides the sections
below where they differ.
Evidence: `docs/TTS_RESEARCH.md`. The implementing session follows this
file literally; where it is silent, `docs/archive/TTS_IMPLEMENTATION_PROMPT.md`.

**Before implementing, check the engine gate** (Open questions, item 1).
Everything else in this file is engine-agnostic.

## Implementation (2026-10-03)

Yavor rated the listening page: Qwen3 won (`docs/TTS_RESEARCH.md` →
Listening test). He decided:
- **Keep the phone voice as the default.** In his words, the audio is not
  "substantially better", and bundled audio may not fit a future, more
  online app.
- **Add the bundled audio as an option** that can be switched on and off in
  Settings.

What was built, and where it differs from the sections below:

| Topic | Built |
|---|---|
| Choice | Settings → Speech → **Voice**: *Phone voice* (default) or *Stufe voices*. The choice shows only when audio is bundled, and it is stored in `Settings.speechSource` (and in backups). |
| Routing | `SpeechAvailabilityCubit`: with Stufe voices on, a text that has a clip plays the clip; any other text (own cards) goes to the phone engine. Callers are unchanged. |
| Voices | **Two, not four**, to keep size down: **Jonas** (`de-m1`, male, primary) speaks all 1,658 strings; **Lena** (`de-f1`, female) also speaks the 76-string rotation set (minimal-pair words, letter names). `speakVaried` rotates them when "Vary voices" is on. |
| Engine | Each voice is designed once with `Qwen3-TTS-12Hz-1.7B-VoiceDesign` (reference clip in `tool/tts/voices/`). Every clip is cloned from that reference with `Qwen3-TTS-12Hz-1.7B-Base`, so a voice stays one person. |
| Letters and pairs | Rendered at the end of the carrier sentence "Hör genau hin. X.". The cut is anchored on the carrier word "hin", because Whisper often does not hear the lone letter. Letter clips are 0.28–0.65 s long. |
| Quality gate | Whisper must hear words exactly (digits are mapped to German number words; one Whisper bias is accepted: Staat heard as "Start"). Sentences may differ by one word in four. Letters get the length check only and are marked for review in `tool/tts/cache.json`. Up to 6 takes per clip. |
| Slow and varied | Slow speech is the normal clip at 0.8× (pitch kept, `just_audio` `setSpeed`). The speed settings map as rate ÷ 0.5 (clamped 0.7–1.3); slow is 0.8 × slowRate ÷ 0.35 (clamped 0.6–1.0); minimal pairs play at 0.8 / 1.0 / 1.1. |
| Key | Trim and collapse whitespace (Dart `bundledKey`, Python `key_of`). The renderer refuses non-NFC content instead of normalising it in Dart. |
| Pipeline | `tool/tts/render.sh` runs `speakable_test.dart` → `speakable.json`, then `render.py` → `assets/audio/`. Models go into `build/tts/`. There is no review page yet: letters need a listen (issue #7). |
| Player | `just_audio` 0.10.6 (`JustAudioBundledSpeech`). |
| Held back | 18 strings failed the check even after 12 takes, either real errors or Whisper bias the gate cannot tell apart: Teer (heard "Tier"), Zoo ("So"), bummle ("Bummele"), die Kater ("Karte") and others. They stay on the phone voice, listed in `tool/tts/fallback.txt`. A minimal pair is held back as a whole (Tier/Teer, Zoo/so), so the voice cannot give the answer away. Pair labels "a / b" are joined from the two verified word clips. |
| Size | 3.79 MB of audio; the release APK is 22.54 → 27.59 MB (+5.05 MB, against +6.7 MB estimated). |
| Bug fixed with it | Gender rules and sequences no longer speak their English titles (`ContentItem.hasGermanSpeech`, issue #8). |
| Tests | Routing and settings: `test/features/speech/bundled_speech_routing_test.dart`. Manifest and loader: `just_audio_bundled_speech_test.dart`. Coverage, orphans, a current string list and no English: `test/content/audio_coverage_test.dart`. |

Size, render time and latency are in `docs/PERF_LOG.md` → Bundled audio.

## Engines and voices

- **Engine:** Qwen3-TTS, model `Qwen/Qwen3-TTS-12Hz-1.7B-Base` (voice
  clone) with voices designed once by `Qwen/Qwen3-TTS-12Hz-1.7B-VoiceDesign`;
  tokenizer `Qwen/Qwen3-TTS-Tokenizer-12Hz`; Python package `qwen-tts`
  (0.1.1 tested). Apache-2.0. Runs only on Yavor's Mac (MPS), never in the
  app.
- **Voices:** four bundled German voices, each defined by a design prompt
  and one designed reference clip (≈ 8 s, German sentence) stored in
  `tool/tts/voices/<id>.wav` with its prompt in `tool/tts/voices.json`.
  All renders of a voice clone that reference (Qwen's "design, then
  clone" workflow), so the timbre stays the same across clips.
- **First implementation step (not tested in the research):** design the
  four reference clips, clone-render the 42-item test set
  (`tool/tts_research/testset.json`) in each voice, and check that (a)
  each voice sounds like one person across clips and (b) the QA gate
  passes as well as the VoiceDesign renders did. If either fails, stop
  and ask Yavor (fallback: render with VoiceDesign + a fixed seed per
  voice and let the review pick).

  | id | Display name (voice picker) | Design prompt (shared tail: "Native speaker of standard High German (Hochdeutsch) from Germany, clear studio recording, neutral friendly tone, careful articulation like a language teacher, natural pace.") | Role |
  |---|---|---|---|
  | `de-f1` | Lena | "A woman in her thirties with a warm, clear voice." | **primary**: every string |
  | `de-m1` | Jonas | "A man in his forties with a calm, clear baritone voice." | rotation |
  | `de-f2` | Marie | "A young woman in her twenties with a bright, lively voice." | rotation |
  | `de-m2` | Paul | "A man in his late twenties with a light tenor voice." | rotation |

- Which voice speaks what: `de-f1` renders every string. All four voices
  render the **rotation set**: the 46 minimal-pair words and the 30 letter
  names (strings the enumerator tags `varied` or `letter-name`).
- The voice the learner picks in Settings (`Settings.voiceName` =
  voice id) is the voice for `speak`; strings without a clip in that voice
  play in `de-f1`.

## What is pre-rendered and what is not

- **Pre-rendered:** every string the enumerator lists (1,658 for Unit 1,
  16,628 characters): intro and word-page text, feedback, prompt audio,
  examples, sentence bank, conjugation cells, bare verb forms, guide audio
  and table cells, letter names, sound-rule words, minimal pairs, phrases,
  chunks, pronouns, subject contexts, and "Guten Tag!".
- The enumerator is the research one
  (`tool/tts_research/enumerate/speakable_test.dart`) moved to
  `tool/tts/speakable_test.dart` plus a `tool/tts/enumerate.sh` that runs
  it and writes `tool/tts/speakable.json`. It must keep excluding
  `GenderRule` / `SequenceSet` titles (English).
- **Fix with it:** hide the speaker buttons for `GenderRule` and
  `SequenceSet` on the word page and do not autoplay a `SequenceSet`
  intro; their `spoken` is English (30 strings today).
- **Not pre-rendered:** learner-made cards (`my_cards`) and any other
  text not in the manifest.

## Fallback for unknown text

- Text with no clip goes to the existing `FlutterTtsService` (the phone's
  engine) with today's rate and voice behaviour. This is honest: the phone
  voice is the only offline option for arbitrary text that does not add
  60–115 MB.
- The speller is fully covered: it speaks letter names only.
- `TtsStatus.germanAvailable` is true whenever the manifest loads. The
  "German voice not installed" banner disappears from Today; Settings shows
  a one-line note under the voice picker only when the phone has no German
  voice: "Your own cards use the phone's voice, and none is installed."
  (string in `lib/core/l10n/strings.dart`).

## Slow and varied speech

- **Slow:** the normal clip played at **pitch-preserving speed 0.8**
  (`just_audio` `setSpeed`, Sonic time-stretch). No separate slow
  renders: Qwen3's "speak slowly" instruction gave 0.22–2.0× durations in
  the research, and separate renders would add ~5.5 MB.
- **Settings sliders:** keep both. Playback speed for a clip =
  `clamp(rate / 0.5, 0.7, 1.3)` for `normalRate` and
  `clamp(0.8 × slowRate / 0.35, 0.6, 1.0)` for `slowRate` (defaults give
  1.0 and 0.8). Fallback text keeps passing the raw rates to the phone.
- **Varied (`speakVaried`, R7):** a random bundled voice among those that
  have a clip for the text (all four for the rotation set) when
  `varyVoices` is on, else the chosen voice; speed picked from
  `{0.40, 0.50, 0.55}` mapped to `{0.85, 1.0, 1.1}`.
- `speakSequence` (spelling) is unchanged: one letter clip after another
  with the 600 ms gap.

## Phoneme hints

Qwen3 takes no phoneme input, so hints are **render instructions** in one
data file, `tool/tts/lexicon.json` (build-time only, not shipped; explained
in `docs/CONTENT_GUIDE.md`):

```json
{
  "version": 1,
  "entries": {
    "A":     { "carrier": "Hör genau hin. {text}.", "ipa": "aː" },
    "Staat": { "carrier": "Hör genau hin. {text}.", "ipa": "ʃtaːt", "review": true },
    "du sprichst": { "ipa": "duː ʃpʁɪçst" }
  }
}
```

- `carrier`: render the text inside this sentence and cut the target out
  at the silence gap before it (`render_qwen_carrier.py` logic). **Every
  letter name and every minimal-pair word gets the carrier by default**
  (no entry needed); entries override it.
- `ipa`: used by the QA gate (expected phones) and by cloud engines as
  SSML `<phoneme alphabet="ipa">` if the engine is switched.
- `review: true`: clip needs Yavor's approval (see Acceptance checks).
  Implicitly true for letters and minimal-pair words.
- **QA gate** (all clips, at render time): Whisper large-v3 round-trip
  must match the text after normalisation (letters: skipped, review
  instead), speech duration within 0.5–2.0× of the median for its
  character count, no clip longer than 2.5 s per word + 0.5 s. A failed
  take is re-rendered with the next seed, up to 6 takes; still failing →
  listed in `tool/tts/report.txt` and the render exits non-zero.

## Audio format

- Ogg Opus, mono, **24 kbps** VBR, encoded at 48 kHz (`libopus`,
  `-application audio`), file extension `.ogg`.
- Loudness **−18 LUFS** integrated, true peak ≤ −1.5 dBTP (`loudnorm`).
- Silence trimmed to 40 ms before and 80 ms after speech
  (`silenceremove`, −50 dB).
- Files: `assets/audio/<voice>/<key-hash>.ogg`, where `key-hash` = first
  16 hex chars of SHA-256 of the normalised key (UTF-8).

## Manifest format

`assets/audio/manifest.json`, one file, loaded once at start (hashes in
the example are illustrative):

```json
{
  "version": 1,
  "engine": "qwen3-tts-12hz-1.7b-base",
  "format": "ogg-opus-24k-mono",
  "voices": [
    { "id": "de-f1", "name": "Lena",  "gender": "female", "primary": true },
    { "id": "de-m1", "name": "Jonas", "gender": "male" },
    { "id": "de-f2", "name": "Marie", "gender": "female" },
    { "id": "de-m2", "name": "Paul",  "gender": "male" }
  ],
  "clips": {
    "Hütte": { "de-f1": "de-f1/5c1d0e3fa2b49a10.ogg", "de-m1": "de-m1/5c1d0e3fa2b49a10.ogg",
               "de-f2": "de-f2/5c1d0e3fa2b49a10.ogg", "de-m2": "de-m2/5c1d0e3fa2b49a10.ogg" },
    "das Brötchen": { "de-f1": "de-f1/0a77b2c9d13e4f58.ogg" }
  }
}
```

- **Key normalisation** (Dart and Python, tested to agree): Unicode NFC,
  trim, collapse every whitespace run to one space. Nothing else (case and
  punctuation are kept: "Du isst Obst." and "du isst" are different
  strings).
- Paths are relative to `assets/audio/`.
- `tool/tts/cache.json` (committed) maps key + voice to
  `{ hash, seed, engine, takes, approved }` so re-running renders only new
  or changed text and keeps approved clips.

## Render command

From the repo root, on the Mac:

```bash
tool/tts/render.sh
```

which runs, in order:

```bash
uv venv tool/tts/.venv -p 3.12 && uv pip install -r tool/tts/requirements.txt   # first time only
flutter test tool/tts/speakable_test.dart                                       # writes tool/tts/speakable.json
HF_HOME=tool/tts/.cache tool/tts/.venv/bin/python tool/tts/render.py --engine qwen3
```

- No account, key or environment variable for `--engine qwen3`. First run
  downloads about 13 GB of model files (VoiceDesign, Base, tokenizer,
  Whisper large-v3 for the QA gate) into `tool/tts/.cache` (gitignored).
- Optional `--engine google` reads `GOOGLE_TTS_API_KEY` from the
  environment (never from a file) and renders the same manifest with Chirp
  3 HD voices `de-DE-Chirp3-HD-Kore` (de-f1), `-Charon` (de-m1), `-Aoede`
  (de-f2), `-Puck` (de-m2), using `<phoneme>` from `lexicon.json`. Cost for
  Unit 1: about 20k characters, inside the free 1M/month.
- Time on the M5 Pro for Unit 1: about 1,658 + 3 × 76 clips × 1.5–3 s ≈
  1–1.5 h first time; a new lesson re-renders only its new strings.
- `tool/tts/review.html` (from `make_listen.py`) lists every clip marked
  for review with ✓/✗ buttons and writes back the approvals file that
  `render.py --apply-review review.json` merges into `cache.json`.

## Playback package

**`just_audio` 0.10.6** (2026-06-29, MIT).

- Adds 0.71 MB to an arm64 release APK (measured; flutter_soloud +4.00 MB,
  audioplayers +0.17 MB).
- ExoPlayer (media3 1.4.1) parses Ogg itself and decodes Opus with the
  platform decoder (Android 5.0+), so `.ogg` Opus plays on minSdk 24;
  audioplayers relies on the platform MediaPlayer for Ogg Opus, which the
  platform table does not guarantee before Android 10.
- `setSpeed` is pitch-preserving; completion via `processingStateStream`
  (`completed`) keeps `speak` completing when playback ends.
- Its library manifest declares no permissions; the release manifest still
  strips INTERNET.
- One `AudioPlayer`, preloaded with the next clip where the caller knows
  it is coming (session prompt audio); `stop()` stops it.

## Licences and attribution

Ship under About → Licences (`LicenseRegistry` in `lib/app/bootstrap.dart`):

```
German speech audio
Generated with Qwen3-TTS (Qwen team, Alibaba Cloud), licensed under the
Apache License, Version 2.0. The voices are synthetic; they do not imitate
any real person.
```

- The Apache-2.0 licence covers the model, not the generated audio; Stufe
  does not redistribute the model, so the line above is a courtesy credit,
  not a legal duty.
- `just_audio` (MIT) and its dependencies appear through Flutter's
  generated licence list automatically.
- If the engine gate switches to Google: replace the first two lines with
  "Generated with Google Cloud Text-to-Speech (Chirp 3 HD)." (Google
  requires no attribution; keep the credit.)
- No human recordings and no third-party voice references ship.

## Expected APK size

| | MB |
|---|---|
| Today (release, arm64, obfuscated) | 22.5 |
| `just_audio` | +0.7 |
| `de-f1`, all 1,658 strings, Opus 24 kbps (Qwen3 pace ≈ 1.4 × the measured 3.94 MB) | +5.5 |
| `de-m1`, `de-f2`, `de-m2` × 76 rotation strings | +0.5 |
| **Total** | **≈ 29.2** (+6.7) |

Per added lesson of Lesson 1's size: about +5.5 MB. Past ~4 lessons,
drop to Opus 16 kbps (−30 %) or move audio to an install-time asset pack.

## Acceptance checks

1. `flutter test` includes a coverage test: every enumerator string has a
   `de-f1` clip; every rotation string has all four; fails naming the text.
2. Manifest integrity test: every path exists, no orphan `.ogg`, all clips
   are Ogg Opus mono, ≤ 2.5 s per word + 0.5 s.
3. Normalisation test: Dart and `tool/tts/normalise.py` give identical keys
   for a fixed list (NFD umlauts, ß, double spaces, tabs, punctuation).
4. QA gate: `tool/tts/report.txt` shows 0 failures; every letter and
   minimal-pair clip in all four voices is approved by Yavor in
   `review.html`.
5. Playback unit tests (player behind a fakeable interface): known text →
   right clip and voice; unknown → fallback; slow → speed 0.8 × setting;
   varied → rotates over voices with a clip; `speak` completes after
   playback; `stop` stops.
6. On the `Pixel_9_API_36` emulator, airplane mode on: a letter (Tables →
   Alphabet), a minimal pair (Sound lab), a dictation and its slow replay,
   a word-page sentence play; a learner card plays through the phone voice.
7. Tap-to-sound latency median of 10 < 150 ms on the emulator and on the
   Xiaomi, logged in `docs/PERF_LOG.md`.
8. Release APK: no INTERNET (`aapt2 dump permissions`), 16 KB aligned,
   Yavor's signing key, size within ±1.5 MB of the table above.
9. Word page of a gender rule shows no speaker button; no English text is
   spoken by any German voice.

## Open questions for Yavor

1. **Engine gate.** Rate `listen.html` (or at least letters and minimal
   pairs). If the Qwen3 clips (and the carrier clips) average **≥ 4 on
   "Correct"**, keep Qwen3. If not, or if you prefer: create a Google Cloud
   project with billing enabled (free tier covers it), set
   `GOOGLE_TTS_API_KEY` in your own terminal, run
   `build/tts_research/venv_eval/bin/python build/tts_research/render_cloud.py`
   (set up as in `tool/tts_research/README.md`),
   re-run `make_listen.py` with the `google-chirp3hd-*` folders added, and
   rate again; the higher "Correct" score wins, ties go to Qwen3 (no
   account).
2. **Slow speed.** Is 0.8× time-stretched playback natural enough for the
   dictation slow replay? If not, add separate slow renders (+5.5 MB).
3. **Commit audio to git?** ~6 MB of `.ogg` for Unit 1. Committing is
   simplest; Git LFS or render-on-build are alternatives.
4. **Voice names.** Lena, Jonas, Marie, Paul are placeholders.
5. **Learner cards:** accept the phone voice for them, as decided above?
