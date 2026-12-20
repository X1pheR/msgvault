# Downstream maintenance

## Identity and provenance

This repository is the X1pheR-maintained downstream of `kenn-io/msgvault`.

- Upstream repository: <https://github.com/kenn-io/msgvault>
- Candidate upstream baseline: `v0.27.0` (not released)
- Baseline commit: `830ce8f4f9966aeeca595b1164278579ebabf555`
- Downstream repository: <https://github.com/X1pheR/msgvault>
- First public downstream release: `v0.19.3-x1pher.3`
- Upstream convergence issue: <https://github.com/kenn-io/msgvault/issues/884>
- License: upstream MIT license retained unchanged

`upstream.json` is the machine-readable copy of this baseline. Upstream remains the product origin and primary source of general msgvault behavior. This downstream owns only the source-level delta and its regression evidence.

## Owned delta

The downstream source adds the bounded local Discord observation path already represented by the downstream tests:

- versioned JSONL `container`, complete `message`, and explicit `delete` observations;
- `source_type=discord_local` isolation while archived messages keep Discord message/content semantics;
- deterministic guild and account-scoped source binding with fail-closed mismatch checks;
- normal msgvault persistence, FTS, reply, attachment-metadata, tombstone, and export behavior rather than direct database side writes;
- explicit read-only MCP registration that omits stateful/export mutation tools;
- additive read-only message-detail projection of source conversation identity plus a deliberately sanitized public-mirror provenance subset, without exposing arbitrary provider metadata;
- daemon CLI admission for `import-discord-observations`, preserving one archive writer;
- transactional observed research history and explicit local read-only history retrieval;
- terminal local deletion provenance with atomic current/raw/prior-body scrub and stale replay prevention.

It does not add Discord credential acquisition, user-token/selfbot support, native history pagination, a local-observation sync cursor, an ingest daemon, a second archive or attachment-binary acquisition. External acquisition configuration and backup scheduling remain deployment-owned.

The local history command is `msgvault discord-message-history <source-identifier> <message-id>`. It reads only the local archive. Unchanged observations do not duplicate versions; explicit local deletes scrub current/raw/prior bodies and stale replay cannot resurrect them. Only observed versions are represented. Attachment metadata remains; binaries are not acquired by this path.

## Versioning

Downstream release tags use:

`v<upstream-version>-x1pher.<revision>`

Rules:

1. The upstream semantic version remains visible in every downstream release.
2. A downstream-only change on the same upstream base increments `<revision>`.
3. Moving to a new upstream release creates a new downstream version on that base after compatibility and regression acceptance.
4. Accepted release tags are immutable; never rewrite an accepted release to follow upstream.
5. The first public release is `v0.19.3-x1pher.3`; the `x1pher.N` suffix is the maintained downstream release identity.
6. `v0.19.3-x1pher.7` adds the additive read-only message provenance projection required by Discord-centred archive clients; it does not change archive write semantics or provider access.

The current candidate is `v0.27.0-x1pher.1`. Its local build defaults to `msgvault:0.27.0-x1pher.1-candidate` and performs no registry push. The downstream CI and Docker PR dispatchers call the exact candidate's local reusable workflows on GitHub-hosted runners. Upstream v0.27.0 Docker workflows perform build and smoke validation only; the historical downstream publication route is not inherited. The separately reviewed maintained publication workflow is manually dispatched on `maintained` with the exact accepted SHA and version. With `publish=false` it builds and security-scans both native architectures without registry writes. Publication requires the exact matching Git tag, both native scans with no HIGH or CRITICAL findings, and the protected `release` environment. It publishes only immutable version-specific images/manifests, never `latest`. Do not change package access or bypass a failing scan. The accepted production image remains pinned at `ghcr.io/x1pher/msgvault:0.19.3-x1pher.7`.

The fork schema namespace uses `1000000 + upstreamSchemaVersion * 100 + downstreamRevision`; for this base it is `1006301`. Native schema 64+ below the namespace is refused rather than silently interpreted by native epoch 63. Native binaries must not open downstream archives without an explicit conversion. The additive HTTP API contract uses `5.62.1001` on native `5.62.0`; it does not advertise native 5.63+ features. Migration, rollback, and future upstream convergence require explicit compatibility evidence.


