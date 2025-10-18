<?php

/*
 
 File: login.php3
 $Author: rkrusty $
 $Revision: 1.4 $
 $Date: 1999/04/19 19:28:12 $
 
 Horde: Copyright 1999 Charles J. Hagenbuch  <chuck@horde.org>
 
 You should have received a copy of the GNU Public
 License along with this package; if not, write to the
 Free Software Foundation, Inc., 59 Temple Place - Suite 330,
 Boston, MA 02111-1307, USA.
 
 */

/* Initialize everything if we haven't already */
if (!defined("HORDE_LIB")) {
    $Horde_Init = true;
    include ('./lib/horde.lib');
}
require( './config/defaults.php3' );  /* Defaults configuration file */
require( './config/horde.php3' );

/* Html styles configuration */
require('./config/html.php3');

$language = select_lang();
require( "./locale/$language/login.lang" );
require( "./locale/local/login.lang" );

error_reporting($default->error_level);  /* set error level from imp.lib   */

/* send headers to ensure that the page will reload correctly. */
caching_headers();

require("$default->horde_include_dir/doctype.inc");
require("$default->horde_include_dir/generic-header.inc");
require("$default->horde_include_dir/login/login.inc");
require("./config/MOTD.html");
require("$default->horde_include_dir/generic-footer.inc");

?>
