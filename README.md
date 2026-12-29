<p>
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/LemcheNET-Ansible/.github/main/branding-kit/logos/svg/logo-horizontal-dark.svg">
    <img src="https://raw.githubusercontent.com/LemcheNET-Ansible/.github/main/branding-kit/logos/svg/logo-horizontal-light.svg" alt="Lemche.NET Ansible" height="84">
  </picture>
</p>

# lemchenet.system

Roles and plugins for basic Linux system configuration

## Install

It is not on Ansible Galaxy yet. Put it in `requirements.yml`. It needs no other collection, so nothing
has to come from Galaxy:

```yaml
collections:
  - name: https://github.com/LemcheNET-Ansible/lemchenet.system.git
    type: git
    version: v0.3.1  # a release tag
```

```bash
ansible-galaxy collection install -r requirements.yml
```

It needs ansible-core 2.20 or later. The roles are made for Ubuntu 24.04; Status says what else was tried.

## Content

| Role | What it does | Variables |
| :-- | :-- | :-- |
| `ansible_local_user_get` | Gets the user who runs Ansible on the control node, as the facts `ansible_local_user_get_uid`, `_name`, `_gid`, `_group` and `_groups` | None |
| `apt_custom_repositories_install` | Installs the packages needed to add APT repositories | None |
| `apt_custom_repositories_uninstall` | Removes `apt-transport-https` and `ca-certificates`, and every package that depends on them | None |
| `cockpit_install` | Installs Cockpit, with your own certificate if you have one | `cockpit_install_packages`, `cockpit_install_certificate`, `cockpit_install_certificate_key` |
| `exim_install` | Installs Exim, for mail on the host itself, through a smarthost, or for a domain | `exim_install_type`, `exim_install_smarthost`, `exim_install_domains`, `exim_install_mailname`, `exim_install_aliases`, `exim_install_certificate`, `exim_install_certificate_key` |
| `firewalld_configure` | Assigns interfaces and networks to zones of firewalld, and allows services and ports | `firewalld_configure_zones` |
| `firewalld_install` | Installs firewalld, starts it and enables it at boot | None |
| `linux_certificates_install` | Installs CA certificates, and certificates with their private keys | `linux_certificates_install_ca_certificates`, `linux_certificates_install_certificates` |
| `linux_configure` | Installs basic packages, and sets the editor, keyboard, time zone and kernel settings if you ask for it | `linux_configure_packages`, `linux_configure_extra_packages`, `linux_configure_undesired_packages`, `linux_configure_editor`, `linux_configure_keyboard_layout`, `linux_configure_timezone`, `linux_configure_sysctl` |
| `linux_monitoring_install` | Installs monitoring tools such as sysstat and nmon | `linux_monitoring_install_packages` |
| `linux_package_management_configure` | Sets the APT package sources and automatic upgrades | `linux_package_management_configure_region`, `linux_package_management_configure_unattended_upgrades` |
| `linux_packages_upgrade` | Upgrades every package, and reboots the host if an upgrade needs it | `linux_packages_upgrade_reboot` |
| `linux_shell_configure` | Sets a coloured prompt and aliases for Bash | None |
| `linux_users_create` | Creates users with an SSH key and sudo | `linux_users_create_users` |
| `net_snmp_install` | Installs the SNMP agent with one read-only community | `net_snmp_install_community` (required), `net_snmp_install_address`, `net_snmp_install_client`, `net_snmp_install_location`, `net_snmp_install_contact`, `net_snmp_install_name`, `net_snmp_install_view`, `net_snmp_install_packages` |
| `ntpsec_install` | Installs `ntpdate` from NTPsec and sets the clock once | `ntpsec_install_server` |
| `password_reset` | Changes a password over SSH, also when it has expired | `password_reset_user`, `password_reset_old_password`, `password_reset_new_password` (all required), `password_reset_forget_host_key` |
| `pip_install` | Installs `python3-pip` and `python3-dateutil` | None |
| `pip_uninstall` | Removes them, and every package that depends on them | None |
| `proxy_client_install` | Sets the proxy for login shells and APT | `proxy_client_install_http`, `proxy_client_install_https`, `proxy_client_install_ftp`, `proxy_client_install_exceptions` |
| `proxy_client_uninstall` | Removes those settings | None |
| `rsyslog_install` | Installs rsyslog, and sends logs to another host or receives them | `rsyslog_install_server`, `rsyslog_install_server_port`, `rsyslog_install_queue_size`, `rsyslog_install_port`, `rsyslog_install_receive`, `rsyslog_install_split_logs` |
| `systemd_resolved_disable` | Replaces systemd-resolved with fixed DNS servers | `systemd_resolved_disable_servers` (required), `systemd_resolved_disable_search` |
| `systemd_resolved_enable` | Uses systemd-resolved for DNS | None |
| `systemd_timesyncd_install` | Installs systemd-timesyncd and sets its time servers | `systemd_timesyncd_install_servers`, `systemd_timesyncd_install_fallback_servers` |
| `user_rename` | Renames a user, also while it is logged in | `user_rename_from`, `user_rename_to` (both required) |

`ansible-doc -t role lemchenet.system.<role>` describes the variables.

```yaml
- hosts: all
  roles:
    - role: lemchenet.system.systemd_timesyncd_install
      vars:
        systemd_timesyncd_install_servers: [ntp.example.com]
```

## Status

Version 0.2.0 added every role in the table, except the `pip` and `systemd_timesyncd` roles, which came with 0.1.0. Version 0.3.0 lets a log receiver also send its own logs. Version 0.3.1 corrects what `--check` shows.

Tested on 29 December 2026: `make test` with ansible-core 2.22.1 and the oldest supported version,
2.20, and `make integration`, which applies each role in an Ubuntu 24.04 container and checks the
result.

`linux_package_management_configure` was also applied once by hand in Debian 12 and 13 containers, and
`user_rename` renamed the user Ansible was connected as over SSH.

On 28 December 2026, version 0.2.0 was applied to two real hosts with Ubuntu 24.04 on ARM (aarch64),
without errors: `firewalld_configure`, `firewalld_install`, `linux_configure`, `linux_monitoring_install`,
`linux_packages_upgrade`, `linux_shell_configure`, `linux_users_create`, `net_snmp_install`,
`ntpsec_install`, `rsyslog_install` and `systemd_timesyncd_install`.

Not tested: other Ubuntu versions, the other roles on Debian or on a real host, traffic through a proxy,
and the reboot after an upgrade. The test container cannot run
systemd-timesyncd, firewalld, systemd-resolved and the web service of Cockpit, set the clock, change
kernel settings, or replace `/etc/resolv.conf`. Those tests check that the role starts the service, runs
the right command or writes the right file, not that the clock is right, traffic is blocked or let
through, names resolve, or the kernel uses the setting.

## Licence

GPL-3.0-or-later. See [LICENSE](LICENSE).
