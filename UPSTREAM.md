# Upstream convergence

- Upstream: https://github.com/kenn-io/msgvault
- Downstream: https://github.com/X1pheR/msgvault
- Candidate comparison: v0.27.0, commit `830ce8f4f9966aeeca595b1164278579ebabf555`
- Production acceptance is separate; this register does not grant release approval.

The historical register is retained in Git at `52ddacd1ffc7a51dc99b370a59dc960865f0484c`. Stable IDs below identify retained logical patches, not all historical commits.

## Released or removed source differences

- MV-P08 (gRPC): merged #1220, issue #1218; v0.27.0 already uses gRPC 1.85.0 and no local Go module delta remains.
- MV-P09 (previous web pins): merged #1222, issue #1221; v0.27.0 already has the newer sanitizer and Vitest baseline. The new security delta is MV-P14, not a revival of the old patch.
- MV-P10 (docs dependency): merged #1265, issue #1264; v0.27.0 contains pymdown-extensions 12.3, no local lock delta.
- MV-P12 (PCRE2 runtime package): merged #1270, issue #1269; stable Dockerfile explicitly installs libpcre2-8-0. The broader runtime security refresh is MV-P16.
- MV-P13 (fixture hydration): #1277 was superseded by merged #1287, closing #1276. v0.27.0 fetches fixtures from official upstream; no local hydration delta remains.
- MV-P04: earlier browser-reference and portable capture source differences are absent from this stable candidate. This is not a claim that the required Linux/macOS visual acceptance has passed; that separate gate remains outstanding.

## Outstanding convergence

