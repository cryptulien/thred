# Thrēd — 90-second demo script

> Voice-over + screen capture. Target duration 90 seconds. Record on iPhone 16 Pro simulator at 1206×2622 (x3) with system dark appearance + DND on so the status bar stays clean.

## Timing budget

| Scene | Seconds | Cumulative |
|---|---|---|
| 1 — mount the problem | 12 | 0:12 |
| 2 — open the app, onboarding | 15 | 0:27 |
| 3 — load seed, network reveal | 18 | 0:45 |
| 4 — Claude interpretation | 15 | 1:00 |
| 5 — share flow + QR | 20 | 1:20 |
| 6 — close | 10 | 1:30 |

## Scene 1 — Mount the problem (0:00 → 0:12)

**Visual:** Three stats fade in on a paper-coloured card, one per line. No stock photos.

> *"Seventy percent of people who need mental-health care don't get it. Ninety percent of the apps they do download — abandoned within a month. In 2023 the FTC sanctioned Cerebral and BetterHelp for selling mental-health data to ad platforms."*

## Scene 2 — Open the app (0:12 → 0:27)

**Visual:** Screen recording of a first-launch onboarding. Skip fast — 4 seconds per page.

> *"Thrēd is an open-source iOS app. It asks you seven clinical questions once a day — drawn from PHQ-9, GAD-7, and the peer-reviewed EMA literature — for four weeks."*

## Scene 3 — Load the seed, network reveal (0:27 → 0:45)

**Visual:** Tap Settings → "Load 28-day demo seed" → tap Network tab. The canvas renders nodes and edges in a coral-hub layout. Pause on the rendered graph for 2 full seconds.

> *"After four weeks of check-ins, mlVAR runs on the device. A sparse lasso with BIC grid estimates your personal symptom network — the same method used in published psychopathology research, running right there, without a server."*

## Scene 4 — Claude interpretation (0:45 → 1:00)

**Visual:** Tap "Interpret this network". Loading indicator for 0.5s. Three sentences materialise in clinical register.

> *"Claude reads the adjacency matrix and writes a clinician-voice interpretation. No diagnosis language, no prescriptive advice. Here — mood is the central node; it's most strongly connected to sleep and rumination."*

## Scene 5 — Share flow + QR (1:00 → 1:20)

**Visual:** Settings → "Share with clinician". Pick "4 weeks" window. Tap "Build report". PDF preview renders in 1 second. QR code appears next to it. Cut to a desktop Safari window where a clinician-ready page decrypts the PDF by scanning the QR.

> *"One tap produces a signed PDF. The key is sealed with AES-256 and travels in the QR code itself — the encrypted blob and its key never touch the same wire. Clinician scans on their laptop; the report decrypts locally in-browser. No relay, no database, no paper trail."*

## Scene 6 — Close (1:20 → 1:30)

**Visual:** The tagline fills the screen on a paper background. Three lines.

> *"One app. Zero servers. Fully open source under AGPLv3. Built for the Claude Code Opus 4.7 world finals."*

## Screen-capture checklist

- [ ] iPhone 16 Pro simulator, 1206×2622 at @3x
- [ ] Dark appearance on (more legible on the judge's screen)
- [ ] Do Not Disturb on — clean status bar
- [ ] Disable "notch" capture — crop status bar and home indicator in post
- [ ] Record with `xcrun simctl io <UUID> recordVideo demo.mov` then trim
- [ ] Export at 1080p / 30fps / H.264 for submission compatibility

## Voice-over production notes

- **Tone**: Swiss-clinical, understated. Never hyped. Slight pause between clauses.
- **Pace**: ~155 wpm. The script above is tuned to hit that.
- **Background audio**: no music under voice; 2-second indigo-pulse sting on scene transitions, at -18 dB.
- **Caption track**: required. Same copy as above, SDH-style with speaker attribution absent (one speaker).

## Post-recording assembly

1. Concatenate the six scenes in DaVinci Resolve (free) or iMovie.
2. Add a 2-second Thrēd mark at 0:00 before Scene 1 (optional — budget allows).
3. Export 1080p, < 50 MB, with captions baked in.
4. Upload to the hackathon submission form.
