# AGENTS.md

## Project overview

Technical Writing KB is an open-source knowledge base for technical writers learning Docs as Code. It is a static documentation site built with Zensical. Markdown files are the source content; Zensical builds them into the `site/` output directory. GitHub Actions builds and deploys the site to GitHub Pages.

Preserve the existing Zensical architecture and content organization. Prefer existing Markdown, theme, and extension features over adding dependencies or abstractions.

## Repository map

- `docs/` — documentation source, organized by topic:
  - `technical-writing/` — writing craft and related skills
  - `doc-stack/` — documentation technologies and infrastructure
  - `doc-lifecycle/` — documentation workflows and maintenance
  - `references/`, `industry-terms/`, `systems-thinking/` — reference and glossary content
  - `pages/` — site policy and about pages
  - `assets/`, `stylesheets/`, `javascripts/` — site assets and supporting code
- `zensical.toml` — site metadata, navigation, theme, and Markdown extensions. Update navigation when adding or moving pages.
- `styles/` and `.vale.ini` — Vale rules and configuration using Microsoft style rules.
- `check_links.ps1` — manual validator for relative links in Markdown files.
- `.github/workflows/docs.yml` — GitHub Pages build and deployment workflow.
- `site/`, `.cache/`, and `venv/` — generated or local directories; Git ignores them.

## Development and content conventions

- Keep documentation in the existing topic directories and use descriptive, lowercase, hyphenated filenames consistent with nearby pages.
- Treat `industry-terms/` and `systems-thinking/` pages as supporting subpages linked from pillar articles; they are intentionally not listed individually in `zensical.toml` navigation unless requested.
- Write content in Markdown and use the extensions already configured in `zensical.toml` when useful, including admonitions, tabs, task lists, Mermaid, and MathJax.
- Vale is available as an optional editorial aid. Its Microsoft rules are recommendations; the author may disregard alerts that do not fit the content.
- No repository-wide frontmatter schema or additional editorial guide was found. Do not assume one; follow the conventions of the relevant neighboring pages.
- When adding or moving a page, update the navigation in `zensical.toml` as appropriate and check references to the old path.
- Site-specific styling belongs in `docs/stylesheets/extra.css`; browser-side site support belongs in `docs/javascripts/`. Extend these existing files and patterns where appropriate.
- No separate component framework or documented responsive-design system was found. For future UI changes, extend the existing Zensical theme and check narrow layouts, contrast, and keyboard interaction.

## Build and validation

The README recommends Python 3.11 or newer and documents installing Zensical in a virtual environment:

```bash
python -m venv .venv
.venv\Scripts\activate
pip install zensical
zensical serve
```

On macOS or Linux, use `python3 -m venv .venv` and `source .venv/bin/activate` instead. The preview server is documented at `http://localhost:8000`.

Build the site with:

```bash
zensical build --clean
```

Run the manual relative-link check with PowerShell:

```powershell
.\check_links.ps1
```

The GitHub Actions workflow installs Zensical, runs `zensical build --clean`, and deploys the generated `site/` directory to GitHub Pages on pushes to `main` or `master`. No Vale command is documented in the README or deployment workflow.

## Git and change review

- Inspect `git status` before and after making changes. Preserve unrelated user changes.
- Keep changes focused on the requested work. Do not commit, deploy, or alter generated/local directories unless explicitly requested.
- Review diffs for unintended edits, especially to `zensical.toml`, navigation, and generated output.
- Use the repository's existing validation commands when relevant and report any checks that were not run.

## Working with Codex

- Inspect the relevant pages, configuration, and nearby implementations before editing. Follow existing structure and behavior unless asked to change them.
- Prefer the smallest complete change that fits the current architecture. Avoid new dependencies, duplicate configuration, and speculative conventions.
- For documentation changes, check links and navigation affected by the edit. For styling or site behavior changes, inspect the existing CSS or JavaScript first.
- Summarize what changed and the validation performed, including limitations or unresolved questions.
