<table border="0" width="100%">
<tr>

<td align="center" valign="top">
Available Modules:<br>

<?php if ($default->have_imp): ?>
<A HREF="<?php echo $default->imp_root ?>/mailbox.php3" TARGET="impmain">IMP</A>&nbsp;&nbsp;
<?php endif; ?>

<?php if ($default->have_troll): ?>
<A HREF="<?php echo $default->troll_root ?>/login.php3" TARGET="impmain">Troll</A>&nbsp;&nbsp;
<?php endif; ?>

<?php if ($default->have_nag): ?>
<A HREF="<?php echo $default->nag_root ?>/login.php3" TARGET="impmain">Nag</A>&nbsp;&nbsp;
<?php endif; ?>

<?php if ($default->have_turba): ?>
<a href="<?php echo $default->turba_root ?>/login.php3" TARGET="impmain">Turba</a>
<?php endif; ?>

<?php if ($default->have_skattek): ?>
<a href="<?php echo $default->skattek_root ?>/main.php3" TARGET="impmain">Skattek</a>   
<?php endif; ?>


</td>
</tr>
</table>

