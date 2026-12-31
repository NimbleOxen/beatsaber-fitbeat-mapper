# Beat Saber FitBeat & Dance-Tech Mapper Skill (`beatsaber-fitbeat-mapper`)

An open-source AI agent skill and Python toolkit for building **Beat Saber v3.3.0** Hard, Expert FitBeat, and Expert+ FitBeat maps for **Quest 3 standalone (`1.40.8`)**, PCVR, and BeatSaver.

## Contributors

- **Senrab ([@NimbleOxen](https://github.com/NimbleOxen))** - song curation, live Quest 3 playtesting, FitBeat choreography & vibe direction
- **Roxy (Gemini Neon)** - end-to-end choreography authoring, `bs_engine.py`, `bs_tier_polish.py`, audio pipeline, lighting, Quest 3 MTP tooling & `SKILL.md` playbook
- **Claude** - `bs_linter_v5.py` Viterbi global parity & audio beat-phase linter, mapping literature synthesis & structural review

---

## Before vs. After: Why an Iterative Skill Beats Auto-Generators

![Nadiyon Paar Climax: Early V1 Draft vs Final Skill-Built Master](demo/nadiyon_paar_climax_v1_vs_final.gif)

*[Download full silent HD comparison clip (`demo/nadiyon_paar_climax_v1_vs_final.mp4`)](demo/nadiyon_paar_climax_v1_vs_final.mp4)*

Most Beat Saber players know the frustration of one-click auto-generators like Beat Sage. A single-pass audio-to-blocks model does not understand song structure, human wrists, or physical space: it spits out the same flat rhythm across verses and choruses, breaks hand parity, drops vision-blocking bombs in your face, and has no way to coordinate a body-lean FitBeat wall with your arm swing.

This skill takes a completely different approach. Instead of running an opaque black-box generator once, your AI coding agent **listens to the track, designs bespoke choreography per musical section, lints every swing against real biomechanical rules, and iterates from your actual headset feedback.**

Here is what changed on one real track (*Nadiyon Paar*, Expert+) between our earliest V1 attempt and the final master built with this playbook:

| Metric (`Nadiyon Paar` Expert+) | Early V1 Draft | Final Skill Master |
|---|---:|---:|
| **Linter v5 Hard Errors** | `242` (`99` parity resets, `94` off-grid, `30` handclaps, `16` hammer hits) | **`0`** |
| **Audio Beat-Phase Lock** | `-52.0 ms` late (off-beat) | **`+2.0 ms`** (dead-locked) |
| **Audio Onset Support** | `1.13x` (barely above random) | **`2.83x`** (locked to real hits) |
| **Distinct Block Shapes** | `36` | **`65`** |
| **Unique 4-Swing Variety** | `29%` (robotic looping) | **`74%`** (human map range) |
| **Chest-Mine Spam** | `66` bombs (`16` face-bomb vision blocks) | **`0`** spam |
| **Climax (`b=168..212`) Energy** | Flat (`12` arcs, `107` notes) | **Unmistakable #1 peak (`22` soaring ribbons, `131` notes)** |
| **Cross-Tier Beat Nesting** | `53%` Hard-in-Expert / `40%` Expert-in-E+ | **`100%` Hard <= Expert <= Expert+** |

---

## How This Skill Was Built (And Why It Works in Practice)

This wasn't written as theory. Every rule and script in this repo was forged while building, debugging, and live-playtesting a full **7-track (21-level) Bollywood Fusion / Hindi FitBeat EP** on Quest 3 standalone:

1. **Direct learning from real maps:** We dissected top community FitBeat and dance-tech maps (Scarladore FitBeats, Bellus v3.3, *Burning Sands*, *Livin' La Vida Loca*, *The Rebel Path*, *Amaranth*) alongside statistical benchmarks from the 77-map curated human corpus to learn how great mappers build flow, restraint, chorus mirroring, and iconic climax power moves.
2. **Indirect learning from mapping literature:** We distilled the BSMG mapping wiki, ScoreSaber/BeatLeader criteria, and `MapCheck` banned-pattern rules into a strict automated linter (`scripts/bs_linter_v5.py`) with a Viterbi global parity solver and audio onset verification.
3. **Listening directly to the music:** Early passes that leaned on RMS energy curves missed the real soul of songs (like an a-cappella clap-along or a single 10-second vocal climax). Having the agent listen directly to the track end-to-end let us map actual vocal phrasing, lyric gestures, and drop transitions.
4. **Multiple rounds of live Quest 3 playtesting:** Every awkward wrist hitch, flat climax, over-complex Expert crossover, empty Hard chorus gap, and paper-thin dodge wall discovered inside the headset was turned into either a permanent mapping rule or an automated pass (`scripts/bs_tier_polish.py`).
5. **Real hardware troubleshooting baked in:** Half of making great Quest 3 maps is avoiding obscure engine traps. This skill encodes the hard-won fixes we hit along the way:
   - **Silent/crashing audio on Quest 3:** Embedded album art muxes a video stream at index `0` and breaks Unity's Ogg loader (fixed with strict `-vn -map 0:a:0` encoding).
   - **Random 2-second volume dropouts:** Dynamic `ffmpeg loudnorm` carved `-10` to `-24 dB` silent pockets into dense mastered tracks (fixed by switching to pure 2-step linear peak normalization from lossless `.flac`/`.wav`).
   - **Pitch-black backgrounds:** Beat Saber v3 GLS environments (`Weave`, `Pyro`, `TheSecond`, `EDM`) render completely black under v2 `basicBeatmapEvents` (solved with a verified list of glowing v2 forward-facing stages).
   - **Stale Quest 3 song cache:** Pushing updated maps over USB MTP fails silently if `SongCore\CachedSongData.json` isn't cleared (automated inside `scripts/push_to_quest3.ps1`).
   - **Inverted difficulty ladders:** Naive downmapping often leaves Hard *more* diagonal than Expert+ and leaves awkward multi-second dead gaps during choruses (automated inside `scripts/bs_tier_polish.py` without touching your approved Expert+ chart).

---

## Who This Is For

- **VR players & fitness enthusiasts** who want playable, musical FitBeat maps for favorite songs that nobody has mapped yet, without spending 20 hours placing blocks by hand.
- **Mappers & tinkerers** who want an automated Viterbi parity/audio-phase linter, a Hard/Expert tier polisher, and a zero-prompt Quest 3 MTP pusher in one place.
- **AI agent builders** looking for a concrete example of turning iterative human feedback and domain literature into a genuinely useful `SKILL.md` workflow.

---

## What's Included

```text
beatsaber-fitbeat-mapper/
├── SKILL.md                              # End-to-end mapping playbook & craft laws
├── references/
│   └── expert_rules_and_corpus.md        # BSMG, ScoreSaber, BeatLeader & 77-map human corpus reference
├── scripts/
│   ├── bs_engine.py                      # Beat Saber v3.3.0 map builder (FitBeat walls, ribbons, chains, lighting, mirroring)
│   ├── bs_linter_v5.py                   # Viterbi global parity solver, strict grid, audio beat-phase & onset audit
│   ├── bs_tier_polish.py                 # Post-build Hard/Expert polisher (climax smoothing, gap-filling, diagonal ladder)
│   └── push_to_quest3.ps1                # Zero-prompt Windows MTP Quest 3 pusher + SongCore cache eviction
└── demo/
    ├── nadiyon_paar_climax_v1_vs_final.gif
    └── nadiyon_paar_climax_v1_vs_final.mp4
```

---

## How to Install

Install via [skills.sh](https://skills.sh) (works with Claude Code, Antigravity, Cursor, Codex, and other `SKILL.md`-compatible agents):

```bash
npx skills add NimbleOxen/beatsaber-fitbeat-mapper
```

Or clone/copy this folder into your agent's skills directory:

- **Antigravity / Gemini CLI:** `~/.gemini/config/skills/beatsaber-fitbeat-mapper/`
- **Claude Code:** `~/.claude/skills/beatsaber-fitbeat-mapper/`
- **Cursor / Codex / OpenClaw:** your workspace or global `skills/beatsaber-fitbeat-mapper/` folder

### Python Dependencies (for `scripts/`)
```bash
pip install numpy scipy
```
*(Requires `ffmpeg` and `ffprobe` on `PATH` for audio alignment and `.egg` encoding.)*

---

## BeatSaver AI Disclosure Reminder

Per BeatSaver's Terms of Service, always truthfully check the **AI / Auto-generated** disclosure box whenever AI or automated scripts place notes. AI-flagged maps still get normal unranked leaderboards and work cleanly through direct links and BeatSaver playlists.

## License & Attribution

- Original code and scripts in `scripts/` are licensed under the **MIT License** (see [`LICENSE`](LICENSE)).
- Mapping criteria summaries in [`references/expert_rules_and_corpus.md`](references/expert_rules_and_corpus.md) attribute concepts from the BSMG Mapping Wiki and ScoreSaber Criteria (**CC BY-NC-SA 4.0**), `BeatSaber-MapCheck` (MIT), and `obezeq/beat-saber-agent` (MIT).
