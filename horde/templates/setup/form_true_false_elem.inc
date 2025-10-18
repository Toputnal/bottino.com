<tr bgcolor="<?php echo $default->nav_bg; ?>">
   <td><b><?php echo $desc_text; ?> :</b></td>
   <td>
   <select name="<?php echo $name; ?>">
   <option <?php if ( $value == true   || $value == 'true' ) { echo( 'selected' ); } ?> value="true"><?php echo $lang->true ?></option>
   <option <?php if ( $value == false  || $value == 'false' ) { echo( 'selected' ); } ?> value="false"><?php echo $lang->false ?></option>
   </select>
</tr>
<?php include( './templates/setup/form_elem_desc.inc' ); ?>
