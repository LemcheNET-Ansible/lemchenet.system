==============================
lemchenet.system Release Notes
==============================

.. contents:: Topics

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
