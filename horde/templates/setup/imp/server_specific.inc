<?php
/*
The Actual calls to element includes and such are contained within
functions to prevent varaible collision in the main namespace.
*/

Function print_form() {
global $default;
global $lang;

$value      = $default->localhost;
$desc_text  = $lang->local_server;                          /* desc_text */
$size       = 30;                                           /* size */
$name       = 'localhost';                                  /* elem name */
$desc       = $lang->local_server_info;                     /* Elem desc */
include( './templates/setup/form_text_elem.inc' ); 
}

$form_subtitle = $lang->server_specific;
include( './templates/setup/stub_form.inc' );

?>
