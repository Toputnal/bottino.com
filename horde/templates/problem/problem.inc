<table border="0" align="center" cellpadding="3" cellspacing="2">
<tr bgcolor="<?php echo $default->dark_bg; ?>">
  <td colspan="2"><?php $default->text_on_dark->start(); ?><b><?php echo $ACTION_TEXT ?></b></font></td>
</tr>
<form method="post" 
      name="compose" 
      enctype="multipart/form-data"
      onSubmit="return submit(this)">

<?php
      if(isset($return_url)) {
	  echo "<input type=\"hidden\" name=\"return_url\" value=\"$return_url\">\n";
      }
?>
	     
      
<tr>
  <td align="right" bgcolor="<?php echo $default->light_bg; ?>"><?php $default->text_on_light->start(); ?><?php echo $lang->subject_string ?></FONT></td>
  <td bgcolor="#ffffcc"><input type="text" tabindex="4" name="subject" value="<?php echo $subject ?>" size="70"></td>
</tr>

<tr>
  <td colspan="2" align="center"><textarea tabindex="5" name="message" rows="20" cols="80" wrap="hard"><?php echo $message ?></textarea></td>
</tr>

<tr>
<td nowrap align="center" colspan="2">
    <input type="submit" name="actionID" value="<?php echo $lang->button_cancel ?>">
    <input notab type="submit" name="actionID" value="<?php echo $lang->button_send ?>">
  </td>
</tr>

</form>
</table>
