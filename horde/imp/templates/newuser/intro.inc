<center>
<table border="0" align="center" cellpadding="5" cellspacing="1" width="95%">
<tr bgcolor="<?php echo $default->dark_bg; ?>">
	<td colspan="2"><?php $default->text_on_dark->start(); ?><b><?php echo $lang->intro_title ?></b></font></td>
</tr>
<tr valign="top">
	<td width="15%" align="right" bgcolor="<?php echo $default->light_bg; ?>">
		<font face="<?php echo $default->font->face; ?>" color="<?php echo $default->body->link_color; ?>">
		<a name="intro"><i><?php echo $lang->header_intro; ?></i></a>
		</font>
	</td>
	<td align="left" bgcolor="<?php echo $default->item_bg; ?>">
		<?php
			$default->text_on_light->start();
			include( "./locale/$language/newuser.intro.txt" );
		?>
		</font>
	</td>
</tr>
<tr valign="top">
	<td width="10%" align="right" bgcolor="<?php echo $default->light_bg; ?>">
		<font face="<?php echo $default->font->face; ?>" color="<?php echo $default->body->link_color; ?>">
		<a name="start"><i><?php echo $lang->header_start; ?></i></a>
		</font>
	</td>
	<td align="left" bgcolor="<?php echo $default->item_bg; ?>">
		<?php
			$default->text_on_light->start();
			include( "./locale/$language/newuser.start.txt" );
		?>
		</font>
	</td>
</tr>
<tr valign="top">
	<td width="10%" align="right" bgcolor="<?php echo $default->light_bg; ?>">
		<font face="<?php echo $default->font->face; ?>" color="<?php echo $default->body->link_color; ?>">
		<a name="start"><i><?php echo $lang->header_entro; ?></i></a>
		</font>
	</td>
	<td align="left" bgcolor="<?php echo $default->item_bg; ?>">
		<?php
			$default->text_on_light->start();
			include( "./locale/$language/newuser.entro.txt" );
		?>
		</font>
	</td>
</tr>
</table>

<br>
<?php $default->text_on_light->start(); ?>
( <a href="login.php3?reason=login"><?php echo $lang->intro_return ?></a> )
</font>

</center>
