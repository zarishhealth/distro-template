# Changelog

All notable changes to this repository are recorded here. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and versions follow
[Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added

- The repository skeleton: the layout in `CATALOGUE.md` §3.11 — `site.example.toml`,
  the seven profiles, `clinical-forms/` — the licence files and `scripts/check.sh`.
- `site.example.toml` keeps only fake values, and `scripts/check.sh` validates it
  against `api/json-schema/site-config.schema.json`, so the template cannot drift from
  the schema a site is configured with.

### Changed

- Validation moved from GitHub Actions workflows to `scripts/check.sh`: no workflow is
  committed, so a check runs on the machine that made the change.
