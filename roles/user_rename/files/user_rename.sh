#!/bin/sh
# Rename a user and its group: user_rename.sh <from> <to>
# usermod refuses to rename a user that is logged in, which the user of Ansible is.
set -eu
from=$1
to=$2

home=$(getent passwd "$from" | cut -d: -f6)
if [ "$home" = "/home/$from" ] && [ -d "$home" ]; then
  [ ! -e "/home/$to" ] || { echo "/home/$to exists" >&2; exit 1; }
  mv "$home" "/home/$to"
fi

# sudo first: from here on it must know the new name.
for file in /etc/sudoers /etc/sudoers.d/*; do
  [ ! -f "$file" ] || sed -i "s/^$from\([[:space:]]\)/$to\1/" "$file"
done
sed -i "/^$from:/{s/^$from:/$to:/;s|:/home/$from:|:/home/$to:|}" /etc/passwd
for file in /etc/shadow /etc/subuid /etc/subgid; do
  [ ! -f "$file" ] || sed -i "s/^$from:/$to:/" "$file"
done
# The name of the group, and the user as a member or administrator of other groups.
for file in /etc/group /etc/gshadow; do
  [ ! -f "$file" ] || sed -i "s/^$from:/$to:/;:a;s/\([:,]\)$from\([:,]\|\$\)/\1$to\2/;ta" "$file"
done
for folder in /var/mail /var/spool/cron/crontabs; do
  [ ! -f "$folder/$from" ] || mv "$folder/$from" "$folder/$to"
done
