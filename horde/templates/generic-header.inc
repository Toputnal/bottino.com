<html>
<head>
<?php if (isset($title)) echo "<title>$title</title>"; ?>
<?php if (isset($refresh) && $refresh) echo "<meta http-equiv=\"refresh\" content=\"", $default->refresh_delay, "\">"; ?>
<?php if (isset($charset)) echo "<meta http-equiv=\"Content-Type\" content=\"text/html; charset=$charset\">"; ?>
</head>

<?php
   if (isset($dark_theme) && $dark_theme) { $default->dark_theme->generate_body(); } 
   else { $default->light_theme->generate_body(); }
?>
