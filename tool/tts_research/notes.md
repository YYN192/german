# TTS research notes (session 2026-10-02)

## Step 1: speakable set
- Enumerator: build/tts_research/enumerate/speakable_test.dart -> speakable.json
- Static walk (items, guides, sentence bank, subject contexts) + dynamic walk
  (ExerciseFactory.build over all items x facets x card states x types x plan
  variants x 12 seeds) + ExtrasBuilder.topicSpecific.

## Sources read (date 2026-10-02 unless noted)
- Step 1 result (saturated: 32 vs 64 seeds identical): 1,688 distinct strings, 17,874 chars.
  See enumerate/summary.txt. 1,604 strings (16,718 chars) are offered slow; 46 minimal-pair
  words are spoken with voice rotation; 30 letter names (incl. spelling).
  1 voice normal+slow = 34.6k chars; 4 voices = 138k; 6 voices = 208k.

### Prices / terms (read 2026-10-02)
- Google Cloud TTS pricing https://cloud.google.com/text-to-speech/pricing : Chirp 3 HD $30/1M,
  free 1M/mo; Neural2 $16/1M free 1M; Studio $160/1M (free 1M per page today; 3rd-party says 100k);
  WaveNet/Standard $4/1M free 4M. Billing must be enabled.
- Google docs basics https://docs.cloud.google.com/text-to-speech/docs/basics : "You can use the
  audio data files you create ... to power your applications" (subject to GCP ToS). No attribution.
- AWS Polly pricing https://aws.amazon.com/polly/pricing/ : neural $16/1M (free 1M/mo first 12 mo),
  generative $30/1M (free 100k/mo first 12 mo); "You can cache and replay ... at no additional cost".
  polly page: "Store ... output in standard audio files ... for redistribution".
- Azure pricing https://azure.microsoft.com/en-us/pricing/details/speech/ : F0 0.5M chars/mo free;
  neural $15/1M (page). MS Q&A 2026-08-27: Product Terms allow commercial use of prebuilt neural
  voice output (answer frames it for paid tier).
- Piper voices (HF rhasspy/piper-voices MODEL_CARDs): thorsten (CC0), thorsten_emotional (CC0),
  kerstin (CC0), mls (CC BY 4.0, 236 speakers), eva_k/karlsson/ramona (M-AILABS: BSD-style,
  commercial ok, keep notice), pavoque (CC BY-NC-SA -> excluded).
- M-AILABS licence via web.archive.org snapshot 2023-02-05 of caito.de (site DNS dead today).
- Lingua Libre deu: 26,319 files in Category:Lingua_Libre_pronunciation-deu (CC BY-SA mostly).
- Open models 2026: Qwen3-TTS (Apache-2.0, Jan 2026, 10 langs incl de), Chatterbox multilingual
  (MIT, 23 langs, v3 Jun 2026), Kokoro (no German), Voxtral TTS (CC BY-NC), Higgs Audio v3 (?).
- Step 1 FINAL (64 seeds): 1,658 German strings, 16,628 chars. 30 English titles (GenderRule /
  SequenceSet `spoken` = English) are spoken by German TTS today (word page speaker; SequenceSet
  intro autoplay) -> app bug, listed in enumerate/english_spoken_by_german_tts.txt, excluded.
- Google Chirp 3 HD doc https://docs.cloud.google.com/text-to-speech/docs/chirp3-hd : SSML supported
  for synchronous requests incl <phoneme>; custom pronunciations IPA/X-SAMPA; speaking_rate 0.25-2.0;
  de-DE supported; 30 named voices (e.g. Achernar F, Charon M, Kore F, Puck M ...).
- Azure SSML pronunciation doc (updated 2026-06-05): phoneme alphabets ipa/sapi/ups/x-sampa; sapi
  phone set defined for de-DE; custom lexicon per locale (ipa or x-microsoft-sapi).
- ElevenLabs API pricing https://elevenlabs.io/pricing/api : Free 10k chars (multilingual), Starter
  $6/mo 75k chars; overage $0.08/1k multilingual. Phoneme tags only on eleven_flash_v2 (English).
  Free plan: no commercial licence, attribution required (bigvu.tv 2026 summary; ToS sec. 4).
