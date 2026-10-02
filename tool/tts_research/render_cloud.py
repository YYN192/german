"""Render the test set with cloud neural TTS for the blind listening test.
Keys come ONLY from environment variables; nothing is written to disk but
the WAV files. Every provider whose variables are missing is skipped.

  GOOGLE_TTS_API_KEY                         Google Cloud TTS (Chirp 3 HD)
  AZURE_SPEECH_KEY + AZURE_SPEECH_REGION     Azure AI Speech
  AWS_ACCESS_KEY_ID + AWS_SECRET_ACCESS_KEY  Amazon Polly (needs `boto3`;
     + AWS_REGION (e.g. eu-central-1)        see bottom of file)

Letters (kind == "letter") are rendered twice: plain text and with an SSML
<phoneme alphabet="ipa"> hint from testset.json, as "<option>-ph" for the
letter ids only, to show whether hints fix isolated letters.

Usage (repo root), e.g. Google only:
  GOOGLE_TTS_API_KEY=... build/tts_research/venv_eval/bin/python \
      build/tts_research/render_cloud.py
Cost: the test set is 42 items, ~650 characters per voice, inside every
free tier (Google Chirp 3 HD 1M chars/month free).
"""
import base64
import json
import os
import sys
import urllib.request
from pathlib import Path
from xml.sax.saxutils import escape

ROOT = Path(__file__).resolve().parent
OUT = ROOT / "renders"


def ssml_body(it: dict, hint: bool) -> str:
    text = escape(it["text"])
    if hint and it.get("ipa"):
        text = f'<phoneme alphabet="ipa" ph="{escape(it["ipa"])}">{text}</phoneme>'
    return text


def post(url: str, data: bytes, headers: dict) -> bytes:
    req = urllib.request.Request(url, data=data, headers=headers, method="POST")
    with urllib.request.urlopen(req, timeout=60) as r:
        return r.read()


# ---------- Google Cloud TTS (REST, API key) ----------
GOOGLE_VOICES = {
    "google-chirp3hd-kore": "de-DE-Chirp3-HD-Kore",       # female
    "google-chirp3hd-charon": "de-DE-Chirp3-HD-Charon",   # male
    "google-chirp3hd-aoede": "de-DE-Chirp3-HD-Aoede",     # female
    "google-chirp3hd-puck": "de-DE-Chirp3-HD-Puck",       # male
}


def google(item: dict, voice: str, hint: bool) -> bytes:
    key = os.environ["GOOGLE_TTS_API_KEY"]
    body = {
        "input": {"ssml": f"<speak>{ssml_body(item, hint)}</speak>"},
        "voice": {"languageCode": "de-DE", "name": voice},
        "audioConfig": {
            "audioEncoding": "LINEAR16", "sampleRateHertz": 24000,
            "speakingRate": 0.75 if item.get("slow") else 1.0,
        },
    }
    r = post(
        f"https://texttospeech.googleapis.com/v1/text:synthesize?key={key}",
        json.dumps(body).encode(), {"Content-Type": "application/json"},
    )
    return base64.b64decode(json.loads(r)["audioContent"])


# ---------- Azure AI Speech (REST, key + region) ----------
AZURE_VOICES = {
    "azure-seraphina-ml": "de-DE-SeraphinaMultilingualNeural",  # female
    "azure-florian-ml": "de-DE-FlorianMultilingualNeural",      # male
    "azure-katja": "de-DE-KatjaNeural",                         # female
    "azure-conrad": "de-DE-ConradNeural",                       # male
}


def azure(item: dict, voice: str, hint: bool) -> bytes:
    key, region = os.environ["AZURE_SPEECH_KEY"], os.environ["AZURE_SPEECH_REGION"]
    inner = ssml_body(item, hint)
    if item.get("slow"):
        inner = f'<prosody rate="-25%">{inner}</prosody>'
    ssml = (
        '<speak version="1.0" xmlns="http://www.w3.org/2001/10/synthesis" xml:lang="de-DE">'
        f'<voice name="{voice}"><lang xml:lang="de-DE">{inner}</lang></voice></speak>'
    )
    return post(
        f"https://{region}.tts.speech.microsoft.com/cognitiveservices/v1",
        ssml.encode(),
        {
            "Ocp-Apim-Subscription-Key": key,
            "Content-Type": "application/ssml+xml",
            "X-Microsoft-OutputFormat": "riff-24khz-16bit-mono-pcm",
            "User-Agent": "stufe-tts-research",
        },
    )


# ---------- Amazon Polly (boto3) ----------
POLLY_VOICES = {"polly-vicki-neural": "Vicki", "polly-daniel-neural": "Daniel"}


def polly(item: dict, voice: str, hint: bool) -> bytes:
    import io
    import wave

    import boto3

    inner = ssml_body(item, hint)
    if item.get("slow"):
        inner = f'<prosody rate="80%">{inner}</prosody>'
    pcm = boto3.client("polly").synthesize_speech(
        Engine="neural", VoiceId=voice, LanguageCode="de-DE", TextType="ssml",
        Text=f"<speak>{inner}</speak>", OutputFormat="pcm", SampleRate="16000",
    )["AudioStream"].read()
    buf = io.BytesIO()
    with wave.open(buf, "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(16000)
        w.writeframes(pcm)
    return buf.getvalue()


PROVIDERS = [
    ("GOOGLE_TTS_API_KEY", GOOGLE_VOICES, google),
    ("AZURE_SPEECH_KEY", AZURE_VOICES, azure),
    ("AWS_ACCESS_KEY_ID", POLLY_VOICES, polly),
]


def main() -> None:
    items = json.loads((ROOT / "testset.json").read_text())
    for env, voices, fn in PROVIDERS:
        if not os.environ.get(env):
            print(f"skip {fn.__name__}: {env} not set")
            continue
        for opt, voice in voices.items():
            if sys.argv[1:] and opt not in sys.argv[1:]:
                continue
            for suffix, hint, subset in (("", False, items),
                                         ("-ph", True, [i for i in items if i["kind"] == "letter"])):
                d = OUT / f"{opt}{suffix}"
                d.mkdir(parents=True, exist_ok=True)
                for it in subset:
                    (d / f"{it['id']}.wav").write_bytes(fn(it, voice, hint))
            print(f"{opt}: done")


if __name__ == "__main__":
    main()