## Local verification

Run the downstream acceptance entrypoint before a release or upstream-base change:

```bash
./scripts/verify-downstream.sh
```

The verifier checks formatting, vets the touched package surfaces, runs every downstream-owned SDD regression plus the modified daemon-admission regression with msgvault's required fts5 sqlite_vec build tags, builds the real CLI, and smoke-checks the downstream commands. The inherited upstream CI/release workflows remain responsible for the broader upstream test and packaging suites.

A release candidate must also build from this repository's upstream-owned `Dockerfile` and pass the packaged CLI smoke checks. Do not copy Docker build logic into a consumer repository.

## Upstream tracking

After the first release, use two remotes:

```text
origin   https://github.com/X1pheR/msgvault.git
upstream https://github.com/kenn-io/msgvault.git
```

Keep `main` as the exact upstream mirror and `maintained` as the protected downstream release base. Preserve both parent histories in upgrade merges. Do not maintain a generated patch as the source of truth.

For an upstream upgrade:

1. `git fetch upstream --tags`
2. Create a disposable upgrade branch/worktree from the accepted downstream `maintained`.
3. Merge the exact candidate stable upstream commit into the isolated downstream worktree without rewriting the accepted branch history.
4. Resolve only real source/layout conflicts; do not weaken tests to make the rebase pass.
5. Run `./scripts/verify-downstream.sh`.
6. Build and smoke-test the candidate image with the new downstream version.
7. Measure current upstream `main` separately when useful; compatibility with `main` is evidence, not a production pin.
8. Promote only after the new upstream base and downstream behavior are both accepted.

If upstream implements an equivalent seam, first characterize the upstream behavior against the downstream regression tests. Remove redundant downstream source only after equivalence is proven.

## Release flow

1. Accept the exact local source tree and downstream verifier.
2. At release transition, create the Git commit from that exact accepted tree and tag the accepted downstream version.
3. Publish only that accepted commit/tag to `X1pheR/msgvault`.
4. Require exact-head validation and a separately accepted publication workflow; current inherited workflows do not publish registry images.
5. Record the release commit and resolved image digest.
6. Change deployment configuration separately to consume the exact accepted versioned image.
7. Verify the live consumer before removing its previous rollback artifact.

No upstream pull request is created automatically. Issue `kenn-io/msgvault#884` remains the alignment/convergence route; any upstream PR is a separate maintainer-alignment decision.

## Lifecycle candidate security and recovery

The lifecycle candidate retains upstream v0.19.3 while updating the indirect golang.org/x/mod dependency to v0.40.0 after the source scanner reported CVE-2026-56864 and CVE-2026-56865 at v0.38.0. The Go module graph also advances x/tools to v0.49.0 and x/telemetry to the selected August 2026 revision. Regression and packaged-build gates must pass for the exact candidate. The optional inherited screenshot Dockerfile has an explicit, expiring non-production disposition in .trivyignore.yaml; production remains non-root.

The maintained verifier includes passive archive backup/recovery, schema/logical parity, observed history/tombstones and read-only restored queries. It uses no provider client. Production backup/recovery acceptance remains the deployment owner's responsibility and must not start acquisition during restore.

Packaged-runtime acceptance additionally identified inherited Go 1.26.5 standard-library and Debian PCRE2 fixes. The candidate build/verifier pins official Go 1.26.6 by manifest digest and explicitly installs the current Bookworm PCRE2 security package during runtime assembly. Image scanning and exact packaged acceptance must pass before publication.

The immutable v0.19.3-x1pher.4 release exposed a packaging mismatch: standalone release assets derive Go from go.mod, which still declared 1.26.5. The corrective release advances the module minimum to 1.26.6, keeping standalone assets, CI, the verifier and Docker packaging on the accepted patched toolchain. The earlier release/tag is not rewritten.

The corrective candidate aligns the module and Nix toolchains with the already accepted Go 1.26.6 runtime and refreshes the Nix vendor hash for the selected dependency graph. Documentation fixtures retain upstream authority, the locked commit and both content digests. The inherited low-memory regression accepts a legacy query that fits on a given platform only after exact row-count validation; the production streaming build still must produce all one million rows under 96MB.

