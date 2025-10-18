<table border="0" width="100%">
<tr>

<?php
    if(isset($message)) {
	echo"<td align=\"left\" valign=\"top\">$message</td>\n";
    }
?>

    
<td align="right" valign="top">
<b><a href="http://horde.org" target="_blank"><font face="<?php echo $default->font->face; ?>" size="2">HORDE, Version <?php echo HORDE_LIB_VERSION ?></font></a></b>
</td>

</tr>
</table>

