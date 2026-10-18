# distro-template

A **GitHub template repository**. Each site copies it to make its own repository,
`distro-<iso-country>-<place>-<nn>`, and turns on one profile. `CATALOGUE.md` §3.11 has
the layout; `BLUEPRINT.md` §12 and §14 hold the rules the copying has to respect.

Site distribution repositories are always **private** and are created by the
maintainer, not by an agent.

## What a site does

1. Copy this repository to `distro-<cc>-<place>-<nn>`. The country code is ISO 3166-1
   alpha-2, lowercase: `distro-bd-coxs-bazar-01`.
2. Copy `site.example.toml` to `site.toml` and fill it in: a fresh UUIDv7 for
   `site_id`, the real name, one profile, the locale, and `api_origin` only when the
   site has a central tier.
3. Add the site's own clinical forms under `clinical-forms/` if the profile needs any
   that `content/` does not already define.
4. Install the secrets **at the site**, never here: the device key, the signing key and
   the database password are generated on the machine that uses them.

`site.toml` is gitignored. Only `site.example.toml`, with obviously fake values, is
committed.

## Profiles

| Profile | What it turns on |
| --- | --- |
| `national-his` | Every module, every role, reporting into the central tier |
| `primary-care` | Registration, the clinic, the dispensary, immunization, referral out |
| `hospital` | Primary care plus the laboratory bench and the administration console |
| `refugee-camp` | The camp clinic, the dispensary, community health workers, referral out |
| `community` | A community health worker's device: household visits and immunization rounds |
| `minimal` | One laptop, no uplink: the smallest useful site |
| `demo` | Every module, synthetic data from the `builder` generator only |

A profile holds no secret, no site id and no personal data. It names the modules
(directories under `app/ui/src/modules/`) and the roles (BLUEPRINT.md §12) a site of
that kind uses; the role-to-scope mapping itself lives in `content/roles/role-scopes.yaml`.

## Verify

```sh
scripts/check.sh                # toml, schema, naming, reuse, gitleaks
scripts/check.sh toml schema    # only the named checks
```

No workflow is committed. `toml` parses every TOML file and checks that a profile's
`id` matches its file name; `schema` validates `site.example.toml` against
`api/json-schema/site-config.schema.json`, which the site needs beside it. A tool that
is missing is reported as **skipped**, never as passing.

## Rules

- **No secrets, no password hashes, no device keys, no `local_sync_key`.** Not in
  `site.example.toml`, not in a profile, not in a form, not in an issue.
- **No real personal data.** The example site id is synthetic, and a `demo` site is
  synthetic by definition — never point a demo at a real database.
- **No invented hostnames.** The API host stays `{API_ORIGIN}` until decision `D-01`;
  permanent identifiers stay on `https://zarishhealth.github.io/...` until `D-09`.
- `site.toml` is never committed, in any branch, in any pull request.
