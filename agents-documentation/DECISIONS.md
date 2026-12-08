# Decisions

Append-only. Newest at the bottom. To change a decision, add a new entry that
supersedes the old one, and note that in the old entry.

## D1: Work on branch `development` for onboarding (2026-12-04)

- **Decision:** onboarding work (agent documentation, then review, docs and
  tests) happens on the `development` branch.
- **Alternatives:** a dedicated agent branch per milestone.
- **Why:** decided by the human, 2026-12-04; the consultant checked the
  branch out before onboarding started.
- **Revisit if:** a milestone grows large enough to want its own branch.

## D2: JSON functions fix depth by default and gain -Depth (2026-12-07)

- **Decision:** both JSON functions stop truncating at depth 2 by default
  (a deep limit such as 100) and gain an optional `-Depth` parameter. Minor
  version bump.
- **Alternatives:** keep depth 2 as the default and make `-Depth` opt-in.
- **Why:** the human, 2026-12-07. Output changes only for JSON nested
  deeper than 2, and only from silently corrupted to correct, so no working
  caller can depend on the old output.
- **Revisit if:** a caller turns out to rely on the truncated form.