Documentation evidence fetches the locked upstream fixture and generated assets explicitly and uses the maintained asset-branch hydration path. Browser reference images must match the retained downstream UI; normal runs retain their strict pixel tolerances.

Owned lifecycle tests follow the inherited local testify-helper lint policy. The inherited marked-CLI cancellation fixture now supplies the existing explicit test API key, so it exercises the trusted marked request policy rather than racing a five-millisecond deadline on an untrusted request. No production timeout or authorization policy is relaxed.

The upstream static screenshots postdate the retained v0.19.3 UI: even the original August 25 asset revision uses a different theme, icon and control layout than the August 9 source baseline. The fixture rows match, and the downstream has no changes to UI source or screenshot capture code. Reference replacement therefore requires an explicit `capture_reference` workflow dispatch, visual review of both platform captures, and publication to the downstream asset branch before a normal strict comparison run. Capture-only success is not screenshot acceptance. Upstream generated assets remain pinned to `dedad6fe03b2b6d533011e970921ab303a951c80`.

The reviewed downstream static reference is `6d0370369be1d4508f8b94fac3073113a0aa29e5` on `X1pheR/msgvault:docs-assets`. It retains the upstream non-browser assets and replaces all ten platform screenshots with visually reviewed captures from source `7d4830e01ad7855c86442010361e5f90b4bf5a12`. The workflow pins that exact reference and retains all default pixel tolerances. Capture uses the maintained Linux container and native macOS runner; fixture validation and functional smoke checks precede screenshots.

## Candidate dependency security

The frontend lockfile includes a DOMPurify update and narrowly pinned compatible transitive security fixes. All critical/high Bun audit findings are resolved. Two moderate advisories in TypeDoc's minimatch 10.x remain until the parent supports minimatch 11.0.8 or later; the documentation generator dependency is not shipped in the runtime image. Reassess the overrides at the next upstream sync.

The build-only Go caches are architecture-scoped and locked, with bounded compiler parallelism; no cache or toolchain is copied into the runtime image.

## v0.27.0-x1pher.1 production-scoped runtime security review

The exact native release workflow still scans the complete packaged artifact on
both architectures and refuses any unreviewed HIGH/CRITICAL finding. The
December 20 runtime-only comparison found no fixable package versions in the
current Bookworm or Trixie runtime. The two exact native build jobs of
[run 50680217382](https://github.com/X1pheR/msgvault/actions/runs/50680217382)
passed build/functional smoke but failed the unqualified severity gate.
The operator accepted migration-first scope, not a general waiver.

For this version only, until 2027-01-20 UTC, the exact policy in
scripts/review-runtime-security.py accepts the known unfixed Bookworm HIGH
package/version/advisory tuples under the existing production containment:
UID 1000, read-only filesystem, dropped capabilities, no-new-privileges,
no public listener, no arbitrary external command execution, no Codex or
people-sweep activation. The affected bubblewrap setup is not exercised;
dpkg source unpack, gzip LZH file processing, ACL path operations, infocmp
and Perl Archive::Tar are not part of the production service flow;
systemd-homed is not shipped. Wget is only the fixed local health endpoint,
not a user-controlled remote URL or downloaded filename. Do not treat this
as acceptance for a different deployment or enabling any affected feature.
Debian tracker entries for the exact CVEs in the policy identify the affected
operations. Review any change in exposure or package fixes immediately.

CVE-2023-45853 applies specifically to MiniZip, not the zlib core.
The gate additionally proves the exact image does not ship MiniZip files or
executable and its libz does not export the affected MiniZip symbols before
accepting that single critical scanner false attribution.
See https://security-tracker.debian.org/tracker/CVE-2023-45853.
No applicable CRITICAL is accepted, even if the package is listed as HIGH
elsewhere. Any new finding, changed package version, available fix, non-Debian
finding, missing evidence, unsupported release version or expiry fails closed.
Both exact native artifacts must pass this same review before any release
tag/publish, and deployment must independently verify these containment
preconditions. This is temporary risk acceptance, not remediation.
