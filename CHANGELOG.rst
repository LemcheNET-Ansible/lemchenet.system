==============================
lemchenet.system Release Notes
==============================

.. contents:: Topics

v0.3.1
======

Bugfixes
--------

- firewalld_configure role - show the zone and setting of each change. ansible-core 2.22 no longer accepts the old label, and showed a warning and the whole result.
- firewalld_configure, linux_configure, ntpsec_install roles - report in check mode that a firewall setting, the default editor or the clock would change. The tasks were skipped, so it looked as if nothing would.
- ntpsec_install role - work in check mode on a new host, where the package has not brought its settings file yet.

v0.3.0
======

Major Changes
-------------

- rsyslog_install role - a host that receives logs now also sends its own logs to ``rsyslog_install_server`` when that is set. Before, the variable was not used on a receiver. Leave it empty there to keep the old behaviour. Received lines are never sent on.

Minor Changes
-------------

- rsyslog_install role - add ``rsyslog_install_server_port`` and ``rsyslog_install_queue_size``.
- rsyslog_install role - lines wait in a queue, on disk if need be, while the log server cannot be reached. Before, they were lost, and a server that did not answer could hold up the local log files.

v0.2.0
======

Release Summary
---------------

Adds 23 roles for packages, users, the shell, time, logs, mail, monitoring, certificates, the firewall and DNS. The three roles of 0.1.0 have not changed. The entries below compare each new role with the single role it was copied from.

Major Changes
-------------

