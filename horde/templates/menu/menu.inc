<center>
<?php if ( $default->local_site_logo ) { ?>
<img src="<?php echo $default->local_site_logo_url; ?>" width="80">
<?php } else { ?>
<?php if ( $default->logo ) { ?>
<img src="<?php echo $default->graphics_url . '/' . $default->logo_url ?>" width=80 height=50 border=0 alt="[HORDE logo]">
<?php } ?>
<?php } ?>
</center>

<table border=0><tr><td bgcolor="<?php echo $default->dark_bg ?>">
<font size=2 face="<?php echo $default->font->face; ?>">

<?php if ($menu == HORDEMENU_DORMANT): ?>

<?php if ($default->have_imp): ?>
<br><img src="<?php echo $default->graphics_url ?>/login.gif" border=0 hspace=2 vspace=2 alt="*" align=middle height=18 width=18><A HREF="<?php echo $default->imp_root ?>/mailbox.php3?horde_frames=" TARGET="impmain">IMP</A>
<?php endif; ?>

<?php if ($default->have_troll): ?>
<br><img src="<?php echo $default->graphics_url ?>/login.gif" border=0 hspace=2 vspace=2 alt="*" align=middle height=18 width=18><A HREF="<?php echo $default->troll_root ?>/login.php3" TARGET="impmain">TROLL</A>
<?php endif; ?>

<?php if ($default->have_nag): ?>  
<br><img src="<?php echo $default->graphics_url ?>/login.gif" border=0 hspace=2 vspace=2 alt="*" align=middle height=18 width=18><A HREF="<?php echo $default->nag_root ?>/login.php3" TARGET="impmain">NAG</A>   
<?php endif; ?>

<?php if ($default->have_turba): ?>  
<br><img src="<?php echo $default->graphics_url ?>/login.gif" border=0 hspace=2 vspace=2 alt="*" align=middle height=18 width=18><A HREF="<?php echo $default->turba_root ?>/login.php3" TARGET="impmain">TURBA</A>    
<?php endif; ?>

<?php if ($default->have_skattek): ?>
<br><img src="<?php echo $default->graphics_url ?>/login.gif" border=0 hspace=2 vspace=2 alt="*" align=middle height=18 width=18><A HREF="<?php echo $default->skattek_root ?>/main.php3" TARGET="impmain">Skattek</A>
<?php endif; ?>

<?php if ($default->signup): ?>
<br><a href="signup.php3" target="impmain"><img border="0" align="middle" src="<?php echo $default->graphics_url ?>/logout.gif" alt="*" height="18" width="18" hspace="2"><?php echo $lang->signup ?></a>
<?php endif; ?>

<?php endif; ?>

<?php if (isset($default->faq_url) && $default->faq_url): ?>      
<br><a href="<?php echo $default->faq_url ?>" target="_blank"><img border="0" hspace="2" align="middle" src="<?php echo $default->graphics_url ?>/help.gif" width="18" height="18" alt="*"><?php echo $lang->faq ?></a>
<?php endif; ?>

<?php if ($default->problem_reporting): ?>
<br><a href="problem.php3" target="impmain"><img border="0" align="middle" src="<?php echo $default->graphics_url ?>/exclamation.gif" hspace="2" width="18" height="18" alt="*"><?php echo $lang->problem ?></a>
<?php endif; ?>

<?php
if ($extra_menus)
    echo $extra_menus;
?>

</font>
</td></tr></table>             
<br>
<center>

<?php if ($default->local_site_logo && $default->logo): ?>
<img src="<?php echo $default->graphics_url . '/' . $default->logo_url ?>" width=80 height=50 border=0 alt="[HORDE logo]">
<?php endif; ?>

</center>
</body>
</html>