The observation importer (#884), terminal history/deletion and mirror writer (#2965) share draft PR #2966 because the native write schema and replay tests are interdependent. Its exact source tree 0a42b6a4 passed targeted store/Discord schema and observation regressions on SQLite and PostgreSQL; full upstream CI and CLI/API/MCP matrix remain unclaimed. MV-P06’s portable runner selection is linked to issue #2963 and draft PR #2964; the proposal preserves the upstream main-pinned workflow security boundary. The local candidate-specific dispatcher and downstream verifier remain downstream operational adaptations, not claimed as upstream-equivalent or removed. They intentionally remain blocking rather than being represented as approved divergence. MV-P15 is linked to issue #2961 and draft PR #2962. MV-P11 remains a draft and MV-P16 merged upstream; MV-P14 is linked to merged successor #2827 (replaces #2736 and closes #2735). Official main fc4f0287 resolves equal versions for Vitest and seven transitive pins and newer DOMPurify 3.5.1; js-yaml 4.3.1 respects orval’s exact build-tool pin instead of downstream 4.3.2. The local stable release retains its tested lockfile until exact successor audit and regression acceptance; this link is contribution provenance, not runtime equivalence. The distribution row points to the contribution-backed application patches; the canonical conformance checker and separate exact-source/runtime/release gates remain authoritative. No product divergence ADR is asserted.

## Machine-readable patch register

<!-- SDLC-UPSTREAM-REGISTER:1 -->
```json
{
  "schema_version": 1,
  "upstream": "kenn-io/msgvault",
  "baseline": "v0.27.0",
  "patches": [
    {
      "id": "MV-P01",
      "kind": "upstream",
      "scope": "Bounded local Discord observation ingestion, normal archive write admission and source-scoped read-only research commands",
      "local_commits": [
        "cade6dc",
        "c8f6f8cf"
      ],
      "checked_on": "2026-12-20",
      "issue": "https://github.com/kenn-io/msgvault/issues/884",
      "pr": "https://github.com/kenn-io/msgvault/pull/2966",
      "pr_state": "draft",
      "pr_head_sha": "01a3c288cfb5577ece9e60bae871ade707492868"
    },
    {
      "id": "MV-P02",
      "kind": "upstream",
      "scope": "Observed Discord history, terminal-delete content scrub, native timestamp migration and derived-index convergence",
      "local_commits": [
        "8a3dc67",
        "c8f6f8cf",
        "b409d827"
      ],
      "checked_on": "2026-12-20",
      "issue": "https://github.com/kenn-io/msgvault/issues/2965",
      "pr": "https://github.com/kenn-io/msgvault/pull/2966",
      "pr_state": "draft",
      "pr_head_sha": "01a3c288cfb5577ece9e60bae871ade707492868"
    },
    {
      "id": "MV-P03",
      "kind": "upstream",
      "scope": "Mirror provenance capture and persistence, distinct from the allowlisted read projection",
      "local_commits": [
        "16ef0bd",
        "c8f6f8cf"
      ],
      "checked_on": "2026-12-20",
      "issue": "https://github.com/kenn-io/msgvault/issues/2965",
      "pr": "https://github.com/kenn-io/msgvault/pull/2966",
      "pr_state": "draft",
      "pr_head_sha": "01a3c288cfb5577ece9e60bae871ade707492868"
    },
    {
      "id": "MV-P06",
      "kind": "upstream",
      "scope": "Candidate-local reusable CI, hosted runner portability and canonical downstream verifier adaptations",
      "local_commits": [
        "c8f6f8cf",
        "b409d827"
      ],
      "checked_on": "2026-12-20",
      "issue": "https://github.com/kenn-io/msgvault/issues/2963",
      "pr": "https://github.com/kenn-io/msgvault/pull/2964",
      "pr_state": "draft",
      "pr_head_sha": "5860b662bd239d811eacb60023f8589bf93997a7"
    },
    {
      "id": "MV-P11",
      "kind": "upstream",
      "scope": "Allowlisted optional source provenance in normal message detail HTTP, MCP and daemon/client paths",
      "local_commits": [
        "ee363a4",
        "c8f6f8cf"
      ],
      "checked_on": "2026-12-20",
      "issue": "https://github.com/kenn-io/msgvault/issues/1268",
      "pr": "https://github.com/kenn-io/msgvault/pull/1275",
      "pr_state": "draft",
      "pr_head_sha": "ee85061dc7755049d9f6bea1b9e78c336ecd5e62"
    },
    {
      "id": "MV-P14",
      "kind": "upstream",
      "scope": "Compatible pinned frontend security and build dependency refresh",
      "local_commits": [
        "11b81db0"
      ],
      "checked_on": "2026-12-20",
      "issue": "https://github.com/kenn-io/msgvault/issues/2735",
      "pr": "https://github.com/kenn-io/msgvault/pull/2827",
      "pr_state": "merged",
      "pr_head_sha": "991e8b46768c3205f1693ac3575b21ee9fc261b5"
    },
    {
      "id": "MV-P15",
      "kind": "upstream",
      "scope": "Bounded reusable architecture-scoped Go build caches and compiler resources",
      "local_commits": [
        "11b81db0"
      ],
      "checked_on": "2026-12-20",
      "issue": "https://github.com/kenn-io/msgvault/issues/2961",
      "pr": "https://github.com/kenn-io/msgvault/pull/2962",
      "pr_state": "draft",
      "pr_head_sha": "b0571a69143028a28cf779a22fe4971897bc1e4a"
    },
    {
      "id": "MV-P16",
      "kind": "upstream",
      "scope": "Refresh all available runtime Debian security updates without changing upstream ABI",
      "local_commits": [
        "6f4d7a09"
      ],
      "checked_on": "2026-12-20",
      "issue": "https://github.com/kenn-io/msgvault/issues/2737",
      "pr": "https://github.com/kenn-io/msgvault/pull/2738",
      "pr_state": "merged",
      "pr_head_sha": "aea416772b67679d55f8989279a52eb9df10361a"
    },
    {
      "id": "MV-P07",
      "kind": "distribution",
      "scope": "Temporary downstream release identity, source provenance and versioned image distribution only",
      "local_commits": [
        "51124c8",
        "c8f6f8cf"
      ],
      "checked_on": "2026-12-12",
      "temporary": true,
      "depends_on": [
        "MV-P01",
        "MV-P02",
        "MV-P03",
        "MV-P11",
        "MV-P14"
      ],
      "exit_when": "All retained application and dependency patches are included in a verified official release with accepted archive migration, runtime, consumer and rollback parity; then retire the downstream distribution."
    }
  ]
}
```
