<table border="0" bgcolor="<?php echo $default->dark_bg ?>">
<?php if ($default->sidebar->local_site_logo): ?>
<tr bgcolor="<?php echo $default->dark_bg ?>">
 <td colspan="2" align="center">
  <img src="<?php echo $default->sidebar->local_site_logo_url; ?>" width="80">
 </td>
</tr>
<?php elseif ($default->sidebar->logo): ?>
<tr bgcolor="<?php echo $default->dark_bg ?>">
 <td colspan="2" align="center">
  <img src="<?php echo $default->graphics_url . '/' . $default->sidebar->logo_url ?>" width="80" height="50" border="0" alt="[IMP logo]">
 </td>
</tr>
<?php endif; ?>

<?php if ($menu == IMPMENU_DORMANT): ?>
<tr bgcolor="<?php echo $default->dark_bg ?>">
  <td>
    <a href="login.php3?reason=login" target="impmain">
    <img border="0" align="middle" src="<?php echo $default->graphics_url ?>/login.gif" alt="*" height="18" width="18"></a>
  </td>
  <td>
    <font size="2" face="<?php echo $default->font->face; ?>">
    <a href="login.php3?reason=login" target="impmain">
    <?php echo $lang->login ?></a></font>
  </td>
</tr>

<?php if ($default->signup): ?>
<tr bgcolor="<?php echo $default->dark_bg ?>">
  <td>
    <a href="<?php echo $default->horde_root_url ?>/signup.php3?return_url=<?php echo $default->root_url ?>/mailbox.php3" target="impmain">
    <img border="0" align="middle" src="<?php echo $default->graphics_url ?>/logout.gif" alt="*" height="18" width="18"></a>
  </td>
  <td>
    <font size="2" face="<?php echo $default->font->face; ?>">
    <a href="<?php echo $default->horde_root_url ?>/signup.php3?return_url=<?php echo $default->root_url ?>/mailbox.php3" target="impmain">
    <?php echo $lang->signup ?></a></font>
  </td>
</tr>
<?php endif; ?>

<?php elseif ($menu == IMPMENU_MAIN): ?>

<tr bgcolor="<?php echo $default->dark_bg ?>">
  <td><a href="mailbox.php3" target="impmain"><img border="0" align="middle" src="<?php echo $default->graphics_url ?>/inbox.gif" alt="*" height="18" width="18"></a></td>
  <td>
    <font size="2" face="<?php echo $default->font->face; ?>">
    <a href="mailbox.php3" target="impmain">
    <?php echo $lang->check_inbox ?></a></font>
  </td>
</tr>

<tr bgcolor="<?php echo $default->dark_bg ?>">
  <td><a href="javascript:open_compose_win('')"><img border="0" align="middle" src="<?php echo $default->graphics_url ?>/compose.gif" alt="*" height="18" width="18"></a></td>
  <td>
    <font size="2" face="<?php echo $default->font->face; ?>">
    <a href="javascript:open_compose_win('')">
    <?php echo $lang->compose ?></a></font>
  </td>
</tr>

<?php if ($default->use_db): ?>
  <?php if ($default->user_use_addressbook == true): ?>
    <?php if ($default->use_ldap_search): ?>
<tr bgcolor="<?php echo $default->dark_bg ?>">
  <td><a href="javascript:open_contacts_ldap_win()"><img border="0" align="middle" src="<?php echo $default->graphics_url ?>/addressbook.gif" alt="*" height="18" width="18"></a></td>
  <td>
    <font size="2" face="<?php echo $default->font->face; ?>">
    <a href="javascript:open_contacts_ldap_win('')">
    <?php echo $lang->contacts ?></a></font>
  </td>
</tr>
    <?php else: ?>
<tr bgcolor="<?php echo $default->dark_bg ?>">
  <td><a href="javascript:open_contacts_win()"><img border="0" align="middle" src="<?php echo $default->graphics_url ?>/addressbook.gif" alt="*" height="18" width="18"></a></td>
  <td>
    <font size="2" face="<?php echo $default->font->face; ?>">
    <a href="javascript:open_contacts_win('')">
    <?php echo $lang->contacts ?></a></font>
  </td>
</tr>
     <?php endif; ?>
  <?php else: ?>
    <?php if ($default->use_ldap_search): ?>
<tr bgcolor="<?php echo $default->dark_bg ?>">
  <td><a href="javascript:open_contacts_ldap_noaddy_win()"><img border="0" align="middle" src="<?php echo $default->graphics_url ?>/addressbook.gif" alt="*" height="18" width="18"></a></td>
  <td>
    <font size="2" face="<?php echo $default->font->face; ?>">
    <a href="javascript:open_contacts_ldap_noaddy_win('')">
    <?php echo $lang->contacts ?></a></font>
  </td>
