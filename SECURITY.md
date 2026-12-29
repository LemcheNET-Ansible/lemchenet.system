# Security policy

These roles and plugins run with administrator rights on other people's machines, so a flaw here
is treated as a supply-chain problem.

## Reporting a vulnerability

Report it privately through
[GitHub's private vulnerability reporting](https://github.com/LemcheNET-Ansible/lemchenet.system/security/advisories/new),
not in a public issue or pull request.

## Supported versions

Only the latest release gets fixes.

## Verifying a release

Releases come only from the `Release` workflow on `main`. `SHA256SUMS` in each release lists the
checksums. Releases after 0.3.1 also have signed build provenance, which shows that the file was
built by that workflow. Older ones have none, because the repository was private then:

```bash
gh release download <tag> --repo LemcheNET-Ansible/lemchenet.system --pattern '*.tar.gz'
gh attestation verify lemchenet-system-*.tar.gz --repo LemcheNET-Ansible/lemchenet.system
```

The provenance is also attached to the release, as `lemchenet-system-<version>.tar.gz.intoto.jsonl`.
To check against that file, add `--bundle` and its name to the second command.
