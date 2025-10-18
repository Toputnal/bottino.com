<?php

/* set theme colors */
$default->dark_bg                   = '#002266';
$default->light_bg                  = '#e9e9e9';

$default->font->face                = 'Geneva,Arial,Helvetica';
$default->text_on_light->color      = '#000000';
$default->text_on_light->face       = $default->font->face;
$default->text_on_dark->color       = '#ffffff';
$default->text_on_dark->face        = $default->font->face;

$default->light_theme->bg_color            = $default->light_bg;
$default->light_theme->text_color          = $default->text_on_light->color;
$default->light_theme->link_color          = '#0000ff';
$default->light_theme->vlink_color         = '#0000aa';
$default->light_theme->alink_color         = '#0000ff';

$default->dark_theme->bg_color         = $default->dark_bg;
$default->dark_theme->text_color       = $default->text_on_dark->color;
$default->dark_theme->link_color       = '#e0e0e0';
$default->dark_theme->vlink_color      = '#dddddd';
$default->dark_theme->alink_color      = '#ffffff';

$default->logo                 		= false; 
$default->logo_url             		= '';
$default->local_site_logo      		= false;
$default->local_site_logo_url  		= '';

?>
