<?php

/*
 
 File: menu.php3
 $Author: mhardy $
 $Revision: 1.53.4.5 $
 $Date: 1999/07/30 01:26:53 $
 
 IMP: Copyright 1999 Charles J. Hagenbuch  <chuck@horde.org>
 
 You should have received a copy of the GNU Public
 License along with this package; if not, write to the
 Free Software Foundation, Inc., 59 Temple Place - Suite 330,
 Boston, MA 02111-1307, USA.
 
 */

function menu_item ($url, $text) { 
   echo '<br>&nbsp;&nbsp;&nbsp;<a href="' . $url . '" target="impmain">' . $text . '</a>' . "\n";
}

function manager_menu_item ($action_id, $text) {
   menu_item("manager.php3?action=$action_id", $text);
}


$need_horde_db = 0;
$db_lib_loaded = 0;
require ('../lib/horde.lib');
require( './lib/imp.lib' );           /* IMPlib is the IMP function library  */
require( './config/defaults.php3' );  /* Defaults configuration file */
require( '../config/horde.php3' );

/* Html styles configuration */
require('./config/html.php3');

$language = select_lang();
require( "./locale/$language/menu.lang" );
require( "./locale/local/menu.lang" );

error_reporting($default->error_level);  /* set error level from imp.lib   */

/* send headers to ensure that the page will reload correctly. */
/* caching_headers(); */

function set_menu($text) {
  global $default;

  /* skip any comment lines */
  if (ereg("([^#]*)#.*", $text, $regs)) {
    if (isset($regs[1]))
      $text = $regs[1];
    else
      $text = '';
    
    /* If there was something before the comment, make it a complete line */
    if (strlen($text) > 0) {
      $text = $text . "\n";
    }
  }
  
  if (strstr($text, '<SEPERATOR>')) {
    $text = '<tr><td colspan="2">&nbsp;</td></tr>' . "\n";
  } else if (ereg("(.*)<(.*)>(.*)\n", $text, $regs)) {
    $text = '<tr bgcolor="' . $default->dark_bg. '"><td valign="top"><a href="' . $regs[1]. '" target="_blank"><img border="0" align="top" src="' . $default->graphics_url . '/' . $regs[3] . '" width="18" height="18" alt="' . $regs[2] . '"></a></td><td><a href="' . $regs[1]. '" target="_blank"><font size="' . $default->font->size . '" face="' . $default->font->face. '">' . $regs[2] . '</font></a></td></tr>' . "\n";
  }
  return $text;
}

$extra_menus = '';
$menu_array = @file('./config/menu.txt');
for($j = 0; $j < count($menu_array); $j++) {
    $extra_menus .= set_menu($menu_array[$j]);
}

if (!isset($menu)) $menu = IMPMENU_DORMANT;
if ($menu == IMPMENU_DORMANT) $title = $lang->login_again;

$sidebar = true;
require("$default->include_dir/doctype.inc");
require("$default->include_dir/generic-header.inc");
require('./lib/js/open_compose_win.js');
require('./lib/js/open_contacts.js');
if ($menu != IMPMENU_BLANK) {
  include("$default->include_dir/menu/main.inc");
}
include("$default->include_dir/generic-footer.inc");

?>
