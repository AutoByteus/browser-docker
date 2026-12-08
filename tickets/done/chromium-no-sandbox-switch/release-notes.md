# Release Notes

- Release version: `1.5.0` / `1.5.0-zh`
- Rolling tags: `latest` / `zh`
- Platforms: `linux/amd64`, `linux/arm64`
- Publication status: `Published` 2026-12-08 on the founder's word (autobyteus-739), from `main` @ `186fbd6` (`./build-multi-arch.sh [--variant zh] --push --no-cache`). Checked before the push (local builds) and after it (published child digests): image, running-container and restart-recovery checks, both variants, both architectures, all pass; plus a running-container check with `CHROMIUM_NO_SANDBOX=1` and no extra container privilege.

| Tags | Index digest | linux/amd64 | linux/arm64 |
| --- | --- | --- | --- |
| `1.5.0`, `latest` | `sha256:665ba198007c7d93d33e2ba61918413f7abf10a611bfcb78aef0a96b7ee66247` | `sha256:06d9bb0a69be1d7a6bbdc0b74c04d4909ec5c19c1324cd0849b56613e8cfee60` | `sha256:2151a6e78ea88bc55c95d04f83f969eba2e02a64c8fce7eb9c65b656ef86c58e` |
| `1.5.0-zh`, `zh` | `sha256:4cc0144fb34687a3ac4760f037886628efbdc75114a1f45bf2246dcb2233f39f` | `sha256:acda33f66f0356179ee66aa4fab13c0883332648dadb674e90d5330fa8bb9b55` | `sha256:10c3aa0beb6a5c3d0b55cf964a278e10bf73af44a6205d433a5050b33c22cdbf` |

- Downstream: the AutoByteus server's base pins (`system-level.json`, `Dockerfile.monorepo`, level 3) point at these index digests (autobyteus-739). No AutoByteus product release yet.
- Rollback baselines: `1.4.2` / `latest` index `sha256:86b7891d3d1d74e1b3bd42c44df9729d56343127b6f745f1f3fda8d6a6e6a50b`; `1.4.2-zh` / `zh` index `sha256:c381f2e82fc0f0da9a74367e1c4e5029e195c90016e0dd187f9269768dd68783`.

## Changed

- `CHROMIUM_NO_SANDBOX=1` starts Chromium with `--no-sandbox`, for a container that cannot give Chromium its own sandbox. It replaces the check of `AUTOBYTEUS_NODE_PROFILE=mobile-safe`, which is gone. A container that sets neither behaves as before.

## Known

- With the switch on, Chromium shows its warning bar "You are using an unsupported command-line flag: --no-sandbox". Left for a later version (autobyteus-739 FU-739-07).
