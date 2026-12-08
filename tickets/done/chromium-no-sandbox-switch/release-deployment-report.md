# Release Report: chrome-vnc 1.5.0 (autobyteus-739)

- Change: `186fbd6`, validated in autobyteus-739 (workspace ticket `tickets/done/computers-739/`).
- Authority: the founder, 2026-12-08, relayed by the Project Task Manager and the Solution Designer: "Of course publish
  immediately is there a doubt". His yes covers publishing the image. Shipping it with the `--no-sandbox` warning bar
  is the Solution Designer's decision; the founder has been told about the bar.
- Finalization: `main` fast-forwarded `f6fde98` → `186fbd6`; source-contract and build-wrapper checks passed.
- Before publishing: `evidence/delivery/D-01-prepublish-summary.txt` (all pass).
- Publish: `evidence/delivery/D-02-publish-summary.txt`, `D-02b-publish-manifest-lines.txt`.
- After publishing: `evidence/delivery/D-03-postpublish-summary.txt` (all pass), `D-04-published-index-inspect.txt`:
  rolling tags match their versions; one amd64 and one arm64 runtime manifest each.
- Digests and rollback baselines: `release-notes.md`.
- Guide: `RELEASE.md`. Deviations: None. The arm64 pre-publish builds came from the build cache; the published images
  are `--no-cache` builds and were checked again. Proposed guide fix: None.
