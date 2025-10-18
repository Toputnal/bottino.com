<?php

/*
 
 File: compose.php3
 $Author: mhardy $
 $Revision: 1.170.4.25 $
 $Date: 1999/07/30 01:26:51 $
 
 IMP: Copyright 1999 Charles J. Hagenbuch <chuck@horde.org>
 
 You should have received a copy of the GNU Public
 License along with this package; if not, write to the
 Free Software Foundation, Inc., 59 Temple Place - Suite 330,
 Boston, MA 02111-1307, USA.
 
 */


/* format a from: address correctly based on all relevant factors... */
function get_from($user, $server) {
   global $default, $from;
   
   if ($default->user_change_fullname || $default->use_db) {
      $name = imp_get_fullname($user, $server);
   }
   if (!isset($name) || !$name) $name = '';
   
   if (!isset($from) || !$from || !$default->user_change_from) { 
      $from = '';
      if ($name) {
	 $from  = $name;
	 $from .= ' <';
      }
      $from .= get_barefrom($user, $server);
      if ($name) {
	 $from .= '>'; 
      }
   }
   
   return $from;
}

/* Obtain the date offset. Thanks to Javier Kohen <jkohen@tough.com>
 * for fixing this for wrap-around
 */
function gm_offset() {
    $date = date('H');
    $gmdate = gmdate('H');
    /* Adjust for wrap-around, the difference can't be more than 12 hours.
     * AFAIK, -1200 is invalid, the correct one is +1200 (ie: at New Zealand).
     */
    if ($gmdate + 12 < $date) {
	$gmdate += 24;
    } else if ($date + 12 <= $gmdate) {
	$date += 24;
    }
    $offset = $date - $gmdate;
    if ($offset >= 0) {
	return sprintf("+%02d", $offset) . "00";
    } else {
	return sprintf("-%02d", -$offset) . "00";
    }
}


// if $id=2.1, returns $structure->parts[1]->parts[0]
function partFromId ($structure, $id) {
  $res = $structure;
  if (isset($res->parts[0])) {
    $piece = explode('.', $id);
    $num = count($piece);
    $ind = 0;
    // echo "<b>id=$id nbniv=$num</b>";
    $j = 0;
    while ($j < $num) {
      $ind = $piece[$j]-1;
      // echo "<b> piece $ind</b>";
      $res = $res->parts[$ind];
      $j++;
    }
  }
  return $res;
}

/* add the attachments to the message in the case of a forward with attachments */
function attach_files ($part, $ref) {
  global $msg, $bodypart, $mailbox, $mbox,  $index, $default, $lang, $textpart, $server, $port, $user, $pass, $attachments_name, $attachments_size, $attachments_file, $attachments_type, $total_size;
  
  $num_parts = count($part->parts);
  for ($j=1; $j<$num_parts; $j++) {
    if (strlen($ref) == 0)
      $aref = '' . ($j+1);
    else
      $aref = $ref . '.' . ($j+1);
    if (isset($part->parts[$j])) {
      $p = $part->parts[$j];
      if (isset($p->parts[0]))
	$msg = attach_files($p,$aref,$msg);
    }
    else {
      $p = $part;
    }
    $mime = new mime_part_data;
    $mime->set_imap_data($mailbox, $index, $aref);
    $mime->parse($p);
    
    $file_upload_name = $mime->name;
    $file_upload_size = $mime->size;
    $file_upload_type = $mime->type_text . '/' . $mime->subtype;
    $file_upload = $aref;
    
    if (isset($attachments_name) && !is_array($attachments_name)) { $attachments_name = array($attachments_name); }
    if (isset($attachments_size) && !is_array($attachments_size)) { $attachments_size = array($attachments_size); }
    if (isset($attachments_file) && !is_array($attachments_file)) { $attachments_file = array($attachments_file); }
    if (isset($attachments_type) && !is_array($attachments_type)) { $attachments = array($attachments_type); }
    
    $attachments_name[] = $file_upload_name;
    $attachments_size[] = $file_upload_size;
    $attachments_file[] = $index . "-" . $file_upload . ".mime";
    $attachments_type[] = $file_upload_type;
    $total_size = 0;
    
    for ($i=0; $i<count($attachments_size); $i++) {
      $total_size += $attachments_size[$i];
    }
  }
}

