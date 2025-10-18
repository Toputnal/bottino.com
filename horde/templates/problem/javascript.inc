<script language="JavaScript">
<!--

    // Check all of the main form fields to make sure they are filled in
function submit(n) {

  if (n.message.value == '') {
      alert('<?php echo $lang->alert_need_text ?>');
      n.message.focus();
      return false;
   }
   
   return true;
}


//-->
</script>
