<tr bgcolor="<?php echo $default->nav_bg; ?>">
   <td><b><?php echo $desc_text; ?> :</b></td>
   <td>
   <select name="<?php echo $name; ?>">
   <option <?php if ( $value == true   || $value == 'true' ) { echo( 'selected' ); } ?> value="true">True</option>
   <option <?php if ( $value != true   && $value != 'true' ) { echo( 'selected' ); } ?> value="false">False</option>
   </select>
</tr>

<?php if ( $desc != '' ) { ?>
<tr bgcolor="<?php echo $default->nav_bg; ?>">
   <td colspan="2"><?php echo $desc; ?></td>
</tr>
<?php } ?>
