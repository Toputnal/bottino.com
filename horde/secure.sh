#!/bin/sh

# Horde Items
chmod 555 config/defaults.php3         > /dev/null 2> /dev/null
chmod 555 lib/horde.lib                > /dev/null 2> /dev/null
chmod 555 lib/mime.lib                 > /dev/null 2> /dev/null

# Imp Items
chmod 555 imp/config/defaults.php3     > /dev/null 2> /dev/null
chmod 555 imp/lib/db.lib               > /dev/null 2> /dev/null
chmod 555 imp/lib/imp.lib              > /dev/null 2> /dev/null
chmod 555 imp/lib/mimetypes.lib        > /dev/null 2> /dev/null

# Nag Items
chmod 555 nag/config/defaults.php3     > /dev/null 2> /dev/null
chmod 555 nag/lib/db.lib               > /dev/null 2> /dev/null
chmod 555 nag/lib/nag.lib              > /dev/null 2> /dev/null
chmod 000 setup.php3

echo 
echo I have made your configuration files, and libraries mode 0555
echo which is read / execute for everyone.
echo
echo And the setup.php3 is mode 0000 which is no access period.
echo 
echo 
