# Credits & Attribution

This bundle was assembled by **[@elhajahmadj](https://github.com/elhajahmadj)** by genericizing a set of
Claude Code skills used on an internal full-stack project, removing all project-specific content so they
work for any new project. It uses the [Claude Code](https://docs.claude.com/en/docs/claude-code) skill
format (Anthropic).

Most skills here are **first-party** — written for the original project and relicensed under this repo's
MIT license. A few are **third-party** components redistributed under their own permissive licenses, with
notices preserved. If you are the author of any skill listed here and want attribution corrected or a
component removed, please open an issue.

## Third-party components

| Skill | Origin | License | Notes |
|-------|--------|---------|-------|
| `design-system` | **claudekit** | MIT | Token-architecture + slide-generation skill. Redistributed unmodified under MIT (license declared in its `SKILL.md` frontmatter; see `skills/design-system/LICENSE`). |
| `VibeSec-Skill` | **VibeSec** | Apache-2.0 | Security-first secure-coding + audit skill. Redistributed with its original `LICENSE` and `README.md`; **modified** (genericized — project-specific references removed) as permitted under Apache-2.0 §4. See `skills/VibeSec-Skill/`. |
| `apple-design` | **[Peilin Wu (dickwu)](https://github.com/dickwu/apple-design-skill)** | MIT | Cross-platform UI/UX design reviewer based on Apple HIG. Redistributed under MIT (© 2026 Peilin Wu); see `skills/apple-design/LICENSE`. |

> Portions of the broader Claude Code skill ecosystem (e.g. the **ECC** marketplace by Affaan Mustafa, MIT)
> inspired or supplied some components in the source environment. `design-system` reached this project via
> that ecosystem. ECC's MIT terms permit redistribution with attribution.

## First-party skills (© 2026 @elhajahmadj, MIT)

The conductor and the project-specific workflow skills were authored for the original project and are
original work in this repo:

`sdlc-skill` · `project-scaffold` · `planning-skill` · `requirements` · `backend-dotnet-development` ·
`frontend-development` · `mobile-dev` · `ui-ux-skill` · `mobile-ui-ux` · `backend-unit-tests` ·
`frontend-unit-tests` · `api-testing` · `functional-testing` · `project-handoff` · `code-review-skill` ·
`priorityFeatures` · `performance-testing` · `docs-skill` · `review-loop` · `collaborate`

…and the subagents `code-reviewer` · `security-reviewer` · `work-splitter`.

## A note on provenance

These skills were extracted from a working environment that mixed first-party and community skills. Each
third-party component is credited above with its license and source, and its original notice is preserved
alongside it. Before relying on this bundle commercially, verify the licenses of the third-party
components for your use case. Corrections are welcome via issues/PRs.
