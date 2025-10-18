<center>

<table cellpadding="0" border="0" cellspacing="0" width="300">

   <tr>
      <td valign="top" align="left">

      <table cellpadding="0" border="0" cellspacing="0">

         <tr height="8">
           <td><img src="<?php echo( $default->graphics_url . '/top_left_corner.gif' ); ?>" height="8" width="8"></td>
           <td width="150"><img src="<?php echo( $default->graphics_url .  '/filler_block.gif' ); ?>" height="8" width="150"></td>
           <td><img src="<?php echo( $default->graphics_url .  '/top_right_corner.gif' ); ?>" height="8" width="8"></td>
         </tr>

         <tr height="30">
            <td><img src="<?php echo( $default->graphics_url . '/filler_block.gif' ); ?> " height="30" width="8"></td>
            <td bgcolor="#002266"><center><font color="#FFFFFF" face="arial,helvetica"><b><?php echo( $title ); ?></b></font></center></td>
            <td><img src="<?php echo( $default->graphics_url . '/filler_block.gif' ); ?>" height="30" width="8"></td>
         </tr>
      </table>

      </td>
      <td valign="top" align="right">
	<?php if (isset($layers) && ($layers != '')): ?>
	<a href="javascript:close_help_win();">
	<?php else: ?>
	<a href="javascript:self.close();">
	<?php endif; ?>
      <img src="<?php echo "$default->graphics_url/close.gif" ?>" height="20" width="20" border="0"></a>
      </td>
   </tr>

</table>


<table cellpadding="0" border="0" cellspacing="0" width="300">

   <tr height="8">
      <td colspan="2"><img src="<?php echo( $default->graphics_url . '/filler_block.gif' ); ?>" height="8" width="292"></td>
      <td width="8"><img src="<?php echo( $default->graphics_url . '/top_right_corner.gif' ); ?>" height="8" width="8"></td>
   </tr>

   <tr height="30">
      <td><img src="<?php echo( $default->graphics_url . '/filler_block.gif' ); ?>" height="30" width="8"></td>
      <td bgcolor="#FFFFCC" width="284"><font color="#000000" face="arial,helvetica"><b><?php echo( $help_title ); ?></b></font></td>
      <td><img src="<?php echo( $default->graphics_url . '/filler_block.gif' ); ?>" height="30" width="8"></td>
   </tr>

   <tr height="180" width="300">
      <td><img src="<?php echo( $default->graphics_url . '/filler_block.gif' ); ?>" height="180" width="8"></td>
      <td valign="top" align="left"><form><textarea rows="10" cols="32" wrap="hard"><?php echo( $help_item ); ?></textarea></form</td>
      <td><img src="<?php echo( $default->graphics_url . '/filler_block.gif' ); ?>" height="180" width="8"></td>
   </tr>

   <tr height="8">
      <td width="8"><img src="<?php echo( $default->graphics_url . '/bottom_left_corner.gif' ); ?>" height="8" width="8"></td>
      <td width="8"><img src="<?php echo( $default->graphics_url . '/filler_block.gif' ); ?>" height="8" width="284"></td>
      <td width="8"><img src="<?php echo( $default->graphics_url . '/bottom_right_corner.gif' ); ?>" height="8" width="8"></td>
   </tr>

</table>

</center>
