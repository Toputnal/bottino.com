<?php
$form_subtitle                = $lang->config_complete;
include( './templates/setup/form_header.inc' );
?>

<center>
   <form method="post" action="setup.php3">
   <?php hidden_elems( $form_next ); ?>
   <table cellspacing="0" border="1"> 

   <tr bgcolor="<?php echo( $default->dark_bg ); ?>">
      <td align="left">
      <img src="<?php echo( $default->graphics_url  . '/impsmall.gif' ); ?>" alt="IMP">
      </td>
      <td align="right">
      <font color="<?php echo $default->text_on_dark->color; ?>">
      <h3><?php echo( $form_title ); ?></h3>
      </td>
   </tr>

   <tr bgcolor="<?php echo $default->item_bg; ?>">
      <td colspan="2">
      <h4><?php echo( $form_subtitle ); ?> :</h4>
      <hr>
      <font color="#FF0000">README :</font> <?php echo $lang->go_run ?>
      <br> 
         <ul>
         <?php echo $lang->go_run_unix ?><br>
         ./secure.sh
         </ul>
      </td>
   </tr>

   <tr bgcolor="<?php echo $default->light_bg; ?>">
      <td colspan="2">
      <h3>defaults.php3 : </h3>
      <pre><?php echo( htmlspecialchars( create_imp_defaults_php3() ) ); ?></pre>
      </td>
   </tr>

   <tr bgcolor="<?php echo $default->light_bg; ?>">
      <td colspan="2">
      <h3>buildlib.php3 <?php echo $lang->output ?></h3>
      <pre><?php
         $INSTALLED_BASE_DIR = '.';
         $imp        = 'needed';
         $db_driver  = $default->database_driver;
         include( './buildlib.php3' );
         /*
         for( $i = 0; $i < count( $buildlib_output ) ; $i++ ) {
            echo( htmlspecialchars( $buildlib_output[ $i ] ) ); 
         }
*/
      ?></pre>
      </td>
   </tr>

   <tr bgcolor="<?php echo $default->item_bg; ?>">
      <td colspan="2">
      <center>
      <b>
         <input type="submit"    name="go" value="&lt-- Back">
         </form>
      </b>
      </center>
      </td>
   </tr>
   </table>
</center>
<?php
include( './templates/setup/form_footer.inc' );
?>