</tr>
    <?php endif; ?>
  <?php endif; ?>
<?php else: ?>
  <?php if ($default->use_ldap_search): ?>
<tr bgcolor="<?php echo $default->dark_bg ?>">
  <td><a href="javascript:open_contacts_ldap_noaddy_win()"><img border="0" align="middle" src="<?php echo $default->graphics_url ?>/addressbook.gif" alt="*" height="18" width="18"></a></td>
  <td>
    <font size="2" face="<?php echo $default->font->face; ?>">
    <a href="javascript:open_contacts_ldap_noaddy_win('')">
    <?php echo $lang->contacts ?></a></font>
  </td>
</tr>
  <?php endif; ?>
<?php endif; ?>

<tr bgcolor="<?php echo $default->dark_bg ?>">
  <td><a href="folders.php3" target="impmain"><img border="0" align="middle" src="<?php echo $default->graphics_url ?>/folder.gif" alt="*" height="18" width="18"></a></td>
  <td>
    <font size="2" face="<?php echo $default->font->face; ?>">
    <a href="folders.php3" target="impmain">
    <?php echo $lang->folders ?></a></font>
  </td>
</tr>

<?php if ($default->use_db): ?>
<tr bgcolor="<?php echo $default->dark_bg ?>">
  <td><a href="prefs.php3" target="impmain"><img border="0" align="middle" src="<?php echo $default->graphics_url ?>/prefs.gif" alt="*" height="18" width="18"></a></td>
  <td>
    <font size="2" face="<?php echo $default->font->face; ?>">
    <a href="prefs.php3" target="impmain">
    <?php echo $lang->prefs ?></a></font>
  </td>
</tr>
<?php endif; ?>

<?php endif; ?>

<?php if (isset($default->faq_url) && $default->faq_url): ?>
<tr bgcolor="<?php echo $default->dark_bg ?>">
  <td><a href="<?php echo $default->faq_url ?>" target="_blank"><img border="0" align="middle" src="<?php echo $default->graphics_url ?>/help.gif" width="18" height="18" alt="*"></a></td>
  <td>
    <font size="2" face="<?php echo $default->font->face; ?>">
    <a href="<?php echo $default->faq_url ?>" target="_blank">
    <?php echo $lang->faq ?></a></font>
  </td>
</tr>
<?php endif; ?>

<?php if ($default->problem_reporting): ?>
<tr bgcolor="<?php echo $default->dark_bg ?>">
  <td><a href="<?php echo $default->horde_root_url ?>/problem.php3?return_url=<?php echo $default->root_url ?>/mailbox.php3" target="impmain"><img border="0" align="middle" src="<?php echo $default->graphics_url ?>/exclamation.gif" width="18" height="18" alt="*"></a></td>
  <td>
    <font size="2" face="<?php echo $default->font->face; ?>">
    <a href="<?php echo $default->horde_root_url ?>/problem.php3?return_url=<?php echo $default->root_url ?>/mailbox.php3" target="impmain">
    <?php echo $lang->problem ?></a></font>
  </td>
</tr>
<?php endif; ?>

<?php if ($menu == IMPMENU_MAIN): ?>
<tr><td colspan="2">&nbsp;</td></tr>
<tr bgcolor="<?php echo $default->dark_bg ?>">
  <td><a href="login.php3?reason=logout" target="impmain"><img border="0" align="middle" src="<?php echo $default->graphics_url ?>/logout.gif" width="18" height="18" alt="*"></a></td>
  <td>
    <font size="2" face="<?php echo $default->font->face; ?>">
    <a href="login.php3?reason=logout" target="impmain">
    <?php echo $lang->logout ?></a></font>
  </td>
</tr>
<?php endif; ?>

<?php if ($default->return_link): ?>
<tr>
 <td>
  <a href="<?php echo $default->horde_root_url ?>/login.php3" target="impmain"><img border="0" hspace="2" align="middle" src="<?php echo $default->graphics_url ?>/login.gif" width="18" height="18" alt="*"></a>
 </td>
 <td>
  <font size="2" face="<?php echo $default->font->face ?>"><a href="<?php echo $default->horde_root_url ?>/login.php3" target="impmain"><?php echo $lang->horde ?></a></font>
 </td>
</tr>
<?php endif; ?>


<?php
if ($extra_menus) {
    echo $extra_menus;
}
?>

<?php if ($default->sidebar->local_site_logo && $default->sidebar->logo): ?>
<tr>
 <td colspan="2">
  <img src="<?php echo $default->graphics_url . '/' . $default->sidebar->logo_url ?>" width=80 height=50 border=0 alt="[IMP logo]">
 </td>
</tr>
<?php endif; ?>

</table>
</td></tr></table>
