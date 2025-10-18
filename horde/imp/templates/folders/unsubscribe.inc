<form method=post name="delete">
<input type="hidden" name="actionID" value="<?php echo UNSUBSCRIBE_FOLDER ?>">
<tr bgcolor="<?php echo $default->dark_bg ?>">
  <td colspan="2" align="left">
    <?php $default->text_on_dark->start(); ?><b><?php echo $lang->unsub_label ?></b></font>
  </td>
<td align="right"><?php $help->link(FOLDERS_HELP_UNSUBSCRIBE, $help_file, 'imp') ?></td>
</tr>
<tr>
  <td align="right"><?php echo $lang->unsub ?></td>
  <td colspan="2" align="left" bgcolor="<?php echo $default->item_bg ?>" width="100%">
    <select name="unsubscribe_mailbox"><?php echo "\n" . $options ?>
    </select>
  </td>
</tr>
<tr><td colspan="3" align="center"><input type="submit" value="<?php echo $lang->unsub_button ?>"></td></tr>
</form>