$need_horde_db = 1;
$db_lib_loaded = 0;
if (!defined("HORDE_LIB")) include ('../lib/horde.lib');
require ('./lib/imp.lib');                   /* IMPlib is the IMP function library  */
require ('./config/defaults.php3');          /* Defaults configuration file         */
require ('../config/horde.php3');

/* Html styles configuration */
require('./config/html.php3');
/* include mime and language configuration */
require('./config/mime.php3');

require ('../lib/mime.lib');                  /* Mime lib for composing mime messages */
require ('./lib/mimetypes.lib');
$language = select_lang();
require ("./locale/$language/compose.lang");
require ("./locale/local/compose.lang");
$help_file = 'compose.help';
require ("./locale/defines/$help_file");

/* Setup the this_client object */
$this_client = new WebClient;
$Check_Client = true;
caching_headers($Check_Client);
error_reporting($default->error_level);      /* set error level from imp.lib   */

/* Adjust the form element sizes for the appropriate screen size */
if ($default->screen_size == 'small') {
  $smresize = 0.7;
  $bgresize = 0.5;
} else if ($default->screen_size == 'large') {
  $smresize = 1;
  $bgresize = 1;
}
$default->compose_headers_size = $default->compose_headers_size * $smresize;
$default->compose_attach_size = $default->compose_attach_size * $smresize;
$default->compose_body_cols = $default->compose_body_cols * $smresize;
$default->compose_body_rows = $default->compose_body_rows * $bgresize;

/* send headers to ensure that the page will reload correctly. */
/* caching_headers(); */

$session = create_session_object();
$user    = $session->get_user();
$pass    = $session->get_password();
$server  = $session->get_server();
$port    = $session->get_port();
$folders = $session->get_folder();
if (!isset($mailbox)) { $mailbox = 'INBOX'; }
$get_sig = true;

/* login */
$mbox = validate_login($server, $port, $mailbox, $user, $pass);

/* array to translate string actions into the appropriate integer ID */
if (!$this_client->lynx) {
   $actions[$lang->button_send]          = SEND_MESSAGE;
} else {
   $actions['[ ' . $lang->button_send . ' ]']          = SEND_MESSAGE;
}
$actions[$lang->button_attach]        = ADD_ATTACHMENT;
$actions[$lang->button_delete_attach] = DELETE_ATTACHMENT;
$actions[$lang->button_bounce]        = BOUNCE_MESSAGE;

/* doctype */
require("$default->include_dir/doctype.inc");

/* Run through action handlers */

