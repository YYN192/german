# German pronunciation audio: research (2026-10-02)

## Recommendation

Bundle **pre-rendered audio for every German string the course can speak**
(1,658 strings), rendered on Yavor's Mac with **Qwen3-TTS 1.7B**
(Apache-2.0, free, no account, no key) behind an automatic quality gate,
and keep the phone's voice only for learner-made cards.
It adds about **7 MB** to the APK, costs **$0**, and works in airplane mode.
The 76 isolated items where every engine is weakest (30 letter names,
46 minimal-pair words) get a one-time human approval. If Yavor's ears rate
Google Chirp 3 HD clearly higher (one optional render with his own key),
the same pipeline switches engine with one flag.

Listening-test results (Yavor, 2026-10-03, 272 blind ratings): see
[Listening test](#listening-test). Qwen3-TTS won; Yavor chose to ship it as
an **optional** source next to the phone voice (default), see
`docs/TTS_DECISION.md` → Implementation.

## What the app actually says

Measured, not grepped: a throwaway test
(`tool/tts_research/enumerate/speakable_test.dart`) loads the real
curriculum, walks every item, guide card and sentence bank, and runs
`ExerciseFactory.build` for every item × facet × card state × planned
exercise × 64 random seeds (1.43 M exercises), collecting every string
handed to the speech seam. 32 and 64 seeds give the identical set.

| | Count | Characters |
|---|---|---|
| Distinct German strings | **1,658** | **16,628** |
| ... offered slow (feedback panel, word page, dictation) | 1,604 | 15,472 |
| ... spoken with voice rotation (`speakVaried`, minimal pairs) | 46 | 222 |
| ... letter names (alphabet, spelling dictation, speller) | 30 | 67 |
| Single tokens (one word, no spaces) | 564 | |
| Median / p90 / max length | 9 / 17 / 80 chars | |

By kind (a string can have several): feedback 1,538 · prompt audio 637 ·
intro/word page 604 · say-it model 357 · conjugation cells 330 · dictation
words 245 · example sentences 215 · bare verb forms 188 · sound-rule words
109 · guide table cells 74 · sentence bank 58 · infinitives 57 · minimal
pairs 46 · letters 30 · dictation sentences 30 · phrases 19 · guide audio 11
· chunks 10 · pronouns 8 · subject contexts 7 · "Guten Tag!" 1.

Volume for cloud pricing: 1 voice normal + separate slow renders = 32.1k
characters; 4 voices = 128k; 6 voices = 193k. Every option below fits a
free tier many times over; cost is not the deciding factor.

**Not from content:** learner cards (any text), the Sound lab speller
(letter names only, so fully covered by the 30 letter clips), the settings
preview "Guten Tag!" (included above).

**Bug found:** `GenderRule` and `SequenceSet` items return their *English*
title from `spoken` (e.g. "Nouns ending in -ig, -ich, -ling are der", "The
days of the week"). The word page's speaker buttons and the SequenceSet
intro autoplay speak these 30 English titles with the German voice today.
They are excluded from the audio set; the implementation should hide the
speaker for them (or speak their German examples instead).

## Comparison

Scores are from the 42-item test set (§ Method). WER = Whisper large-v3
word error rate per kind (lower is better; letters are unreliable for
Whisper, see below). "Checks" = learner-critical phone checks passed
(ü/ö rounding, ich/ach, final devoicing, short ü) from a phone recogniser.

| Option | Correct (proxy) | Natural | Voices | Cost Unit 1 / per lesson | APK added | Unknown text | Latency | Upkeep |
|---|---|---|---|---|---|---|---|---|
| **Qwen3-TTS 1.7B VoiceDesign, pre-rendered (rec.)** | nouns WER 0.0–0.13, verbs 0.08, sentences 0.0; minimal pairs 0.3–0.5; letters fail without carrier (hallucinates); 6–7/15 checks | high (LLM TTS) | unlimited (described voices) | $0 / $0; ~1.5–2 s per clip on M5 Pro | ~5.5 MB voice 1 + ~0.8 MB 3 extra voices for 76 items + 0.7 MB player | phone voice | clip from assets, < 150 ms expected | 4.5 GB model on Mac; QA gate re-renders failures |
| Chatterbox Multilingual V3 (MIT), pre-rendered | sentences 0.0, nouns 0.25–0.63, minimal pairs 0.4–1.3; prepends syllables ("an statt"), letters hallucinate badly; 7–10/15 checks | high | clone of CC0 reference voices | $0 / $0; ~3 s per clip | as above | phone voice | as above | Perth watermark in every clip; needs reference recordings |
| Google Chirp 3 HD, pre-rendered (cloud at build time) | **not measured** (needs Yavor's key); SSML `<phoneme>` IPA supported | high (vendor) | 30 named voices for de-DE | $0 (free 1M chars/month) / $0; billing account required | as Qwen | phone voice | as above | account + key on Mac |
| Azure AI Speech neural, pre-rendered | **not measured**; full IPA/SAPI phoneme + custom lexicon for de-DE | high (vendor) | ~15 de-DE voices incl. multilingual | $0 (F0 0.5M chars/month) | as Qwen | phone voice | as above | account + key |
| Amazon Polly neural | not measured; IPA phoneme | medium | 2 de-DE neural (Vicki, Daniel) | $0 first 12 months, then ~$0.5 | as Qwen | phone voice | as above | account + key |
| Piper (best: thorsten-high), pre-rendered | sentences 0.0, nouns 0.06; **isolated words wrong**: Hütte→[hat], Hüte→[hotə], Bücher→[biːɕ], sprichst→[ʃprɪkst]; 4/15 checks | low–medium (VITS) | 1 good male, female voices weak | $0 | ~4 MB | phone voice | as above | espeak-ng front end errors |
| Piper / Kokoro on device (sherpa-onnx) | same front end as Piper; Kokoro has no German | low–medium | per model | $0 | 60–115 MB per voice + runtime | covered | model load + synth | large |
| Human recordings (Commons/Lingua Libre) | correct when present | natural | dozens, inconsistent | $0, CC BY-SA attribution | small | — | — | coverage gaps |
| Phone voice (status quo) | rejected by Yavor by ear | rejected | what the phone has | $0 | 0 | covered | engine | none |

## Listening test

Blind ratings by Yavor on `tool/tts_research/listen.html` (1–5; Correct =
every sound right for a learner, Natural = sounds like a person; codes
decoded with `listen_codes.json`):

| Option | Correct | Natural | Letters | Minimal pairs | Nouns | Verb forms | Sentences | Ratings |
|---|---|---|---|---|---|---|---|---|
| Human (Commons, vowels only) | **4.6** | **4.6** | 4.6 | – | – | – | – | 5 |
| Qwen3 VoiceDesign male | **3.8** | 3.8 | 2.7 | 3.5 | **4.2** | **4.7** | **5.0** | 37 |
| Qwen3 female, carrier cut | 3.7 | **4.1** | **3.2** | **4.1** | – | – | – | 15 |
| Qwen3 VoiceDesign female | 3.4 | 3.8 | 2.7 | 2.8 | 3.9 | 4.0 | 5.0 | 37 |
| Piper thorsten-high | 2.5 | 1.7 | 2.9 | 2.2 | 2.0 | 3.2 | – | 33 |
| Chatterbox V3 (Thorsten ref.) | 2.2 | 1.3 | 1.5 | 1.5 | 3.1 | 3.2 | – | 33 |
| Chatterbox V3 (Kerstin ref.) | 2.0 | 1.4 | 1.2 | 2.3 | 2.4 | 2.2 | 3.0 | 34 |
| Piper kerstin-low | 1.4 | 1.0 | 1.0 | 1.0 | 2.1 | 1.8 | – | 33 |

- The proxies were right about the ranking: Qwen3 first, Piper and
  Chatterbox far behind.
- Qwen3 is excellent on sentences and verb forms, and good on nouns.
- Letters stay weak for every generated voice (2.7–3.2) against 4.6 for
  the human recordings. Minimal pairs improve with the carrier cut
  (2.8 → 4.1).
- Yavor's verdict: good, but "nothing out of the ordinary or substantially
  better" than a decent phone voice, and not worth making the default.
  Keep the phone voice and offer Qwen3 as an option.

## Evidence

### Proxy measurements (42-item test set, Whisper large-v3 + wav2vec2 phones)

All numbers in `tool/tts_research/eval/summary.json`; per-clip transcripts
in `eval/<option>.json`. Proxies, not ears: Whisper normalises towards
real words ("Staat" heard as "Stadt" may be Whisper's prior), and isolated
vowels are hard for both recognisers (the human recording of "U" gave an
empty phone string; Whisper writes a correct [ɛː] as "Äh.").

| Option | WER all | Exact | letters | minimal pairs | nouns | verbs | sentences | slow | checks |
|---|---|---|---|---|---|---|---|---|---|
| qwen3-vd-male | 0.75 | 0.69 | 2.8 | **0.3** | **0.0** | 0.08 | **0.0** | 0.0 | 7/15 |
| qwen3-vd-female | 0.59 | 0.57 | — | 0.5 | 0.13 | — | **0.0** | 0.0 | 6/15 |
| chatterbox-v3-kerstin | 0.95 | 0.41 | — | 0.4 | 0.63 | — | 0.0 | — | **10/15** |
| chatterbox-v3-thorsten | 1.12 | 0.50 | — | 1.3 | 0.25 | — | 0.0 | — | 7/15 |
| piper-thorsten-high | 0.39 | 0.59 | 0.9 | 0.7 | 0.06 | 0.0 | 0.0 | 0.0 | 4/15 |
| piper-thorsten-medium | 0.42 | 0.59 | 1.1 | 0.5 | 0.0 | 0.25 | 0.0 | 0.0 | 4/15 |
| piper-karlsson-low | 0.55 | 0.48 | 1.0 | 1.1 | 0.0 | 0.33 | 0.03 | 0.0 | 6/15 |
| piper-ramona / kerstin / eva_k | 0.75 / 1.10 / 0.67 | | | 1.0–1.7 | 0.19–0.75 | | 0.03–0.11 | | 2–4/15 |
| piper-mls s0 / s1 | 1.55 / 3.05 | 0.0 | | | | | 1.8 / 8.0 | | 1/15 |

What the transcripts show (examples, not averages):

- **Generative models hallucinate on single letters.** Chatterbox: "E" →
  "der Einfluss um Hardcard …" (3 s), "Ü" → "Ü, Üta mit einem Lassen …";
  Qwen3: "E" → 7.6 s of babble. Chatterbox also prepends a syllable to
  short words ("an statt", "an den") and Qwen3 sometimes adds a tail
  ("das Brötchen" + 2.9 s).
- **On real words and sentences the generative models are good**: Qwen3
  says "du sprichst" with [ç], "Die Königin lächelt.", all six sentences
  exactly; Qwen3 male got 8/10 minimal-pair words ("Staat" heard as "Start",
  "den" as "Denn") and once repeated a word ("Buch. Buch.").
- **Piper is stable but wrong where it matters**: isolated "Hütte" heard
  as "Hauke" (phones h a t), "Hüte" as "Gut", "Bücher" as "Wiescher".
  Its espeak-ng front end turns "sprichst" into [ʃprɪkst] (all 3 strings
  with it), leaves "Mädchen" with a voiced [d], and says "Ypsilon" as
  [ˈʏpsiːlˌoːn] (`tool/tts_research/espeak_scan.txt`).
- **Carrier sentences help, letters stay unproven.** "Der Buchstabe
  heißt A." made Whisper confirm 18/20 letters and pair words *in
  context* (A, O, Ö, Hütte, Hüte, Stadt, Buch, Bücher right in 4/4 takes),
  but Whisper's word timestamps cut too early ("…heißt" stayed in the
  clip). With a real pause ("Hör genau hin. Hütte.") and a silence-gap
  cut, all 7 minimal-pair words that produced a clip transcribe exactly
  (WER 0.0, `eval/qwen3-vd-female-carrier.json`); 5 items produced no
  usable gap. For letters the cut is not reliable either (the "E" clip
  still holds the whole carrier), and Whisper cannot certify an isolated
  letter anyway (it writes a correct [ɛː] as "Äh."). So letters, and
  every minimal-pair word, need human approval.
- **Vowel length** (speech duration of long ÷ short member, should be
  > 1): Qwen3 male Hüte/Hütte 1.59, den/denn 0.89; Qwen3 female 0.98 /
  1.12; Piper thorsten-high 0.86 / 0.77; Staat/Stadt ≈ 1.0 for most
  engines. Length differences in isolation are small for every engine;
  this is exactly what the listening test must judge.
- **Slow speech by instruction is unreliable** for Qwen3 (slow/normal
  duration 0.22–2.0); Piper's `length_scale` gives a steady 1.26–1.31.

### Size (measured)

All 1,658 strings rendered with Piper thorsten-high, silence trimmed,
−18 LUFS (`tool/tts_research/size_estimate_sizes.json`): 21.3 min of speech.

| Format | Full set, 1 voice |
|---|---|
| **Ogg Opus 24 kbps** | **3.94 MB** |
| Ogg Opus 16 kbps | 2.81 MB |
| Ogg Opus 32 kbps | 5.07 MB |
| AAC 32 kbps (m4a) | 6.85 MB |
| AAC 48 kbps (m4a) | 9.32 MB |
| MP3 32 kbps | 5.40 MB |

Qwen3 speaks about 1.4× longer than Piper on the same words (17–21 s vs
13 s for nouns + verbs + sentences of the test set), so a Qwen3 voice is
about **5.5 MB** at Opus 24 kbps. Size grows linearly with content: a
lesson like Lesson 1 adds about 5.5 MB per full voice.

### Playback packages (measured APK delta, arm64 release, throwaway app)

| Package | Version (date) | APK added | Decodes Ogg Opus on API 24 | Pitch-preserving speed | Permissions merged |
|---|---|---|---|---|---|
| **just_audio** | 0.10.6 (2026-06-29) | **+0.71 MB** | yes, ExoPlayer (media3 1.4.1) has its own Ogg extractor; Opus decoder is in Android since 5.0 | `setSpeed` (Sonic) | none (library manifest is empty) |
| flutter_soloud | 5.1.5 (2026-09-29) | +4.00 MB | yes (bundles libopus/libogg) | not documented | none |
| audioplayers | 6.8.1 (2026-06-27) | +0.17 MB | via platform MediaPlayer: Ogg container listed, but Opus-in-Ogg support on API 24–28 is not guaranteed by the platform table | `setPlaybackRate` | none |

Baseline throwaway app 15,487,490 B; with flutter_soloud 19,487,750 B;
just_audio 16,194,058 B; audioplayers 15,652,583 B. Tap-to-sound latency
was not measured on a device in this session (acceptance check in the
decision).

### Human recordings

- Wikidata German lexeme forms with audio (P443): 33,973 forms. Coverage
  of Stufe: 853 of 1,036 single words / article+noun lemmas (82 %), 34 of
  46 minimal-pair words (missing Hütte, Kahn, Koma, Komma, Leid, Leute,
  Teer, Ofen, offen, bitte, bitter, zählen), **0 of 30 letter names**.
  Many different speakers and microphones.
- Commons "De-X Buchstabe.ogg" (one speaker, user Jeuwre, CC BY-SA 4.0):
  20 of 30 letters; Ä, Ö, Ü, ß, N, P, Q, T, W, Y missing.
- Lingua Libre German: 26,319 files (Category:Lingua_Libre_pronunciation-deu).
- Verdict: a supplement, not a source: inconsistent speakers, gaps exactly
  where the course needs them, share-alike attribution per file.

## Costs, licences and terms (read 2026-10-02)

| Source | Price / free tier | Output use | Attribution |
|---|---|---|---|
| Qwen3-TTS weights + code | free | Apache-2.0 on the model; generated audio is ours | none required; credit recommended |
| Chatterbox (Resemble AI) | free | MIT; every clip carries an inaudible Perth watermark | none required |
| Piper voices | free | thorsten, kerstin: CC0 data; mls: CC BY 4.0; eva_k, karlsson, ramona: M-AILABS BSD-style (keep notice); pavoque: CC BY-NC-SA (**excluded**) | per voice |
| Google Cloud TTS | Chirp 3 HD $30/1M chars, free 1M/month; Neural2 $16/1M free 1M; Standard/WaveNet $4/1M free 4M; billing must be enabled | "You can use the audio data files you create … to power your applications" | none |
| Azure AI Speech | F0: 0.5M chars/month free; neural $15/1M | Product Terms allow commercial use of prebuilt neural voice output (MS Q&A answer 2026-08-27) | none |
| Amazon Polly | neural $16/1M, free 1M/month for 12 months; generative $30/1M | "cache and replay … at no additional cost"; "store … for redistribution" | none |
| ElevenLabs | Free 10k chars/month (no commercial licence, attribution); Starter $6/month | paid plans commercial | free plan: required |
| OpenAI TTS | gpt-4o-mini-tts ≈ $0.015/min | usage policy: must disclose AI voice to end users | disclosure |
| Commons / Lingua Libre | free | CC BY-SA (mostly) | per file, share-alike |

## Rejected options and why

- **Piper (any German voice), on Mac or on device:** isolated words and
  umlauts wrong in exactly the minimal-pair drills; espeak-ng front end
  errors (sprichst); female voices weak; mls voices unusable (sentence WER
  1.8–8.0). On device it also adds 60–115 MB per voice.
- **Kokoro:** no German.
- **Coqui XTTS-v2:** Coqui Public Model License (HF model card), which
  restricts use to non-commercial purposes.
- **Voxtral TTS (mistralai/Voxtral-4B-TTS-2603), F5-TTS (SWivid/F5-TTS):**
  CC BY-NC 4.0 (HF model cards); Stufe may be shared freely, so excluded.
- **ElevenLabs:** only `eleven_flash_v2` (English) supports phoneme tags;
  free plan forbids commercial use; nothing a free cloud tier does not do.
- **OpenAI TTS:** no phoneme control; requires an AI-voice disclosure.
- **On-device neural TTS as the main engine:** 60–115 MB+ per voice and
  quality no better than Piper; violates the < 15 MB goal.
- **Chatterbox V3 as the main engine:** close to Qwen3 on sentences, but
  more syllable insertions on short words, needs real-person reference
  recordings to clone, and watermarks every clip. Kept as the second local
  candidate in the listening test.
- **Human recordings as a source:** coverage gaps (0/30 letters,
  12 minimal-pair words missing), inconsistent speakers.
- **Phone voice:** rejected by Yavor; stays only as the fallback for
  learner-made text.

## Risks and what would change the recommendation

- **Yavor's ears disagree with the proxies.** If Qwen3 rates below 4/5
  "Correct" on letters or minimal pairs, render the test set with Google
  Chirp 3 HD (`render_cloud.py`, free, needs his key) and switch the engine
  if it rates higher. The pipeline is engine-agnostic.
- **Qwen3 is stochastic.** Re-rendering changes clips; the render cache
  (hash of text + voice + engine version + seed) keeps clips stable, and
  the quality gate rejects hallucinated takes. Letters and minimal pairs
  need human approval once per new clip.
- **Voice consistency.** VoiceDesign samples a voice per call; the decision
  uses Qwen's "design once, then clone" workflow (not tested in this
  session). If clones drift, render with one fixed reference per voice and
  approve a sample; if still unacceptable, switch engine.
- **Slow speech** is 0.8× pitch-preserving playback of the normal clip
  (Qwen3's "speak slowly" instruction gave 0.22–2.0× durations). If Yavor
  finds 0.8× unnatural, add separate slow renders (+~5.5 MB).
- **Size:** ~7 MB for Unit 1, ~5.5 MB per further lesson. At 3–4 lessons
  this needs Opus 16 kbps (−30 %) or an on-demand asset pack.

## Method

- Test set (`tool/tts_research/testset.json`, 42 items): letter names A,
  E, I, O, U, Ä, Ö, Ü, Eszett, Ypsilon; minimal-pair words Hütte/Hüte,
  Stadt/Staat, den/denn (content's long/short e pair; Beet/Bett is not in
  the content), schon/schön, Buch/Bücher; nouns der Tag, das Land, der
  Käse, die Tür, das Brötchen, die Uhr, der Vater, das Mädchen; forms du
  liest, er fährt, du isst, er läuft, ihr seid, du sprichst; six
  sentence-bank sentences; two slow items. Each has a reference IPA.
- Renders: 8 Piper voices (render_piper.py), Chatterbox V3 with two CC0
  German references (Kerstin dataset, Thorsten-Voice dataset;
  render_chatterbox.py), Qwen3 VoiceDesign female and male
  (render_qwen.py), Qwen3 carrier variant for letters and pairs
  (render_qwen_carrier.py), 5 human letters from Commons.
- Proxies (eval_proxies.py): Whisper large-v3 (MLX) transcript and WER;
  phone string from facebook/wav2vec2-xlsr-53-espeak-cv-ft vs reference
  IPA; targeted checks; long/short duration ratio; LUFS; edge silence.
- Blind listening page (make_listen.py → listen.html): 42 items × 8
  options, per-item random order, hidden codes pinned in
  `listen_codes.json`, ratings saved in the browser, summary to paste back.
- Cloud renders (render_cloud.py): Google Chirp 3 HD, Azure, Polly; keys
  only from environment variables; not run (no account in this session).

## Proposed tool files

Committed copy in `tool/tts_research/` (see its README; the working
copy in `build/tts_research/` is gitignored and holds the ~19 GB of
models and the audio renders). The implementing session decides what to
move to `tool/tts/`:

| File | Purpose |
|---|---|
| `enumerate/speakable_test.dart` | exact speakable-string enumerator (real curriculum + generators) |
| `render_qwen.py`, `render_qwen_carrier.py` | Qwen3 render; carrier + silence-gap cut + best-of-N for isolated items |
| `render_cloud.py` | Google / Azure / Polly render, keys from env |
| `render_piper.py`, `render_chatterbox.py` | the rejected engines, for reproduction |
| `eval_proxies.py` | Whisper + phone-recogniser QA gate |
| `size_estimate.py` | trim, −18 LUFS, encode, size per format |
| `make_listen.py` | blind listening page |
| `notes.md` | raw log of every source and number |

Re-fetching the models: `piper.download_voices`, `huggingface_hub.snapshot_download`
for `mlx-community/whisper-large-v3-mlx`, `facebook/wav2vec2-xlsr-53-espeak-cv-ft`,
`ResembleAI/chatterbox`, `Qwen/Qwen3-TTS-12Hz-1.7B-VoiceDesign`,
`Qwen/Qwen3-TTS-Tokenizer-12Hz` (about 19 GB in `build/tts_research/hf_cache`).

## Sources (all read 2026-10-02)

- Google Cloud TTS pricing: https://cloud.google.com/text-to-speech/pricing
- Google TTS basics (output use): https://docs.cloud.google.com/text-to-speech/docs/basics
- Google Chirp 3 HD (SSML, phoneme, voices, de-DE): https://docs.cloud.google.com/text-to-speech/docs/chirp3-hd
- Azure Speech pricing: https://azure.microsoft.com/en-us/pricing/details/speech/
- Azure SSML pronunciation (ipa/sapi/x-sampa, lexicon, de-DE sapi set; updated 2026-06-05): https://learn.microsoft.com/en-us/azure/ai-services/speech-service/speech-synthesis-markup-pronunciation
- Azure output redistribution (MS Q&A, 2026-08-27): https://learn.microsoft.com/en-in/answers/questions/5987029/
- Amazon Polly pricing / caching: https://aws.amazon.com/polly/pricing/ , https://aws.amazon.com/polly/faqs/
- ElevenLabs API pricing: https://elevenlabs.io/pricing/api ; phoneme support: https://elevenlabs.io/docs/overview/capabilities/text-to-speech/best-practices ; free-plan terms summary: https://bigvu.tv/blog/elevenlabs-pricing-2026-plans-credits-commercial-rights-api-costs/
- OpenAI TTS (disclosure): https://developers.openai.com/api/docs/guides/text-to-speech ; pricing: https://costgoat.com/pricing/openai-tts
- Piper voice model cards: https://huggingface.co/rhasspy/piper-voices/tree/main/de/de_DE
- M-AILABS licence (archived 2023-02-05; site offline): https://web.archive.org/web/20230205115003/https://www.caito.de/2019/01/03/the-m-ailabs-speech-dataset/
- Kerstin dataset (CC0): https://github.com/rhasspy/dataset-voice-kerstin
- Thorsten-Voice dataset (CC0): https://huggingface.co/datasets/Thorsten-Voice/TV-44kHz-Full
- Chatterbox (MIT, V3, watermark, accent note): https://github.com/resemble-ai/chatterbox
- Qwen3-TTS (Apache-2.0, models, design-then-clone): https://github.com/QwenLM/Qwen3-TTS
- 2026 open-model surveys: https://pinggy.io/blog/best_open_source_self_hosted_text_to_speech_models/ , https://texttolab.com/blog/open-source-text-to-speech
- Android media formats: https://developer.android.com/media/platform/supported-formats
- Packages: https://pub.dev/packages/just_audio , https://pub.dev/packages/flutter_soloud , https://pub.dev/packages/audioplayers , https://pub.dev/packages/sherpa_onnx
- Lingua Libre German category: https://commons.wikimedia.org/wiki/Category:Lingua_Libre_pronunciation-deu ; Commons letters "De-X Buchstabe.ogg"; Wikidata Query Service (P443 on German lexemes)