- OpenAI TTS guide https://developers.openai.com/api/docs/guides/text-to-speech : usage policy
  requires clear disclosure to end users that the voice is AI-generated. gpt-4o-mini-tts ~ $0.015/min
  (costgoat Sep 2026). No SSML/phoneme input.
- Android formats https://developer.android.com/media/platform/supported-formats : Opus decoder
  Android 5.0+ (Ogg/WebM), encoder 10+; Vorbis all; AAC LC all.
- Playback plugins (pub.dev, read 2026-10-02): flutter_soloud 5.1.5 (2026-09-29; Ogg Opus/Vorbis,
  MP3, WAV, FLAC; minSdk 21; library manifest adds no permission); just_audio 0.10.6 (2026-06-29;
  media3 ExoPlayer 1.4.1 incl dash+hls; library manifest adds no permission); audioplayers 6.8.1
  (2026-06-27; android lib manifest empty).
- Piper espeak-ng front end errors found: "sprichst" -> [ʃprɪkst] (3 strings), "Mädchen" d not
  devoiced, "Ypsilon" -> [ˈʏpsiːlˌoːn]. machst/kochst fine. See espeak_scan.txt.
- Chatterbox Multilingual V3 (2026-06-10, MIT, 23 langs incl de, Perth watermark in every output),
  reference clip must match language (else accent transfer; cfg_weight=0 mitigates).
- Qwen3-TTS (Apache-2.0, Jan 2026): CustomVoice 9 speakers, none German-native; VoiceDesign 1.7B
  takes natural-language voice description.
- Reference clips (CC0) in refs/: kerstin_ref.wav (rhasspy/dataset-voice-kerstin), thorsten_ref.wav
  (Thorsten-Voice/TV-44kHz-Full via HF datasets-server).
human-commons: File:De-<L> Buchstabe.ogg by Jeuwre, CC BY-SA 4.0, Wikimedia Commons (read 2026-10-02); 20/30 letters exist
- SIZE (size_estimate/sizes.json, Piper thorsten-high, all 1,658 strings, trimmed, -18 LUFS):
  21.3 min raw per voice. opus16 2.81 MB, opus24 3.94 MB, opus32 5.07 MB, aac32 6.85 MB,
  aac48 9.32 MB, mp3_32 5.40 MB. => ~4 MB per voice per full set at Opus 24k.
- HUMAN (Wikidata P443 on German lexeme forms, query 2026-10-02): 33,973 forms with audio;
  covers 853/1036 single words/noun+article lemmas, 34/46 minimal-pair words (missing Hütte, Kahn,
  Koma, Komma, Leid, Leute, Teer, Ofen, offen, bitte, bitter, zählen), 0/30 letter names.
  Commons "De-X Buchstabe.ogg" (Jeuwre, CC BY-SA 4.0): 20/30 letters, no Ä Ö Ü ß N P Q T W Y.
- player_probe arm64 release APK: baseline 15,487,490; +flutter_soloud 5.1.5 19,487,750 (+4.00 MB); +just_audio 0.10.6 16,194,058 (+0.71 MB); +audioplayers 6.8.1 15,652,583 (+0.17 MB)
- PROXIES (eval/summary.json): generative models hallucinate on single letters (Chatterbox "E" ->
  "der Einfluss um Hardcard...", Qwen3 "E" -> 7.6 s babble) and Chatterbox prepends syllables
  ("an statt"). Qwen3 VD: nouns WER 0-0.13, sentences 0, slow 0, du sprichst correct.
  Piper thorsten-high: stable, but Hütte->[hat], Hüte->[hotə], Bücher->[biːɕ], sprichst->[k].
- Carrier test (render_qwen_carrier.py): "Der Buchstabe heißt A." -> Whisper confirms 18/20 in
  context, but Whisper word timestamps crop too early ("heißt" left in). "Hör genau hin. X." +
  silence-gap cut: clean for Hütte, Hüte, denn, Buch, Bücher; Whisper cannot certify isolated
  letters ("Äh." for [ɛː]). => letters + minimal pairs need human review.
- Qwen3 VoiceDesign re-samples the voice per call -> clips may differ in timbre; Qwen docs
  recommend "voice design then clone" (Base model + voice_clone_prompt). Not tested here.
