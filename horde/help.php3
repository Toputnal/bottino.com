<?php

/*

 File: help.php3

 Horde: Copyright 1999 Charles J. Hagenbuch  <chuck@horde.org>

 You should have received a copy of the GNU Public
 License along with this package; if not, write to the
 Free Software Foundation, Inc., 59 Temple Place - Suite 330,
 Boston, MA 02111-1307, USA.

 */

$need_horde_db = 0;
$db_lib_loaded = 0;
require( './lib/horde.lib' );
require( './config/defaults.php3' );
require( './config/horde.php3' );

/* Html styles configuration */
require('./config/html.php3');
/* include mime and language configuration */
require('./config/mime.php3');

/* Get the right translation of the help files for this page */
if(!isset($module)) { $module = ''; };
$language = select_lang($module);

require( "./$module/locale/$language/help.lang" );
require( "./$module/locale/local/help.lang" );
require( "./$module/locale/defines/$help_file" );
require( "./$module/locale/$language/$help_file" );
$title = $help_title;

$default->dark_theme->bg_color = $default->light_bg;

/* Get the help screen info : */
list( $help_title, $help_item ) = $help->get( $help_id );

require("$default->horde_include_dir/doctype.inc");

require( "$default->horde_include_dir/generic-header.inc" );
require( "$default->horde_include_dir/help/body.inc" );
require( "$default->horde_include_dir/generic-footer.inc" );

?>