- ansible_local_user_get role - get the user who runs Ansible on the control node. Copied from ansible-role-ansible_local_user v1.0.1. The facts ``ansible_local_user_uid``, ``ansible_local_user_id``, ``ansible_local_group_uid``, ``ansible_local_group_id`` and ``ansible_local_groups`` are now ``ansible_local_user_get_uid``, ``ansible_local_user_get_name``, ``ansible_local_user_get_gid``, ``ansible_local_user_get_group`` and ``ansible_local_user_get_groups``.
- apt_custom_repositories_install role - install the packages needed to add APT repositories. Copied from ansible-role-apt_custom_repositories_install v1.0.0.
- apt_custom_repositories_uninstall role - remove packages used to add APT repositories. Copied from ansible-role-apt_custom_repositories_uninstall v1.0.0.
- cockpit_install role - install Cockpit, with your own certificate if you have one. Copied from ansible-role-cockpit_install v1.0.1. ``cockpit_packages`` is now the list ``cockpit_install_packages``, the same for every distribution. Set ``cockpit_install_certificate`` and ``cockpit_install_certificate_key`` to files on the host. The role no longer runs linux_certificates first.
- exim_install role - install Exim and choose where mail goes. Copied from ansible-role-exim_install v1.0.2. The variables ``exim_configtype`` and ``mail_exchange_fqdn`` are now ``exim_install_type`` and ``exim_install_smarthost``. The default type is ``local`` instead of ``satellite``. ``exim_install_domains`` and ``exim_install_aliases`` replace ``vlans``, ``notification_email_address``, ``notification_email_alias`` and ``notification_recipients``. The certificate is set with ``exim_install_certificate`` and ``exim_install_certificate_key``, and the role no longer runs linux_certificates first or sends a test message.
- firewalld_configure role - assign interfaces and networks to firewalld zones and allow services. Copied from ansible-role-firewalld_configure v1.0.0. The new list ``firewalld_configure_zones`` replaces ``vlans``, ``vlans_addresses`` and ``ethernet_interface_one``, and the separate task files. It works on every architecture, never removes a setting, and does not run firewalld_install first.
- firewalld_install role - install and start firewalld. Copied from ansible-role-firewalld_install v1.0.0. The old role did nothing on x86_64. This one works on every architecture, so limit it in the play if needed.
- firewalld_install, linux_monitoring_install and linux_packages_upgrade roles - no longer run linux_package_management_configure first. Add that role to the play if you want it.
- linux_certificates_install role - install CA certificates, and certificates with their private keys. Copied from the part of ansible-role-linux_certificates v1.1.0 that installs files. It takes the certificates in ``linux_certificates_install_ca_certificates`` and ``linux_certificates_install_certificates``, and refuses a private key that does not match. It does not request, renew or download certificates.
- linux_configure role - set basic packages, the editor, keyboard, time zone and kernel settings. Copied from ansible-role-linux_configuration v1.0.0. Only the packages have a default. Set ``linux_configure_editor`` (was ``default_editor``), ``linux_configure_keyboard_layout``, ``linux_configure_sysctl`` and ``linux_configure_undesired_packages`` to get the rest of the old role. ``linux_configuration_basic_packages`` is now the list ``linux_configure_packages``, the same for every distribution. The role no longer installs pip packages, removes orphaned packages, or installs packages for Raspberry Pi on every ARM host. Use ``linux_configure_extra_packages`` for those.
- linux_monitoring_install role - install monitoring tools. Copied from ansible-role-linux_monitoring v1.0.0. The variable ``linux_monitoring_packages`` is now ``linux_monitoring_install_packages``.
- linux_package_management_configure role - set the APT package sources and automatic upgrades. Copied from ansible-role-linux_package_management v1.0.0. The variable ``update_apt_repository_region`` is now ``linux_package_management_configure_region``. Its default is the main server instead of a mirror. Every release now gets a ``.sources`` file, and Debian 10 and 11 are no longer supported. On x86_64, Ubuntu security updates now come from ``security.ubuntu.com``. Automatic upgrades follow the new variable ``linux_package_management_configure_unattended_upgrades``.
- linux_packages_upgrade role - upgrade every package, and reboot if needed. Copied from ansible-role-update v1.0.0. The new variable ``linux_packages_upgrade_reboot`` can turn the reboot off.
- linux_shell_configure role - set a coloured prompt and aliases for Bash. Copied from ansible-role-linux_shell v1.0.0. It no longer tries to make Bash the shell behind ``/bin/sh``, which has no effect since the package dash stopped asking for it.
- linux_users_create role - create users with an SSH key and sudo. Copied from ansible-role-linux_users v1.0.0. The variable ``users`` is now ``linux_users_create_users``. A user gets sudo without a password only with ``sudo: true``. ``uid``, ``groups`` and ``ssh_pub_key`` are now optional.
- net_snmp_install role - install the SNMP agent with one read-only community. Copied from ansible-role-net_snmp_install v1.0.0. The variables ``net_snmp_install_community``, ``_client``, ``_location``, ``_contact`` and ``_name`` replace ``snmp_default_configuration``, and ``net_snmp_install_address`` replaces ``ethernet_interface_one``. It writes ``/etc/snmp/snmpd.conf`` itself and ignores ``/etc/snmp/snmpd.conf.d``. It no longer installs ``snmp-mibs-downloader``, or changes the firewall. Use firewalld_configure for that.
- ntpsec_install role - install ntpdate from NTPsec and set the clock once. Copied from ansible-role-ntpsec_install v1.0.0. The variable ``default_ntp_server_fqdn`` is now ``ntpsec_install_server``. The time zone moved to ``linux_configure_timezone``, which has no default. The role no longer runs systemd_timesyncd_install first. Add that role to the play if you want it.
- password_reset role - change a password over SSH, also when it has expired. Copied from ansible-role-reset_password v1.0.0. The variables ``ansible_user_old``, ``ansible_ssh_pass_old`` and ``ansible_ssh_pass`` are now ``password_reset_user``, ``password_reset_old_password`` and ``password_reset_new_password``. It only forgets the SSH host key when ``password_reset_forget_host_key`` is true.
- proxy_client_install role - set the proxy for login shells and APT. Copied from ansible-role-proxy_client_install v1.0.0. The variables ``http_proxy``, ``https_proxy``, ``ftp_proxy`` and ``no_proxy`` are now ``proxy_client_install_http``, ``proxy_client_install_https``, ``proxy_client_install_ftp`` and ``proxy_client_install_exceptions``, and all of them are optional.
- proxy_client_uninstall role - remove the proxy settings for login shells and APT. Copied from ansible-role-proxy_client_uninstall v1.0.0.
- rsyslog_install role - install rsyslog and send logs to, or receive them from, other hosts. Copied from ansible-role-rsyslog_install v1.1.0. The variables ``syslog_server_fqdn`` and ``syslog_port`` are now ``rsyslog_install_server`` and ``rsyslog_install_port``. A receiver sets ``rsyslog_install_receive`` instead of being in the group ``syslog_servers``. The firewall is only changed for split logs with a ``zone``, which was ``internal`` when left out.
- systemd_resolved_disable role - replace systemd-resolved with fixed DNS servers. Copied from ansible-role-systemd_resolved_disable v1.0.0. The variables ``dns_servers`` and ``domain_search_list`` are now ``systemd_resolved_disable_servers`` and ``systemd_resolved_disable_search``. ``domain_name`` is gone, because the search list overrides it.
- systemd_resolved_enable role - use systemd-resolved for DNS. Copied from ansible-role-systemd_resolved_enable v1.0.0. It now also installs the package.
- user_rename role - rename a user, also while it is logged in. Copied from ansible-role-rename_user v1.0.0. The names are the new variables ``user_rename_from`` and ``user_rename_to``. It no longer writes ``authorized_keys``. Use linux_users_create for that.