if (isset($actionID)) {
   /* translate non-int values into the correct int */
   if (strcspn($actionID, '0123456789')) { $actionID = $actions[$actionID]; }
   
   switch ($actionID) {
    case NO_ACTION:
      /* don't want it to hit the IMAP server here - nuke the refresh */
      unset($default->refresh_delay);
      status($lang->status_composition);
      $ACTION_TEXT = $lang->status_composition;
      break;

   case COMPOSE:
       if(isset($to)) {
	   $to = chop(htmlspecialchars($to));
       }
       if(isset($subject)) {
	   $subject = chop(htmlspecialchars($subject));
       }
       $ACTION_TEXT = $lang->action_compose;
       break;

      
    case MAILTO:
      if ($mailbox && $index && $bodypart) {
	 if (!isset($to)) {
	    $h = @imap_header($mbox, imap_msgno($mbox, $index));
	    if ($h->reply_toaddress)
	      $to = chop(htmlspecialchars(decode_mime_string($h->reply_toaddress)));
	    else
	      $to = chop(htmlspecialchars(decode_mime_string($h->fromaddress))); 
	 }
	 $ACTION_TEXT = $lang->action_compose;
      }
      break;
      
    case REPLY:
      if ($mailbox && $index && $bodypart) {
	 $h = imap_header($mbox, imap_msgno($mbox, $index));
	 
	 /* Set the message_id and references headers */
	 if (isset($h->message_id)) {
	     $in_reply_to = chop(htmlspecialchars($h->message_id));
	     if (isset($h->references)) {
		 $references = chop(htmlspecialchars($h->references)) . " " . $in_reply_to;
	     } else {
		 $references = $in_reply_to;
	     }
	 } else {
	     $in_reply_to = '';
	     $references = '';
	 }
	 
	 if (isset($h->reply_toaddress)) { $to = chop(htmlspecialchars(decode_mime_string($h->reply_toaddress))); }
	 else if (isset($h->fromaddress)) { $to = chop(htmlspecialchars(decode_mime_string($h->fromaddress))); }
	 else $to = '';
	 
	 if (isset($h->fromaddress)) $qfrom = chop(htmlspecialchars(decode_mime_string($h->fromaddress)));
	 else $qfrom = '&lt;&gt;';
	 
	 $msg  = htmlspecialchars(wrap_message(imap_fetchbody($mbox, $index, $bodypart, FT_UID), 75, "\n> "));
	 if ($qprint_msg = imap_qprint($msg)) {
	   $msg = $qprint_msg;
	 }
	 $msg  = $lang->quoting_string . ' ' . $qfrom . ":\n\n&gt; $msg\n";
	 
	 if (isset($h->subject) && (strtolower(substr(trim(decode_mime_string($h->subject)), 0, 3)) != 're:')) $subject = 'Re: ' . chop(htmlspecialchars(decode_mime_string($h->subject)));
	 else if (isset($h->subject)) $subject = chop(htmlspecialchars(decode_mime_string($h->subject)));
	 else $subject = 'Re: ';
	 
	 $ACTION_TEXT = $lang->action_reply . ' ' . chop(htmlspecialchars($subject));
      }
      break;
      
    case REPLY_ALL:
      if ($mailbox && $index && $bodypart) {
	 $h = imap_header($mbox, imap_msgno($mbox, $index));

	 /* Set the message_id and references headers */
	 if (isset($h->message_id)) {
	     $in_reply_to = chop(htmlspecialchars($h->message_id));
	     if(isset($h->references)) {
		 $references = chop(htmlspecialchars($h->references)) . " " . $in_reply_to;
	     } else {
		 $references = $in_reply_to;
	     }
	 } else {
	     $in_reply_to = '';
	     $references = '';
	 }
	 
	 if ($h->reply_toaddress) {
	   $reply = chop(htmlspecialchars(decode_mime_string($h->reply_toaddress)));
	 } else {
	   $reply = chop(htmlspecialchars(decode_mime_string($h->fromaddress)));
	 }
	 
	 /* build up the reply to all addresses */
	 if ($reply != chop(htmlspecialchars(decode_mime_string($h->fromaddress)))) {
	   $to = $reply . ',' . chop(htmlspecialchars(decode_mime_string($h->fromaddress)));
	 }
	 else {
	   $to = $reply;
	 }
	 if ($reply != chop(htmlspecialchars(decode_mime_string($h->toaddress)))) {
	   $cc = chop(htmlspecialchars(decode_mime_string($h->toaddress)));
	   if (isset($h->ccaddress)) {
	     $cc .= ',' . chop(htmlspecialchars(decode_mime_string($h->ccaddress)));
	   }
	 } else if ($isset($h->ccaddress)) {
	   $cc = chop(htmlspecialchars(decode_mime_string($h->ccaddress)));
	 }
	 
	 if (isset($h->bccaddress)) {
	   $bcc = chop(htmlspecialchars(decode_mime_string($h->bccaddress)));
	 }
	 
	 $msg  = htmlspecialchars(wrap_message(imap_fetchbody($mbox, $index, $bodypart, FT_UID), 75, "\n> "));
	 if ($qprint_msg = imap_qprint($msg)) {
	   $msg = $qprint_msg;
	 }
	 $msg  = $lang->quoting_string . ' ' . chop(htmlspecialchars(decode_mime_string($h->fromaddress))) . ":\n\n&gt; $msg";
	 $msg .= "\n";
	 
	 if (isset($h->subject) && strtolower(substr(trim(decode_mime_string($h->subject)), 0, 3)) != 're:') $subject = 'Re: ' . chop(htmlspecialchars(decode_mime_string($h->subject)));
	 else if (isset($h->subject)) $subject = chop(htmlspecialchars(decode_mime_string($h->subject)));
	 else $subject = '';
	 
	 $ACTION_TEXT = $lang->action_reply_all . ' ' . chop(htmlspecialchars(decode_mime_string($subject)));
	 
      }
      break;
      
    case FORWARD:
      if ($mailbox && $index && $bodypart) {
	 $h = imap_header($mbox, imap_msgno($mbox, $index));
	 if (isset($h->fromaddress)) {
	   $message_source = chop(htmlspecialchars(decode_mime_string($h->fromaddress)));
	 }
	 $barefrom = get_barefrom($user, $server);
	 $from = get_from($user, $server);
	 
	 $msg  = "\n" . $lang->forwarded_from($message_source) . "\n";
	 
	 if (isset($h->date) && $h->date) { $msg .= 'Date: ' . chop(htmlspecialchars(decode_mime_string($h->date))) . "\n"; }
	 if (isset($h->fromaddress) && $h->fromaddress) { $msg .= 'From: ' . chop(htmlspecialchars(decode_mime_string($h->fromaddress))) . "\n"; }
	 if (isset($h->reply_toaddress) && $h->reply_toaddress) { $msg .= 'Reply-To: ' . chop(htmlspecialchars(decode_mime_string($h->reply_toaddress))) . "\n"; }
	 if (isset($h->subject) && $h->subject) { $msg .= 'Subject: ' . chop(htmlspecialchars(decode_mime_string($h->subject))) . "\n"; }
	 if (isset($h->toaddress) && $h->toaddress) { $msg .= 'To: ' . chop(htmlspecialchars(decode_mime_string($h->toaddress))) . "\n"; }
	 $msg .= "\n";
	 $msg .= htmlspecialchars(wrap_message(imap_fetchbody($mbox, $index, $bodypart, FT_UID)));
	 $msg .= "\n----- " . $lang->forward_end_string . " -----\n";
	 if ($qprint_msg = imap_qprint($msg)) {
	   $msg = $qprint_msg;
	 }

	 if (isset($h->subject)) {
	   $subject = $lang->fwd_string . ' ' . chop(htmlspecialchars(decode_mime_string($h->subject)));
	   $ACTION_TEXT = $lang->action_forward . ' ' . chop(htmlspecialchars(decode_mime_string($h->subject)));
	 } else {
	   $subject = $lang->fwd_string;
	   $ACTION_TEXT = $lang->action_forward;
	 }
      }
      $structure = @imap_fetchstructure($mbox, imap_msgno($mbox, $index));
      if (count($structure->parts) > 1) {
	attach_files($structure, '');
      }
      break;
      
    case BOUNCE_MESSAGE:
      if ($mailbox && $index && $to) {
	 
	 $h = imap_header($mbox, imap_msgno($mbox, $index));
	 $barefrom = get_barefrom($user, $server);
	 
	 if (isset($h->fromaddress)) {
	   $from = decode_mime_string($h->fromaddress);
	 } else $from = '';
	 if (isset($h->subject)) {
	   $subject = decode_mime_string($h->subject);
	 } else $subject = '';
	 
	 /* get the MIME headers if there are any */
	 $header = @imap_fetchheader($mbox, imap_msgno($mbox, $index));
	 $hdrs = '';
	 if (eregi("(MIME.*)", $header, $regs)) {
	     $hdrs .= "$regs[0]\n";
	 } else {
	     $hdrs .= "MIME-Version: unknown\n";
	 }
	 if (eregi("(Content-Type.*)", $header, $regs)) {
	     $hdrs .= "$regs[0]\n";
	 } else {
	     $hdrs .= "Content-Type: unknown\n";
	 }
	 if (eregi("(subject.*)", $header, $regs)) {
	     $hdrs .= "$regs[0]\n";
	 } else {
	   $hdrs .= "Subject: unknown\n";
	 }
	 /* end of MIME headers */
	 
	 $msg = imap_body($mbox, $index, FT_UID);
	 
	 if (mailfrom($to, $from, $barefrom, $subject, $hdrs, $msg)) {
	    status($lang->status_bounce_success);
	    
	    if (!$this_client->lynx) {
	       echo '<script language="JavaScript">self.close();</script></body></html>';
	    } else {
	       include('./mailbox.php3');
	    }
	    exit;
	 }
	 
	 unset($to);
	 unset($subject);
	 unset($msg);
	 unset($from);
	 unset($barefrom);
	 unset($hdrs);
	 unset($h);
      }
      break;
      
    case SEND_MESSAGE:
      
      if (isset($is_reply) && isset($index) && isset($mailbox) && $is_reply) {
	 imap_reopen($mbox, "{$server:$port}$mailbox");
	 imap_setflag_full($mbox, $index, '\\ANSWERED', SE_UID);
	 imap_reopen($mbox, "{$server:$port}$mailbox", OP_READONLY);
      }
      
      if (isset($attachments_name) && !is_array($attachments_name)) { $attachments = array($attachments_name); }
      if (isset($attachments_size) && !is_array($attachments_size)) { $attachments = array($attachments_size); }
      if (isset($attachments_file) && !is_array($attachments_file)) { $attachments = array($attachments_file); }
      if (isset($attachments_type) && !is_array($attachments_type)) { $attachments = array($attachments_type); }
      
      if ($to && $message) {
	 $message = str_replace("\r\n", "\n", $message);
	 /* somehow need to verify email addresses */
	 
	 $mime = new mime_message;
	 $mime->init($message);
	 
	 $text_part = new mime_part;
	 $text_part->type = 'text';
	 $text_part->subtype = 'plain';
	 $text_part->contents = $message;
         /* add footer to text_part */
         if ($default->append_trailer) {
	    $config_trailer = "\n" . implode(@file('./config/trailer.txt'), '');
	    $config_trailer = set_env_in_string($config_trailer);
	    $text_part->contents .= $config_trailer;
         }
	 $text_part->setEncoding();
	 $mime->add_begin_part($text_part);
	 
	 if (count($attachments_name) > 0) {
	   for ($i = 0; $i < count($attachments_name)-1; $i++) {
	     /* read it from the filesystem if its a normal attachment */
	     if (!ereg(".mime$", $attachments_file[$i])) {
	       $fd = fopen ($attachments_file[$i], 'r');
	       $contents = fread($fd, $attachments_size[$i]);
	       fclose($fd); 
	       unlink($attachments_file[$i]);
	     } else {
	       /* fetch it from the mail message if its a forwarded attachment */
	       ereg("(.*)-(.*).mime", $attachments_file[$i], $regs);
	       $message_index = $regs[1];
	       $message_part = $regs[2];
	       $forwarded_mime = new mime_part_data;
	       $mime_structure = imap_fetchstructure($mbox, imap_msgno($mbox, $message_index));
	       $part_structure = partFromId($mime_structure, $message_part);
	       $forwarded_mime->parse($part_structure);
	       $contents = imap_fetchbody($mbox, $message_index, $message_part, FT_UID);
	       if ($forwarded_mime->encoding == 3)
		 $contents = imap_base64($contents);
	       else if ($forwarded_mime->encoding == 4 && ($qprint_msg = imap_qprint($contents)))
		 $contents = $qprint_msg;
	     }
	     
	     $file_part = new mime_part;
	     
	     /* some browsers do not send mime type */
	     if (strcmp($attachments_type[$i], '')) { 
	       $file_part->parse_full_type($attachments_type[$i]);
	     } else { 
	       $file_part->parse_full_type('application/octet-stream');
	     }
	     
	     $file_part->name = $attachments_name[$i];
	     
	     /* if the type is text, we shouldn't base64 it */
	     if($file_part->type == 'text') {
	       $file_part->contents = $contents;
	     } else {
	       $file_part->transfer_encoding = 'base64';
	       $file_part->contents = chunk_split(base64_encode($contents), 73, "\n") . "\n";
	     }
	     $mime->add_middle_part($file_part);
	   }
	   
	   $i = count($attachments_name)-1;
	   
	   /* read it from the filesystem if its a normal attachment */
	   if (!ereg(".mime$", $attachments_file[$i])) {
	     $fd = fopen ($attachments_file[$i], 'r');
	     $contents = fread($fd, $attachments_size[$i]);
	     fclose($fd); 
	     unlink($attachments_file[$i]);
	   } else {
	     /* fetch it from the mail message if its a forwarded attachment */
	     ereg("(.*)-(.*).mime", $attachments_file[$i], $regs);
	     $message_index = $regs[1];
	     $message_part = $regs[2];
	     $forwarded_mime = new mime_part_data;
	     $mime_structure = imap_fetchstructure($mbox, imap_msgno($mbox, $message_index));
	     $part_structure = partFromId($mime_structure, $message_part);
	     $forwarded_mime->parse($part_structure);
	     $contents = imap_fetchbody($mbox, $message_index, $message_part, FT_UID);
	     if ($forwarded_mime->encoding == 3)
	       $contents = imap_base64($contents);
	     elseif ($forwarded_mime->encoding == 4 && ($qprint_msg = imap_qprint($contents)))
	       $contents = $qprint_msg;
	   }
	   
	   $file_part = new mime_part;
	   
	   /* some browsers do not send mime type */
	   if (strcmp($attachments_type[$i], '')) { 
	     $file_part->parse_full_type($attachments_type[$i]);
	   } else { 
	     $file_part->parse_full_type('application/octet-stream');
	   }
	   
	   $file_part->name = $attachments_name[$i];
	   
	   /* if the type is text, we shouldn't base64 it */
	   if ($file_part->type == 'text') {
	     $file_part->contents = $contents;
	   } else {
	     $file_part->transfer_encoding = "base64";
	     $file_part->contents = chunk_split(base64_encode($contents)) . "\n";
	   }
	   $mime->add_end_part($file_part);
	 }
	 
	 $msg = $mime->generate();
	 $barefrom = get_barefrom($user, $server);
	 $from = get_from($user, $server);
	 
	 $hdrs = "Reply-To: $from\n";
	 if ($cc != '') { $hdrs .= "Cc: $cc\n"; }
         if ($bcc != '') { $hdrs .= "Bcc: $bcc\n"; }
	 
	 if (isset($references)) { $hdrs .= "References: $references\n"; }
	 if (isset($in_reply_to)) { $hdrs .= "In-Reply-To: $in_reply_to\n"; }
	 
	 $hdrs .= $mime->header();
	 
	 $hdrs .= 'User-Agent: IMP/PHP3 Imap webMail Program ' . IMP_VERSION;
	 $hdrs .= "\n";
	 
	 if (mailfrom($to, $from, $barefrom, $subject, $hdrs, $msg)) {
	    status($lang->status_send_success);
	    
	    if ($default->save_sent_mail) {
	       $fcc  = 'Date: ' . date("D, d M Y H:i:s ") . gm_offset() . "\n";
	       $fcc .= 'To: ' . $to . "\n";
	       $fcc .= "From: $from\n";
	       $fcc .= 'Subject: ' . $subject . "\n";
	       $fcc .= $hdrs;
	       $fcc .= "\n";
	       $fcc .= $msg;
	       
	       $preamble = $folders.$default->personal_folders;
	       
	       if (!imap_listmailbox($mbox, "{$server:$port}", "$preamble$default->sent_mail")) {
		   @imap_createmailbox($mbox, "{$server:$port}$preamble$default->sent_mail");
		   if ($default->use_imap_subscribe) {
		      @imap_subscribe($mbox, "{$server:$port}$preamble$default->sent_mail");
		   }
		   imp_reload_frame('impfolder', 'select.php3');
	       }
	       $fcc = str_replace("\n", "\r\n", $fcc);
	       if (!(@imap_append($mbox, "{$server:$port}$preamble"."$default->sent_mail", $fcc, '\\Seen'))) {
		  status($lang->status_send_save_error . $default->sent_mail);
	       }
	    }
	    
	    if (!$this_client->lynx) {
	      echo '<script language="JavaScript">self.close();</script></body></html>';
	    } else {
	      include ('./mailbox.php3');
	    }
	    
	    exit;
	 }
      }
      break;
      
    case ADD_ATTACHMENT:
      
      if (isset($attachments_name) && !is_array($attachments_name)) { $attachments_name = array($attachments_name); }
      if (isset($attachments_size) && !is_array($attachments_size)) { $attachments_size = array($attachments_size); }
      if (isset($attachments_file) && !is_array($attachments_file)) { $attachments_file = array($attachments_file); }
      if (isset($attachments_type) && !is_array($attachments_type)) { $attachments = array($attachments_type); }
      
      if ($file_upload_size > 0) {
	 $attachments_name[] = $file_upload_name;
	 $attachments_size[] = $file_upload_size;
	 $attachments_file[] = $file_upload . '.att';
	 
	 if (isset ($file_upload_type)) {
	    $attachments_type[] = $file_upload_type;
	 } else {
	    $attachments_type[] = '';
	 }
	 
	 $total_size = 0;
	 
	 for ($i = 0; $i < count($attachments_size); $i++) {
	    $total_size += $attachments_size[$i];
	 }
	 
	 copy ($file_upload, $file_upload . '.att');
	 $msg = $message;
      }
      
      $ACTION_TEXT = $lang->action_add_attach;
      $get_sig = false;
      break;
      
    case DELETE_ATTACHMENT:
      
      if (isset($attachments_name) && !is_array($attachments_name)) { $attachments = array($attachments_name); }
      if (isset($attachments_size) && !is_array($attachments_size)) { $attachments = array($attachments_size); }
      if (isset($attachments_file) && !is_array($attachments_file)) { $attachments = array($attachments_file); }
      if (isset($attachments_type) && !is_array($attachments_type)) { $attachments = array($attachments_type); }
      if (isset($delattachments) && !is_array($delattachments)) { $indices = array($delattachments); }
      
      if ($delattachments) {
	 for ($i = 0; $i < count ($delattachments); $i++) {
	    for ($j = 0; $j < count ($attachments_file); $j++) {
	       if (strcmp($delattachments[$i], $attachments_file[$j]) == 0) {
		   if (!ereg(".mime$", $attachments_file[$j])) {
		       unlink ($attachments_file[$j]);
		   }
		   $attachments_name[$j] = "";
		   $attachments_size[$j] = "";
		   $attachments_file[$j] = "";
		   $attachments_type[$i] = "";
	       }
	    }
	 }
      }
      
      $new_name = array ();
      $new_file = array ();
      $new_size = array ();
      $new_type = array ();
      
      for ($i = 0; $i < count ($attachments_file); $i++) {
	 if (strcmp($attachments_file[$i], "")) {
	    $new_name[] = $attachments_name[$i];
	    $new_file[] = $attachments_file[$i];
	    $new_size[] = $attachments_size[$i];
	    $new_type[] = $attachments_type[$i];
	 }
      }
      
      $attachments_name = array ();
      $attachments_file = array ();
      $attachments_size = array ();
      $attachments_type = array ();
      
      $total_size = 0;
      
      for ($i = 0; $i < count ($new_name); $i++) {
	 $attachments_name[] = $new_name[$i];
	 $attachments_file[] = $new_file[$i]; 
	 $attachments_size[] = $new_size[$i]; 
	 $attachments_type[] = $new_type[$i]; 
	 $total_size += $attachments_size[$i];
      }
      
      $msg = $message;
      $ACTION_TEXT = $lang->action_del_attach;
      $get_sig = false;
      break;
      
      
    case BOUNCE_COMPOSE:
      $ACTION_TEXT = $lang->action_bounce;
      break;
      
    default:
      $ACTION_TEXT = $lang->action_compose;
      break;
      
   }
}
if (!isset($ACTION_TEXT)) $ACTION_TEXT = $lang->action_compose;
if (!isset($status_sent)) status($lang->status_composition);

