<?php
/*
The Actual calls to element includes and such are contained within
functions to prevent varaible collision in the main namespace.
*/
Function print_form() {
global $default;
global $lang;

$value      = $default->lang;
$desc_text  = $lang->language_type;
$name       = 'language';
$desc       = '';

$possible         = Array();
$possible_vals    = Array();

$possible[]       = $lang->english;
$possible_vals[]  = 'en';
$possible[]       = $lang->brazilian_portuguese;
$possible_vals[]  = 'pt-BR';
$possible[]       = $lang->german; 
$possible_vals[]  = 'de';
$possible[]       = $lang->french; 
$possible_vals[]  = 'fr';
$possible[]       = 'Italian'; /* no translation for most languages */
$possible_vals[]  = 'it';
$possible[]       = $lang->slovak; 
$possible_vals[]  = 'sk';

include( './templates/setup/form_multiselect_elem.inc' ); 

}


$form_subtitle = $lang->language_config;
include( './templates/setup/stub_form.inc' );

?>
