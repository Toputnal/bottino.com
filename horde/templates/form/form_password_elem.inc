<tr bgcolor="<?php echo $default->nav_bg; ?>">
   <td><b><?php echo $desc_text; ?> :</b></td>
   <td><input type="password" size="<?php echo $size; ?>" name="<?php echo $name; ?>" value="<?php echo $value; ?>"></td>
</tr>
<?php if ( $desc != '' ) { ?>
<tr bgcolor="<?php echo $default->nav_bg; ?>">
   <td colspan="2"><?php echo $desc; ?></td>
</tr>
<?php } ?>
