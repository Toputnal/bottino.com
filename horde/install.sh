#!/bin/sh

# Horde items
touch config/defaults.php3             > /dev/null 2> /dev/null
chmod 777 config/defaults.php3         > /dev/null 2> /dev/null
touch lib/horde.lib                    > /dev/null 2> /dev/null
chmod 777 lib/horde.lib                > /dev/null 2> /dev/null
touch lib/mime.lib                     > /dev/null 2> /dev/null
chmod 777 lib/mime.lib                 > /dev/null 2> /dev/null

# IMP Items
touch imp/config/defaults.php3         > /dev/null 2> /dev/null
chmod 777 imp/config/defaults.php3     > /dev/null 2> /dev/null
touch imp/lib/db.lib                   > /dev/null 2> /dev/null
chmod 777 imp/lib/db.lib               > /dev/null 2> /dev/null
touch imp/lib/imp.lib                  > /dev/null 2> /dev/null
chmod 777 imp/lib/imp.lib              > /dev/null 2> /dev/null
touch imp/lib/mimetypes.lib            > /dev/null 2> /dev/null
chmod 777 imp/lib/mimetypes.lib        > /dev/null 2> /dev/null

# Nag Items
touch nag/config/defaults.php3         > /dev/null 2> /dev/null
chmod 777 nag/config/defaults.php3     > /dev/null 2> /dev/null
touch nag/lib/db.lib                   > /dev/null 2> /dev/null
chmod 777 nag/lib/db.lib               > /dev/null 2> /dev/null
touch nag/lib/nag.lib                  > /dev/null 2> /dev/null
chmod 777 nag/lib/nag.lib              > /dev/null 2> /dev/null

# Database creation scripts
touch create_horde_database.sql        > /dev/null 2> /dev/null
chmod 777 create_horde_database.sql    > /dev/null 2> /dev/null

chmod 555 setup.php3

echo 
echo Your blank configuration files have been created, please go to 
echo the configuration utitlity at :
echo
echo     your install path url/setup.php3
echo 
