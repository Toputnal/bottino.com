<script language="JavaScript">
<!--

function Transfer(actID, form) {
  if (form == 1) {
    document.messages.targetMbox.value = document.messages.target1.options[document.messages.target1.selectedIndex].value;
  } else {
    document.messages.targetMbox.value = document.messages2.target2.options[document.messages2.target2.selectedIndex].value;
  }
  
  document.messages.actionID.value = actID;
  document.messages.submit();
}

function Submit(actID) {
  document.messages.actionID.value = actID;
  document.messages.submit();
}


//-->
</script>
