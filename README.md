<p>
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/LemcheNET-Ansible/.github/main/branding-kit/logos/svg/logo-horizontal-dark.svg">
    <img src="https://raw.githubusercontent.com/LemcheNET-Ansible/.github/main/branding-kit/logos/svg/logo-horizontal-light.svg" alt="Lemche.NET Ansible" height="84">
  </picture>
</p>

# lemchenet.system

Roles and plugins for basic Linux system configuration

## Install

```yaml
# requirements.yml
collections:
  - name: git+https://github.com/LemcheNET-Ansible/lemchenet.system.git
    type: git
    version: v0.1.0  # a release tag
```

```bash
ansible-galaxy collection install -r requirements.yml
```

## Content

| Role | What it does | Variables |
| :-- | :-- | :-- |
| `pip_install` | Installs `python3-pip` and `python3-dateutil` | None |
| `pip_uninstall` | Removes them, and every package that depends on them | None |
| `systemd_timesyncd_install` | Installs systemd-timesyncd and sets its time servers | `systemd_timesyncd_install_servers`, `systemd_timesyncd_install_fallback_servers` |

`ansible-doc -t role lemchenet.system.<role>` describes the variables.

```yaml
- hosts: all
  roles:
    - role: lemchenet.system.systemd_timesyncd_install
      vars:
        systemd_timesyncd_install_servers: [ntp.example.com]
```

## Status

Version 0.1.0 is the first release.

Tested on 27 December 2026: `make test` with ansible-core 2.22.1 and the oldest supported version,
2.20, and `make integration`, which applies each role in an Ubuntu 24.04 container and checks the
result.

Not tested: other Ubuntu versions, Debian, a real host, and whether systemd-timesyncd synchronises
the clock. It cannot run in a container, so the test checks its settings and that the role restarts
it.

## Licence

GPL-3.0-or-later. See [LICENSE](LICENSE).
