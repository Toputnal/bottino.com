<?php

$help->print_help_js(); /* Setup a help instance */

?>

<table border="0" align="center" cellpadding="3" cellspacing="2">
<center>
<tr bgcolor="<?php echo $default->dark_bg; ?>">
  <td colspan="3"><?php $default->text_on_dark->start(); ?><b><?php echo $ACTION_TEXT ?></b></font></td>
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
      
<input type="hidden" notab name="actionID" value="<?php echo HORDE_SIGNUP ?>">
<input type="hidden" notab name="subject" value="<?php echo $lang->signup_subject ?>">
<input type="hidden" notab name="message" value="<?php echo $lang->signup_message ?>">
<tr>
<td align="left" colspan="3">
<p><?php echo $lang->intro ?>
</td>
</tr>

<tr>
<td colspan=3 align=center>
   <font size="3" face="<?php echo $default->font->face; ?>"><b><?php echo $lang->personal_info ?></b></font>
</td>
</tr>
<tr>


<tr>
   <td align="right"><font size="2" face="<?php echo $default->font->face; ?>"><b><?php echo $lang->real_name ?></font></td>
   <td align=left><input type="text" tabindex="1" name="real_name"></td>
   <td align="left"><?php $help->link(SIGNUP_HELP_REAL_NAME, $help_file, '') ?></td>
</tr>

<tr>
   <td align="right"><font size="2" face="<?php echo $default->font->face; ?>"><b><?php echo $lang->email ?></font></td>
   <td><input type="text" tabindex="2" name="email"></td>
   <td align="left"><?php $help->link(SIGNUP_HELP_EMAIL, $help_file, '') ?></td>
</tr>


<tr>
<td colspan=3 align=center>
   <font size="3" face="<?php echo $default->font->face; ?>"><b><?php echo $lang->user_name ?></b></font>
</td>
</tr>
<tr>
   <td align="right"><font size="2" face="<?php echo $default->font->face; ?>"><b><?php echo $lang->user_name1 ?></b></font></td>
   <td><input type="text" tabindex="3" name="user1"></td>
   <td align="left"><?php $help->link(SIGNUP_HELP_USERNAME1, $help_file, '') ?></td>
</tr>

<tr>
   <td align="right"><font size="2" face="<?php echo $default->font->face; ?>"><b><?php echo $lang->user_name2 ?></b></font></td>
   <td><input type="text" tabindex="4" name="user2"></td>
   <td align="left"><?php $help->link(SIGNUP_HELP_USERNAME2, $help_file, '') ?></td>
</tr>

<tr>
   <td align="right"><font size="2" face="<?php echo $default->font->face; ?>"><b><?php echo $lang->user_name3 ?></b></font></td>
   <td><input type="text" tabindex="5" name="user3"></td>
   <td align="left"><?php $help->link(SIGNUP_HELP_USERNAME3, $help_file, '') ?></td>
</tr>

<tr>
<td colspan=3 align=center>
   <font size="3" face="<?php echo $default->font->face; ?>"><b><?php echo $lang->password ?></b></font>
</td>
</tr>


<tr>
   <td align="right"><font size="2" face="<?php echo $default->font->face; ?>"><b><?php echo $lang->password1 ?></font></td>
   <td><input type="password" tabindex="6" name="pass1"></td>
   <td align="left"><?php $help->link(SIGNUP_HELP_PASSWORD1, $help_file, '') ?></td>
</tr>

<tr>
   <td align="right"><font size="2" face="<?php echo $default->font->face; ?>"><b><?php echo $lang->password2 ?></font></td>
   <td><input type="password" tabindex="7" name="pass2"></td>
   <td align="left"><?php $help->link(SIGNUP_HELP_PASSWORD2, $help_file, '') ?></td>
</tr>


<tr><td colspan=3 align="center"><?php
echo( '<input type="submit" name="actionID" tabindex="9" value="' . $lang->button_cancel_signup . '" onClick="submit_signup();return(false);">' );
echo( '<input tabindex="8" type="submit" name="actionID" value="' . $lang->button_signup . '">' );
?></td></tr>
</center>
</table>
</form>

