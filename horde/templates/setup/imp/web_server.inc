<?php
/*
The Actual calls to element includes and such are contained within
functions to prevent varaible collision in the main namespace.
*/
Function print_form() {
global $default;
global $lang;

$value      = $default->root_url;
$desc_text  = $lang->root_url;
$size       = 50;
$name       = 'root_url';
$desc       = $lang->root_url_desc;
include( './templates/setup/form_text_elem.inc' ); 

$value      = $default->graphics_url;
$desc_text  = $lang->graphics_url;
$size       = 50;
$name       = 'graphics_url';
$desc       = $lang->graphics_url_desc;
include( './templates/setup/form_text_elem.inc' ); 


$value      = './templates';

}

$form_subtitle = $lang->web_serv_config;
include( './templates/setup/stub_form.inc' );

?>
