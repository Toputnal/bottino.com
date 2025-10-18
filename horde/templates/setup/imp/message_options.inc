<?php
/*
The Actual calls to element includes and such are contained within
functions to prevent varaible collision in the main namespace.
*/
Function print_form() {
global $default;
global $lang;

$value      = $default->append_header;
$desc_text  = $lang->pre_header;
$name       = 'append_header';
$desc       = $lang->pre_header_desc;
include( './templates/setup/form_true_false_elem.inc' ); 

$value      = $default->append_trailer;
$desc_text  = $lang->app_trailer;
$name       = 'append_trailer';
$desc       = $lang->app_trailer_desc;
include( './templates/setup/form_true_false_elem.inc' ); 

$value      = $default->text_parts_inline;
$desc_text  = $lang->view_mime;
$name       = 'text_parts_inline';
$desc       = $lang->view_mime_desc;
include( './templates/setup/form_true_false_elem.inc' );



}

$form_subtitle = $lang->message_config;
include( './templates/setup/stub_form.inc' );

?>
