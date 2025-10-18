<?php
/*

 File: ldap.result.php3

 IMP: Copyright 1999 Charles J. Hagenbuch <chuck@horde.org>

 You should have received a copy of the GNU Public
 License along with this package; if not, write to the
 Free Software Foundation, Inc., 59 Temple Place - Suite 330,
 Boston, MA 02111-1307, USA.

 */

$need_horde_db = 0;
$db_lib_loaded = 0;
if (!defined("HORDE_LIB")) include ('../lib/horde.lib');
require( './lib/imp.lib' );
require( './config/defaults.php3' );
$language = select_lang();
require ("./locale/$language/contacts.lang");
require ('./locale/local/contacts.lang');


$title            = '';
$sidebar          = false;
require( "$default->include_dir/generic-header.inc" );

?>
<body bgcolor="#e9e9e9">
<center>
<font size="+1"><?php echo $lang->before_search; ?></font>
</center>

<?php require( "$default->include_dir/generic-header.inc" ); ?>
