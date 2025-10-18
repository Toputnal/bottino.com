<?php
/*
The Actual calls to element includes and such are contained within
functions to prevent varaible collision in the main namespace.
*/
Function print_form() {
global $default;
global $lang;

$value      = $default->user_change_server;
$desc_text  = $lang->change_server;
$name       = 'user_change_server';
$desc       = $lang->change_server_desc;
include( './templates/setup/form_true_false_elem.inc' ); 

$value      = $default->user_change_folder;
$desc_text  = $lang->change_folder;
$name       = 'user_change_folder';
$desc       = $lang->change_folder_desc;
include( './templates/setup/form_true_false_elem.inc' ); 

$value      = $default->user_change_from;
$desc_text  = $lang->change_from;
$name       = 'user_change_from';
$desc       = $lang->change_from_desc;
include( './templates/setup/form_true_false_elem.inc' );

$value      = $default->user_change_fullname;
$desc_text  = $lang->change_fullname;
$name       = 'user_change_fullname';
$desc       = $lang->change_fullname_desc;
include( './templates/setup/form_true_false_elem.inc' ); 

$value      = $default->use_ldap_search;
$desc_text  = $lang->use_ldap;
$name       = 'use_ldap_search';
$desc       = $lang->use_ldap_desc;
include( './templates/setup/form_true_false_elem.inc' );

$value      = $default->user_use_addressbook;
$desc_text  = $lang->use_addy;
$name       = 'user_use_addressbook';
$desc       = $lang->use_addy_desc;
include( './templates/setup/form_true_false_elem.inc' ); 
}

$form_subtitle = $lang->user_ability_config;
include( './templates/setup/stub_form.inc' );

?>
