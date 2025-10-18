<?php
/*
The Actual calls to element includes and such are contained within
functions to prevent varaible collision in the main namespace.
*/
Function print_form() {
global $default;
global $lang;

$value      = unserialize( urldecode( $default->path_to_sendmail ) );
$desc_text  = $lang->sendmail;
$size       = 50;
$name       = 'path_to_sendmail';
$desc       = '';
if ( $value[ 0 ] != '[ NOT FOUND ]' && count( $value ) != 0 ) {
include( './templates/setup/form_multiselect_elem.inc' );
} else {
if ( $value[ 0 ] == '[ NOT FOUND ]' ) {
   $value = '[ NOT FOUND ]';
} else {
   $value = $default->path_to_sendmail;
}
include( './templates/setup/form_text_elem.inc' ); 
}


$value      = unserialize( urldecode( $default->path_to_ispell ) ) ;
$desc_text  = $lang->ispell;
$size       = 50;
$name       = 'path_to_ispell';
$desc       = '';
if ( $value[ 0 ] != '[ NOT FOUND ]' && count( $value ) != 0 ) {
include( './templates/setup/form_multiselect_elem.inc' );
} else {
if ( $value[ 0 ] == '[ NOT FOUND ]' ) {
   $value = '[ NOT FOUND ]';
} else {
   $value = $default->path_to_ispell;
}
include( './templates/setup/form_text_elem.inc' ); 
}

$value      = unserialize( urldecode( $default->path_to_mswordview ) ) ;
$desc_text  = $lang->mswordview;
$size       = 50;
$name       = 'path_to_mswordview';
$desc       = '';
if ( $value[ 0 ] != '[ NOT FOUND ]' && count( $value ) != 0 ) {
include( './templates/setup/form_multiselect_elem.inc' );
} else {
if ( $value[ 0 ] == '[ NOT FOUND ]' ) {
   $value = '[ NOT FOUND ]';
} else {
   $value = $default->path_to_mswordview;
}
include( './templates/setup/form_text_elem.inc' ); 
}

$value      = unserialize( urldecode( $default->path_to_tar ) ) ;
$desc_text  = $lang->gnu_tar;
$size       = 50;
$name       = 'path_to_tar';
$desc       = '';
if ( $value[ 0 ] != '[ NOT FOUND ]' && count( $value ) != 0 ) {
include( './templates/setup/form_multiselect_elem.inc' );
} else {
if ( $value[ 0 ] == '[ NOT FOUND ]' ) {
   $value = '[ NOT FOUND ]';
} else {
   $value = $default->path_to_tar;
}
include( './templates/setup/form_text_elem.inc' ); 
}

}

$form_subtitle = $lang->external_config;
include( './templates/setup/stub_form.inc' );


?>
