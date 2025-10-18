<p><table border="0" align="center" width="95%" cellpadding="3">
<input type="hidden" name="old_signature" value="<?php echo imp_get_signature($user, $server) ?>">

<tr>
  <td colspan="2" bgcolor="<?php echo $default->dark_bg ?>" align="left">
    <?php $default->text_on_dark->start(); ?><b><?php echo $lang->edit_sig ?></b></font>
  </td>
</tr>
<tr>
  <td colspan="2" bgcolor="<?php echo $default->item_bg ?>">
    <textarea wrap="hard" name="signature" rows="4" cols="80"><?php echo imp_get_signature($user, $server) ?></textarea>
  </td>
</tr>
</table>
