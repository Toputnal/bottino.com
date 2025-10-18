<?php

/*
 
 File: newuser.php3
 $Author: mhardy $
 $Revision: 1.2.2.1 $
 $Date: 1999/07/30 01:26:53 $
 
 IMP: Copyright 1999 Charles J. Hagenbuch <chuck@horde.org>
 
 You should have received a copy of the GNU Public
 License along with this package; if not, write to the
 Free Software Foundation, Inc., 59 Temple Place - Suite 330,
 Boston, MA 02111-1307, USA.
 
 */

require ('../lib/horde.lib');
require ('./lib/imp.lib');                   /* IMPlib is the IMP function library  */
require ('./config/defaults.php3');          /* Defaults configuration file         */

/* Html styles configuration */
require('./config/html.php3');

$language = select_lang();
require ("./locale/$language/newuser.lang");
require ("./locale/local/newuser.lang");

/* Setup the this_client object */
$this_client = new WebClient;

error_reporting($default->error_level);      /* set error level from imp.lib   */

/* send headers to ensure that the page will reload correctly. */
caching_headers();

/* doctype */
require("$default->include_dir/doctype.inc");

/* Run through action handlers */

$title = $lang->newuser_title;
$sidebar = false;
require("$default->include_dir/generic-header.inc");

include("$default->include_dir/newuser/intro.inc");

require("$default->include_dir/generic-footer.inc");

?>
