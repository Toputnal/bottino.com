<b><?php echo $ACTION_TEXT ?></b>
<form method="post" 
      name="compose" 
      enctype="multipart/form-data"
      onSubmit="return submit(this)">

<?php echo $lang->subject_string ?>
<input type="text" tabindex="4" name="subject" value="<?php echo $subject ?>" size="70">
<textarea tabindex="5" name="message" rows="20" cols="80" wrap="hard"><?php echo $msg ?></textarea>
<input type="submit" name="actionID" value="<?php echo $lang->button_cancel ?>">
<input notab type="submit" name="actionID" value="<?php echo $lang->button_send ?>">
</form>
