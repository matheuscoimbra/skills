# didactic-infographic

A Claude Code skill that builds dense, didactic, multi-panel technical infographics in a dark "engineering blueprint" style and renders them to a high-resolution PNG.

The output is the opposite of minimal-text poster art: numbered panels, glowing icons, colored headings, explanatory prose, and syntax-highlighted code blocks, closed by a bold tagline — meant to actually *teach* the concept, not just decorate it.

---

## What it does

When triggered, the skill:

1. Copies [`assets/template.html`](assets/template.html) (a proven 1840×1060 landscape layout, ~five panels) to a working file.
2. Replaces the title, panels, code blocks, and tagline with the user's topic.
3. Renders to PNG with [`scripts/render.sh`](scripts/render.sh) (headless Chrome at 2× scale).
4. Reads the PNG back and inspects it for clipped code, overflow, or empty panels — re-editing and re-rendering until clean.
5. Saves the final PNG and presents it.

Everything is a single self-contained HTML file, which gives precise control over dense layouts and crisp typography that hand-drawn SVG or image generators can't match.

---

## Requirements

- [Claude Code](https://docs.claude.com/en/docs/claude-code)
- A Chrome/Chromium binary on `PATH` (`google-chrome`, `chromium`, …) for headless rendering

---

## Usage

Ask, for example:

- *"make an infographic explaining this hook"*
- *"turn this architecture into a visual I can post on LinkedIn"*
- *"explain this workflow as a graphic"*

---

## License

MIT
