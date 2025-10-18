<?php
/*
The Actual calls to element includes and such are contained within
functions to prevent varaible collision in the main namespace.
*/
Function print_form() {
global $default;
global $lang;

$value      = $default->server;
$desc_text  = $lang->imap_server;
$size       = 50;
$name       = 'server';
$desc       = '';
include( './templates/setup/form_text_elem.inc' ); 

$value      = $default->from_server;
$desc_text  = $lang->from_address;
$size       = 50;
$name       = 'from_server';
$desc       = $lang->from_address_desc;
include( './templates/setup/form_text_elem.inc' ); 

$value      = $default->port;
$desc_text  = $lang->imap_port;
$size       = 10;
$name       = 'port';
$desc       = $lang->imap_port_desc;
include( './templates/setup/form_text_elem.inc' ); 

$form_subtitle = $lang->cyrus_imap_config;
?>
   <tr bgcolor="<?php echo $default->item_bg; ?>">
      <td colspan="2">
      <font size=+1><b><?php echo( $form_subtitle ); ?> :</b></font>
      </td>
   </tr>

<?php

$value      = $default->personal_folders;
$desc_text  = $lang->pers_folders;
$size       = 10;
$name       = 'personal_folders';
$desc       = $lang->pers_folders_desc;
include( './templates/setup/form_text_elem.inc' );


$form_subtitle = $lang->mail_folder_config;
?>
   <tr bgcolor="<?php echo $default->item_bg; ?>">
      <td colspan="2">
      <font size=+1><b><?php echo( $form_subtitle ); ?> :</b></font>
      </td>
   </tr>

<?php

$value      = $default->folders;
$desc_text  = $lang->folder_root;
$size       = 50;
$name       = 'folders';
$desc       = $lang->folder_root_desc;
include( './templates/setup/form_text_elem.inc' ); 

$value      = $default->use_imap_subscribe;
$desc_text  = $lang->use_imap_sub;
$size       = 50;
$name       = 'use_imap_subscribe';
$desc       = '';
include( './templates/setup/form_true_false_elem.inc' ); 

$value      = $default->show_dotfiles;
$desc_text  = $lang->show_dotfiles;
$size       = 50;
$name       = 'show_dotfiles';
$desc       = $lang->show_dotfiles_desc;
include( './templates/setup/form_true_false_elem.inc' );

$value      = $default->save_sent_mail; 
$desc_text  = $lang->save_sent;
$size       = 50;
$name       = 'save_sent_mail';
$desc       = '';
include( './templates/setup/form_true_false_elem.inc' );


}

$form_subtitle = $lang->mail_server_config;
include( './templates/setup/stub_form.inc' );

?>
