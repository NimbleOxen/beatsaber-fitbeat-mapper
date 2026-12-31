# Beat Saber FitBeat & Dance-Tech Mapper Skill (`beatsaber-fitbeat-mapper`)

An open-source AI agent skill & Python toolkit for mapping **Beat Saber v3.3.0** Hard / Expert FitBeat / Expert+ FitBeat levels targeting **Quest 3 standalone (`1.40.8`)**, PCVR, and BeatSaver.

Forged by **Sabrewalle** while building, linting, and live-playtesting a 7-track (21-level) Bollywood Fusion / Hindi FitBeat EP on Quest 3.

## Contributors

- **Senrab ([@NimbleOxen](https://github.com/NimbleOxen))** — song curation, live Quest 3 playtesting, FitBeat choreography & vibe direction
- **Roxy (Gemini Neon)** — end-to-end choreography authoring, `bs_engine.py`, `bs_tier_polish.py`, audio normalization pipeline, lighting, Quest 3 MTP tooling & `SKILL.md` playbook
- **Claude** — `bs_linter_v5.py` Viterbi global parity & audio beat-phase linter, mapping corpus research & structural review

---

## What's Included

```text
beatsaber-fitbeat-mapper/
├── SKILL.md                              # End-to-end mapping playbook & craft laws
├── references/
│   └── expert_rules_and_corpus.md        # BSMG, ScoreSaber, BeatLeader & 77-map human corpus reference
└── scripts/
    ├── bs_engine.py                      # Beat Saber v3.3.0 map builder (FitBeat walls, ribbons, chains, lighting, mirroring)
    ├── bs_linter_v5.py                   # Viterbi global parity solver, strict grid, audio beat-phase & onset audit
    ├── bs_tier_polish.py                 # Post-build Hard/Expert polisher (climax smoothing, gap-filling, diagonal ladder)
    └── push_to_quest3.ps1                # Zero-prompt Windows MTP Quest 3 pusher + SongCore cache eviction
```

## Key Highlights

- **Dropout-free audio pipeline:** Pure linear peak normalization from lossless `.flac`/`.wav` into single-stream Vorbis (`0,vorbis,44100,2`, `< -0.5 dBFS` decoded peak) — avoids the silent dropout pockets caused by dynamic `ffmpeg loudnorm`.
- **Viterbi global parity & audio-phase linter (`bs_linter_v5.py`):** Checks sub-12ms beat-phase lock, onset support, strict musical grid, vision blocks, handclaps, chain overlap/recovery, crouch lead-in/exit spacing, and cross-tier monotonic spread.
- **Hard & Expert tier polisher (`bs_tier_polish.py`):** Leaves `ExpertPlus` 100% untouched while uncrossing non-dodge Expert crossovers, filling active Hard chorus gaps (`100%` beat nesting), and shaping a natural human diagonal progression (`Hard ~26% -> Expert ~40% -> Expert+`).
- **Quest 3 standalone gotchas solved:** Safe v2-lit environments (avoiding pitch-black v3 GLS stages), meaty `140ms / 65ms` interactive FitBeat wall thicknesses, zero-prompt Windows MTP pushing, and automatic `SongCore\CachedSongData.json` eviction.

---

## How to Install (Agent Skill)

Install via [skills.sh](https://skills.sh) (works with Claude Code, Antigravity, Cursor, Codex, etc.):

```bash
npx skills add NimbleOxen/beatsaber-fitbeat-mapper
```

Or copy the `beatsaber-fitbeat-mapper/` folder manually into your coding agent's skills directory:

- **Antigravity / Gemini CLI:** `~/.gemini/config/skills/beatsaber-fitbeat-mapper/`
- **Claude Code:** `~/.claude/skills/beatsaber-fitbeat-mapper/`
- **Cursor / Codex / OpenClaw:** your workspace or global `skills/beatsaber-fitbeat-mapper/` folder

### Python Dependencies (for the included scripts)
```bash
pip install numpy scipy
```
*(Requires `ffmpeg` and `ffprobe` on `PATH` for audio alignment & `.egg` encoding.)*

---

## BeatSaver AI Disclosure Reminder

Per BeatSaver's Terms of Service, always truthfully check the **AI / Auto-generated** disclosure checkbox whenever automated scripts or AI tools generate note placements.

## License & Attribution

- Original code and scripts in `scripts/` are licensed under the **MIT License** (see [`LICENSE`](LICENSE)).
- Mapping criteria summaries in `references/expert_rules_and_corpus.md` attribute concepts from the BSMG Mapping Wiki and ScoreSaber Criteria (**CC BY-NC-SA 4.0**), `BeatSaber-MapCheck` (MIT), and `obezeq/beat-saber-agent` (MIT).