$title = $lang->status_composition;
$sidebar = false;
require("$default->include_dir/generic-header.inc");

$barefrom = get_barefrom($user, $server);
$from = get_from($user, $server);
if (!isset($msg)) { $msg = ''; }
if (!isset($to)) { $to = ''; }
if (!isset($cc)) { $cc = ''; }
if (!isset($bcc)) { $bcc = ''; }
if (!isset($subject)) { $subject = ''; }
if ($get_sig && $sig = imp_get_signature($user, $server)) $msg .= "\n\n\n" . $sig;

if (!$this_client->lynx) {
    $addresses = imp_get_addresses($user, $server);
}

if (isset($actionID) && ($actionID == BOUNCE_COMPOSE)) {
   if (!$this_client->lynx) {
      include("$default->include_dir/compose/bounce.inc");
   } else {
      include("$default->include_dir/compose/lynx_bounce.inc");
   }
} else {
   if (!$this_client->lynx) {
      include("$default->include_dir/compose/compose.inc");
   } else {
      include("$default->include_dir/compose/lynx_compose.inc");
   }
}

require ("$default->include_dir/generic-footer.inc");
if (!$this_client->lynx) {
   include ("$default->include_dir/compose/javascript.inc");   
   include ("./lib/js/open_contacts.js");
}

?>
