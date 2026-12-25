# Plan 002: Make the release workflow build the code of the release tag

> **Executor instructions**: Follow step by step; run each verification. On a
> STOP condition, stop and report. Update `plans/README.md` when done.
>
> **Drift check (run first)**: `git diff --stat 9eb536a..HEAD -- .github/workflows/release.yml`

## Status

- **Priority**: P1
- **Effort**: S
- **Risk**: LOW
- **Depends on**: plans/001-release-signing-key.md (both edit the same file; do 001 first to avoid merge conflicts)
- **Category**: bug / dx
- **Planned at**: commit `9eb536a`, 2026-12-25

## Why this matters

The workflow uploads files to the release named by `TAG`, but both jobs check
out the **default branch head**, not the tag. When it is run manually for an
older tag (e.g. `v1.1.0`) after newer commits landed on `main`, the release gets
binaries of newer code under an old version label. This already happened once
on 2026-12-25 (v1.1.0 tag at `b3e44fc`, binaries built from later `main`).

## Current state

`.github/workflows/release.yml`:

```yaml
env:
  TAG: ${{ github.event.inputs.tag || github.event.release.tag_name }}
  FLUTTER_VERSION: 3.50.3

jobs:
  android:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
  ...
  windows:
    runs-on: windows-latest
    steps:
      - uses: actions/checkout@v4
```

(Both `checkout` steps have no `with: ref:`.)

## Commands you will need

| Purpose | Command | Expected |
|---|---|---|
| YAML sanity | `node -e "require('fs').readFileSync('.github/workflows/release.yml','utf8')"` | exit 0 |
| Count refs | `Select-String -Path .github\workflows\release.yml -Pattern "ref: \$\{\{ env.TAG \}\}"` | 2 matches |

## Scope

**In scope**: `.github/workflows/release.yml`
**Out of scope**: build/test steps, signing steps from plan 001, any Dart code.

## Git workflow

- Branch: `advisor/002-release-ref`; commit `ci: build release assets from the tag`.
- Do NOT push unless told.

## Steps

### Step 1: Check out the tag in both jobs

Replace each `- uses: actions/checkout@v4` with:

```yaml
      - uses: actions/checkout@v4
        with:
          ref: ${{ env.TAG }}
```

**Verify**: the "Count refs" command → 2 matches.

### Step 2: Fail fast when the tag does not exist

Add as the first step of **each** job (before checkout):

```yaml
      - name: Check tag exists
        run: gh release view "$TAG" --repo "$GITHUB_REPOSITORY" > /dev/null
        shell: bash
        env:
          GH_TOKEN: ${{ github.token }}
```

**Verify**: `Select-String -Path .github\workflows\release.yml -Pattern "Check tag exists"` → 2 matches.

### Step 3: Version guard (Android job)

After checkout in the `android` job, add:

```yaml
      - name: Pubspec version matches tag
        shell: bash
        run: |
          V=$(grep '^version:' pubspec.yaml | sed 's/version: *//; s/+.*//')
          [ "v$V" = "$TAG" ] || { echo "pubspec $V != $TAG"; exit 1; }
```

**Verify**: `Select-String -Path .github\workflows\release.yml -Pattern "Pubspec version matches tag"` → 1 match.

## Test plan

Workflow-only change. After the operator pushes: run
`gh workflow run release-assets -f tag=<existing tag>` and confirm in the run log
that the checkout step prints `HEAD is now at <tag SHA>`.

## Done criteria

- [ ] 2 × `ref: ${{ env.TAG }}`, 2 × `Check tag exists`, 1 × version guard in `release.yml`
- [ ] `git status --porcelain` shows only `.github/workflows/release.yml` (and `plans/README.md`)
- [ ] `plans/README.md` row 002 updated

## STOP conditions

- `release.yml` no longer has the `android`/`windows` jobs shown above.
- Old tags (`v1.0.0`, `v1.1.0`) do not contain `.github/workflows/release.yml` → that is expected; do NOT re-tag them. Just report that re-running for old tags will fail the version guard (v1.1.0 tag has `version: 1.0.0+1`).

## Maintenance notes

- Release process from now on: bump `version:` in `pubspec.yaml` → commit → `gh release create vX.Y.Z --target main` → workflow attaches files.
- The `release: published` trigger checks out the tag automatically once Step 1 lands.