Bugfixes
--------

- ansible_local_user_get role - never use ``become``. In a play with ``become`` the old role returned root instead of the user who runs Ansible.
- cockpit_install role - work at all. The tasks of the old role were not valid YAML. The private key can now only be read by root.
- exim_install role - use the certificate. The old role copied it, but never turned encryption on.
- firewalld_configure role - no longer block ping by default. The old role had a task to allow ``echo-request`` that blocked it.
- linux_configure role - apply kernel settings at once. The old role only wrote the file, so they waited for the next reboot.
- linux_package_management_configure role - update the APT cache whenever the sources change. The old role kept a cache of the old sources when it was less than an hour old.
- linux_package_management_configure role - update the package lists when automatic upgrades are on. The old role turned upgrades on, but the daily update of the package lists off.
- linux_shell_configure role - do not use Bash syntax in login shells of ``sh``, which printed an error at every login.
- linux_users_create role - give sudo to users with a dot in their name. sudo ignored the file the old role wrote for them.
- net_snmp_install role - remove the community ``public`` that the package sets up, and limit the client to ``net_snmp_install_view``. The old role left ``public`` readable for everybody who could reach the host, and its own limit had no effect.
- ntpsec_install role - set the clock right when the host and the control node are in different time zones, and only when it is more than a minute wrong. The old role set it on every run, first to the local time of the control node.
- password_reset role - work at all. The old role passed the command to the module in a way it does not accept. Passwords are now kept out of the output.
- proxy_client_install role - quote the values in ``/etc/profile.d/proxy.sh``, so that the shell does not interpret special characters in them.
- systemd_resolved_disable and systemd_resolved_enable roles - reload NetworkManager, which kept its old settings until it was restarted, and replace ``/etc/resolv.conf`` in one step.
- user_rename role - rename only the user itself. The old role replaced the text everywhere in ``/etc/passwd``, ``/etc/shadow`` and ``/etc/group``, also inside other names, and did not change ``/etc/gshadow``, ``/etc/subuid`` and ``/etc/subgid``.

v0.1.0
======

Major Changes
-------------

- pip_install role - install pip for the system Python. Copied from ansible-role-pip_install v1.0.0.
- pip_uninstall role - remove pip for the system Python. Copied from ansible-role-pip_uninstall v1.0.0.
- systemd_timesyncd_install role - install systemd-timesyncd and set its time servers. Copied from ansible-role-systemd_timesyncd v1.0.0. The variables ``ntp_server`` and ``default_ntp_server_fqdn`` are replaced by the list ``systemd_timesyncd_install_servers``, and ``systemd_timesyncd_install_fallback_servers`` is new.

Bugfixes
--------

- systemd_timesyncd_install role - use the role's own default. The old role set ``ntp_server`` but its template read ``default_ntp_server_fqdn``, so it failed unless the inventory set that.
