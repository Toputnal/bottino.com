<HTML>
    <HEAD>
      <TITLE>Horde</TITLE>
    </HEAD>

<frameset rows="50,*" frameborder="no" border=0>
   
  <frameset cols="250,*" frameborder="no" border=0>
      <frame name="impfolder"
         src="<?php echo $default->imp_root ?>/menu.php3?menu=999"
         scrolling="no"
      >
      <frame name="impstatus"
         src="<?php echo $default->imp_root ?>/status.php3"
         scrolling="no"
      >
   </frameset>
    
  
    <frameset rows="100%" cols="130,*"name="imp">
      <frame name="impmenu"
        src="<?php echo $default->imp_root ?>/menu.php3"
      >
      <frame name="impmain"
        src="<?php echo $default->imp_root ?>/mailbox.php3?horde_frames="
      >
    </frameset>

  </frameset>


</HTML>
