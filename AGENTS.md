# AGENTS.md — distro-template

**Scope:** this repository. The workspace rules are in
`/home/healthbgd/zarishhealth/GOVERNANCE.md`; where the two disagree, the stricter
rule wins. `CATALOGUE.md` §3.11 has the layout, `BLUEPRINT.md` §12 and §14 the rules.

## Verify

```sh
scripts/check.sh                # toml, schema, naming, reuse, gitleaks
scripts/check.sh toml schema    # only the named checks
```

## Cautions

- **This is a template.** A real site's `site.toml`, its keys and its device
  credentials are never added here, and never added to a site copy in a way that
  reaches Git.
- **A secret in this repository is a stop condition:** report the file and line (never
  the value) and wait.
- `site.example.toml` must keep only obviously fake values. The site id in it is a
  placeholder, not a real UUIDv7.
- A profile's `id` must equal its file name; `scripts/check.sh` enforces that.
- The `demo` profile is synthetic-only. Never point it at a real database and never
  give a demo site a real site id.
- Never create a `distro-*` repository: those are private and the maintainer creates
  them.
