<?php
/* buildopts.inc */
/* This file sets up the parameters available to the buildlib.php3 program */

add_horde_module( 'horde', 'Horde Core',  'horde.config', '' );
add_horde_module( 'imp', 'web Imap Mail Program', 'imp.config', '' );
add_horde_module( 'nag', 'NAG - Todo List', 'nag.config', '' );
add_horde_module( 'v2_database', 'Version 2 Database', 'v2_database.config', '' );
?>
