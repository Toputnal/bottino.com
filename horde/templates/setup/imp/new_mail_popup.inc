<?php
/*
The Actual calls to element includes and such are contained within
functions to prevent varaible collision in the main namespace.
*/
Function print_form() {
global $default;
global $lang;

$value      = $default->newmail_popup;
$desc_text  = $lang->new_popup;
$name       = 'newmail_popup';
$desc       = $lang->new_popup_desc;
include( './templates/setup/form_true_false_elem.inc' ); 

$value      = $default->refresh_delay;
$desc_text  = $lang->refresh_delay;
$name       = 'refresh_delay';
$desc       = $lang->refresh_delay_desc;
$size       = 50;
include( './templates/setup/form_text_elem.inc' ); 

}

$form_subtitle = $lang->new_mail_config;
include( './templates/setup/stub_form.inc' );

?>
