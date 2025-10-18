<form method=post name="rename">
<input type="hidden" name="actionID" value="<?php echo RENAME_FOLDER ?>">

<tr bgcolor="<?php echo $default->dark_bg ?>">
  <td colspan="2" align="left">
    <?php $default->text_on_dark->start(); ?><b><?php echo $lang->rename_label ?></b></font>
  </td>
  <td align="right"><?php $help->link(FOLDERS_HELP_RENAME, $help_file, 'imp') ?></td>
</tr>
<tr>
  <td align="right"><?php echo $lang->rename ?></td>
  <td colspan="2" align="left" bgcolor="<?php echo $default->item_bg ?>" width="100%">
    <select name="old_mailbox"><?php echo "\n" . $newlist ?>
    </select>
  </td>
</tr>
<tr>
  <td align="right"><?php echo $lang->renameTo ?></td>
  <td colspan="3" align="left" bgcolor="<?php echo $default->item_bg ?>"><input type="text" name="moved_mailbox" size="50"></td>
</tr>
<tr><td colspan="3" align="center"><input type=submit value="<?php echo $lang->rename_button ?>"></td></tr>
</form>
