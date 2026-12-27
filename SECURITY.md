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
checksums. Releases made while the repository is public also have a build provenance attestation:

```bash
gh release download <tag> --repo LemcheNET-Ansible/lemchenet.system --pattern '*.tar.gz'
gh attestation verify lemchenet-system-*.tar.gz --repo LemcheNET-Ansible/lemchenet.system
```
