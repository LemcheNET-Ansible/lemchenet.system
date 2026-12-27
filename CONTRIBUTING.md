# Contributing to lemchenet.system

Security problems are not issues. Report them as described in [SECURITY.md](SECURITY.md).

## Set up

You need Git, GNU Make and Python 3.13 or later. `make setup` installs the rest, pinned and checked
by hash, in `.work/`. Set `WORK=/some/folder` in the environment to put it elsewhere.

Sign your commits, and sign them off with `git commit -s`
([Developer Certificate of Origin](https://developercertificate.org/)).

## Make the change

- A role needs `meta/argument_specs.yml` with every variable, and variables that start with the
  role's name.
- A module or filter needs `DOCUMENTATION`, `EXAMPLES` and `RETURN`, and a unit test.
- Secrets are variables that the caller sets. A role never fetches them, and a task that handles
  one has `no_log: true`.
- A collection this one needs goes in `dependencies` in `galaxy.yml` and, for the tests, in
  `requirements/collections.yml`.
- Test a role in `tests/integration/targets/role_<name>/` and a module in
  `tests/integration/targets/<name>/`: a `tasks/main.yml` that applies it and checks the result, and
  a file `aliases` with the line `context/target`. A target with the same name as a role would run
  the role instead of the test.
- Add a changelog fragment, `changelogs/fragments/<topic>.yml`:

  ```yaml
  bugfixes:
    - example role - restart the service when its configuration changes.
  ```

- Update the Status section of `README.md` with what you tested. Never claim a test you did not run.

## Check it

```bash
make -j4 test     # lint, sanity, unit tests, build and install
make integration  # integration tests, in Docker or Podman
```

`make test REQUIREMENTS=minimum` repeats it with the oldest supported ansible-core.

| Check | What it runs |
| :-- | :-- |
| `dco` | every commit has a `Signed-off-by:` line |
| `test (current)`, `test (minimum)` | `make test` with the newest and the oldest supported ansible-core |
| `integration` | `make integration` |
| `dependency-review`, CodeQL | only when the repository is public |

## Release (maintainer)

1. On a branch, set `version` in `galaxy.yml` ([semantic versioning](https://semver.org/)).
2. Run `make changelog`. It turns the fragments into `CHANGELOG.rst`.
3. Run `make release-check` and open a pull request.

When it reaches `main`, the `Release` workflow creates the release `v<version>`. If the repository
is public and its variable `GALAXY_PUBLISH` is `true`, the workflow also publishes to Ansible Galaxy.
A version on Galaxy cannot be replaced.

## Update the Python requirements

Edit `requirements/*.in`, then:

```bash
for r in current minimum; do uv pip compile --universal --generate-hashes --python-version 3.13 requirements/$r.in -o requirements/$r.txt; done
```
