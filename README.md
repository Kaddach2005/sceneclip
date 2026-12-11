# SceneClip (MVP)

Arabic-first Flutter MVP for turning an Arabic script into scene cards and a mock timeline preview.

## What this v1 does
- Arabic UI by default (RTL) + Cairo font, with English toggle.
- Paste or import an Arabic `.txt` script.
- Auto-split into scenes by blank line.
- Edit / merge / split / reorder scenes.
- Each scene has: narration, caption, visual prompt.
- Timeline screen with mock **Generate** (progress + sample image). No real AI services.
- Local project library (scripts/scenes saved on device).
- Job state saved locally so it can resume after app close; local notification when mock job finishes.
- Settings includes a Huawei battery guide.

## Build (cloud, no local Android SDK)
GitHub Actions builds the debug APK:
- runs `flutter build apk --debug`
- uploads APK as workflow artifact
- publishes APK to a GitHub Release (direct browser download)

## Planned next (one at a time, after v1 works)
1. Arabic TTS with `edge-tts` + captions
2. AI images with Ken Burns motion
3. `ffmpeg` assembly on a free cloud backend (FastAPI on Hugging Face Spaces)
4. Optional AI video clips via LTX-Video or Wan

## Honest note
This project is **voice-over plus generated visuals**, not native audio or lip-sync like Veo 3.
