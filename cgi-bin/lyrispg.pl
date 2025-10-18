# lyrispg.pl - Web interface to Lyris
# Copyright 1996 Walter Shelby Group Ltd.
# All rights reserved worldwide.

package Out;

my $CurrentOutput;

sub send {
    print STDOUT $CurrentOutput,"</BODY></HTML>\n";
}

sub clear {
    $CurrentOutput = '';
}

sub new_page {
    my ($package, $filename, $line) = caller();
    $CurrentOutput = '<HTML><HEAD><TITLE>'.$_[0].'</TITLE></HEAD>'."\n".'<BODY BGCOLOR="#ffffff" VLINK="#ff6000" TEXT="#606060" LINK="#000080" ALINK="#ffffff">'."\n<!-- this page created by: '$filename', line: $line, package: '$package' -->\n";
}

sub add {
    $CurrentOutput .= $_[0]."\n";
}

package lweb;
use SelfLoad;

# numerical sorting function
sub numerically {
    $a <=> $b;
}

sub lowercasesort {
    (lc $a) cmp (lc $b);
}

sub HR {
    if ($lweb::text_mode) {
        return "<hr>\n";
    }
    else {
        return ('<img width=425 height=3 src="'.$lyris::lyris_url.'/line.gif" alt="----------">'."\n");
    }
}

sub html_bottom_user_page {
    my ($HelpUrl) = $_[0];
    my $ReturnString = '';
    $ReturnString .= "\n".'<!-- start of user bottom of page template -->'."\n";
    $ReturnString .= (&lweb::href_this_bookmark)."\n";
    $ReturnString .= &lweb::html_save_common_fields."\n";

    $ReturnString .= '<table><tr><td colspan=2>'."\n";
    $ReturnString .= &lweb::HR;
    #$ReturnString .= '<img width=425 height=3 src="'.$lyris::lyris_url.'/line.gif" alt="----------">'."\n";

    $ReturnString .= '</td></tr><tr>'."\n";
    $ReturnString .= '<td valign=top>';
    $ReturnString .= (&lweb::html_home_button)."\n";
    if (length($HelpUrl) > 0) { $ReturnString .= &lweb::html_help_button($HelpUrl) }
    $ReturnString .= (&lweb::html_lyris_logo)."\n";
    #$ReturnString .= '</td>';
    $ReturnString .= '</tr></table></FORM>';

    $ReturnString .= "\n<!-- end of user bottom of page template --></center>\n";
    $ReturnString .= &lweb::html_footer;
    return $ReturnString;
}


sub RetrieveSiteLogo {

    # if no site is defined, pick the first one
    my $site = $lweb::cgi->param('site');
    if (length($site) < 1) {
        my @Sites = &lyris::SiteAll;
        if (@Sites > 0) {
            $lweb::cgi->param('site', $Sites[0]);
            $lyris::site = $Sites[0];
        }
    }

    my $site_desc = $lweb::cgi->param('site_desc');
    my $site_url_owner = $lweb::cgi->param('site_url_owner');
    my $site_owner_gif = $lweb::cgi->param('site_owner_gif');

    if (length($site_desc) < 1) {
        my %ThisSiteAttribs = &lweb::getSiteAttribs;
        $site_desc = $ThisSiteAttribs{'Desc'};
        $site_url_owner = $ThisSiteAttribs{'URLOwner'};
        $site_owner_gif = $ThisSiteAttribs{'OwnerGIF'};
        if (length($site_desc) < 1) {
            $site_desc = "";
        };
    }
    $lweb::cgi->param('site_desc', $site_desc);
    $lweb::cgi->param('site_url_owner', $site_url_owner);
    $lweb::cgi->param('site_owner_gif', $site_owner_gif);
    return;
}

sub RetrieveListLogo {
    if (length($lweb::cgi->param('list_gif')) < 1) {
        my %ThisAttribs = &lyris::ListAttribs ( $lweb::cgi->param('list') );
        $lweb::cgi->param('list_gif', $ThisAttribs{'URLLogo'});
        $lweb::cgi->param('list_url', $ThisAttribs{'URLList'});
        $lweb::cgi->param('list_from', $ThisAttribs{'SMTPFrom'});
        $lweb::cgi->param('list_no_search', $ThisAttribs{'NoSearch'});
        $lweb::cgi->param('list_no_archive', $ThisAttribs{'NoArchive'});

        # determine the site name too
        my $topic = $ThisAttribs{'Topic'};
        if (length($topic) > 0 ) {
            my %TopicAttrib = &lyris::TopicAttribs ( $topic );
            my $site_name = $TopicAttrib{'SiteName'};
            if (length($site_name) > 0) {
                $lyris::site = $site_name;
                $lweb::cgi->param('site', $site_name);
                $lweb::cgi->delete('site_desc');
                &lweb::RetrieveSiteLogo;
            }
        }
    }
}

sub html_admin_button {
    if ($lweb::text_mode)  { return $lweb::cgi->submit(-name => 'page', -value => 'admin').' '; }
    else { return '<a href="'.&lweb::HrefThisScript.'?site='.$lweb::cgi->param('site').'&page=admin"><img SRC="'.$lyris::lyris_url.'/admin.gif" width=67 height=15 ALT="admin" VALUE="admin" BORDER="0"></a> ' };
}

sub html_top_user {
    my ($title) = $_[0];
    my $ReturnString = '';

    $ReturnString .= '<table border=0><tr><td valign=bottom>'."\n";
    $ReturnString .= ('<font color="000000"><b><i>'.$title.'</i></b></font>');
    $ReturnString .= '<br>'."\n";
    if ($lweb::text_mode) {
        $ReturnString .= &lweb::HR;
        $ReturnString .= '</td></tr></table><P>'."\n";
    }
    else {
        $ReturnString .= '<img width=400 height=3 src="'.$lyris::lyris_url.'/line.gif" alt="----------"></td><td>'."\n";
        $ReturnString .= &lweb::html_for_lface.'</a></td></tr></table><P>'."\n";
    }

    return $ReturnString;
}

sub html_header {
    if ($lweb::text_mode) {
        if (length($lyris::html_header_text) > 0) {
            return &lweb::PickRandomString(join("\n", @lyris::html_header_text))."\n";
        }
        else {
            return '';
        }
    }
    else {
        if (length($lyris::html_header) > 0) {
            return &lweb::PickRandomString(join("\n", @lyris::html_header))."\n";
        }
        else {
            return '';
        }
    }
}

sub html_footer {
    if ($lweb::text_mode) {
        if (length($lyris::html_footer_text) > 0) {
            return &lweb::PickRandomString(join("\n", @lyris::html_footer_text))."\n";
        }
        else {
            return '';
        }
    }
    else {
        if (length($lyris::html_footer) > 0) {
            return &lweb::PickRandomString(join("\n", @lyris::html_footer))."";
        }
        else {
            return '';
        }
    }
}

sub html_for_lface {
    if ($lweb::text_mode) {
        if (length($lyris::html_lyris_face_text) > 0) {
            return join("\n", @lyris::html_lyris_face_text)."\n";
        }
        else {
            return '';
        }
    }
    else {
        if (length($lyris::html_lyris_face) > 0) {
            return join("\n", @lyris::html_lyris_face)."\n";
        }
        else {
            return '<a HREF="http://www.lyris.com/"><img width=15 height=33 border=0 src="'.$lyris::lyris_url.'/lface.gif" alt="Lyris"></a>'."\n";
        }
    }
}

sub html_for_llogo {

    if ($lweb::text_mode) {
        if (length($lyris::html_lyris_logo_text) > 0) {
            return join("\n", @lyris::html_lyris_logo_text)."\n";
        }
        else {
            return '[<a HREF="http://www.lyris.com/">Lyris</a>]'; 
        }
    }
    else {
        if (length($lyris::html_lyris_logo) > 0) {
            return join("\n", @lyris::html_lyris_logo)."\n";
        }
        else {
            return '<a HREF="http://www.lyris.com/"><img BORDER="0" SRC="'.$lyris::lyris_url.'/llogo.gif" HEIGHT="17" WIDTH="47" ALT="Lyris"></a>'."\n";
        }
    }
}

sub html_for_home_button {

    if ($lweb::text_mode) {
        if (length($lyris::html_lyris_home_button_text) > 0) {
            return join("\n", @lyris::html_lyris_home_button_text)."\n";
        }
        else {
            return $lweb::cgi->submit(-name => 'page', -value => 'home').' '; 
        }
    }
    else {
        if (length($lyris::html_lyris_home_button) > 0) {
            return join("\n", @lyris::html_lyris_home_button)."\n";
        }
        else {
            return '<INPUT TYPE="image" NAME="home" SRC="'.$lyris::lyris_url.'/home.gif" width=65 height=15 ALT="home" VALUE="home" BORDER="0"> ';
        }
    }
}

sub html_list_logo {

    if (length($lweb::cgi->param('list_url')) > 0) {
        if (($lweb::text_mode) || (length($lweb::cgi->param('list_gif')) < 1)) { return '<a href="'.$lweb::cgi->param('list_url').'"><h2>'.$lweb::cgi->param('list').'</h2></a>'; }
        else { return '<a href="'.$lweb::cgi->param('list_url').'"><img BORDER="0" SRC="'.$lweb::cgi->param('list_gif').'" ALT="'.$lweb::cgi->param('list').'"></a>';}
    }
    else {
        if (($lweb::text_mode) || (length($lweb::cgi->param('list_gif')) < 1)) { return '<h2>'.$lweb::cgi->param('list').'</h2>'; }
        else { return '<img BORDER="0" SRC="'.$lweb::cgi->param('list_gif').'" ALT="'.$lweb::cgi->param('list').'">';}
    }
}

sub html_lyris_logo {
    return '<td align=right>'.&lweb::html_for_llogo.'</td>'; 
}

sub html_help_button {
    if (length(&lweb::help($_[0])) < 1) {return ""};

    if ($lweb::text_mode) { return return '[<a target="help_window" HREF="'.&lweb::help($_[0]).'">help</a>] '; }
    else { return '<a target="help_window" HREF="'.&lweb::help($_[0]).'"><img border="0" ALT="help" SRC="'.$lyris::lyris_url.'/help.gif" width=58 height=15></a> ' };
}
sub html_home_button {
    return &lweb::html_for_home_button;
}

sub HrefThisScript {
    return $lweb::cgi->script_name;
}

# internet explorer needs a unique HREF for each page it can "back" to, otherwise IE users
# can't use the 'back' button correctly.  So, we put a unique ID on the HREF line of each
# page, so IE knows it is a distinct page and go back to it correctly.
sub href_this_bookmark {
    return $lweb::cgi->startform(-action => &lweb::HrefThisScript.'?site='.$lweb::cgi->param('site').'&id='.(time-841517000));
}

sub href_this_bookmark_member {
    if ($lweb::cgi->param('login_id') > 0) {
        return $lweb::cgi->startform(-action => &lweb::HrefThisScript.'?sub='.$lweb::cgi->param('login_id').'&id='.(time-841517000));
    }
    elsif ($lweb::cgi->param('login_id') == -1) {
        return $lweb::cgi->startform(-action => &lweb::HrefThisScript.'?visit='.$lweb::cgi->param('list').'&id='.(time-841517000));
    }
    else {
        return &lweb::href_this_bookmark;
    }
}

sub html_save_common_fields {
    my $ReturnString = '';
    $ReturnString .= '<!-- start of common fields -->'."\n";
    my @common_fields = ('text_mode', 'list_gif', 'list_url', 'login_name', 'login_password', 'site_desc', 'site_url_owner', 'site_owner_gif', 'site', 'list', 'user_id', 'login_id', 'posting', 'list_admin', 'member_type', 'list_from', 'list_no_search', 'list_no_archive');

    my $this_value;
    foreach $field(@common_fields) {
        if (length($lweb::cgi->param($field)) > 0) {
            $this_value = $lweb::cgi->param($field);
            $lweb::cgi->param($field, $this_value);
            # possible optimization:
            #if ((length($this_value) > 0) && ($this_value ne '0')) {
                $ReturnString .= ($lweb::cgi->hidden(-name => $field ))."\n";
            #}
        }
    }
    $ReturnString .= '<!-- end of common fields -->'."\n";
    return $ReturnString;
}

1;

__DATA__

sub debug_info {
    if ($lyris::debug eq 'yes') { print STDOUT "<hr size=1>\n".$lweb::cgi->dump."\n"; }
}

# displays the designated message on the screen, if debug is on.
sub message {
    # if debugging is not on, don't show message
    if ($lyris::debug ne 'yes') { return };

    #print STDERR $_[0]."<br>\n";
    $lweb::debug_log .= $_[0]."\n";
}

sub ConvertToCGILine {
    my $Line = $_[0];
    $Line =~ s/ /+/g;
    return $Line;
}

sub PickRandomString {
    my @strings = split (/\|\|/, $_[0]);
    my $count = scalar(@strings);
    if ($count < 2) {
        return $_[0];
    }
    else {
        # variable "$random_seeded" is a global variable indicating whether "srand" has been called yet
        if ($random_seeded != 1) {
            $random_seeded = 1;
            srand;
        }
        $random_number = int(rand($count));
        return $strings[$random_number];
    }
}

# takes an assoc array, and returns an array of its keys, sorted in order of the values
sub ConvertAssoc2VSortArray {
    my %Assoc2Convert = @_;
    my %InvertedArray;
    my @Array2Return;
    my $Item;
    my $ThisKey;

    foreach $Item(keys(%Assoc2Convert)) {
        # this code makes sure that duplicate values in the assoc don't end up stomping on each other
        # when the array is inverted. This is done by adding a + at the end of the value to make it unique
        $ThisKey = $Assoc2Convert{$Item};
        while (exists($InvertedArray{$ThisKey})) {
            $ThisKey .= "+";
        }
        $InvertedArray{$ThisKey} = $Item;
    }

    foreach $Item(sort lowercasesort (keys(%InvertedArray))) {
        push (@Array2Return, $InvertedArray{$Item});
    }

    return @Array2Return;
}

# sorts a given array and removes duplicates
sub ArraySortAndUnDup {
    my @Array = (@_);
    my %Assoc;

    foreach $item(@Array) {
        $Assoc{ $item } = $item;
    }

    # we're using an explicit sort routine here becase perl5 for some reason is producing a reverse sort
    my @OutArray = sort {$b cmp $a} values(%Assoc);
    return @OutArray;
}

sub html_site_admin_button {
    if ($lweb::text_mode)  { return $lweb::cgi->submit(-name => 'page', -value => 'Site Admin').' '; }
    else { return $lweb::cgi->image_button(-name => 'sadmin', -src => $lyris::lyris_url.'/sadmin.gif', -value => 'Site Admin', -border => '0', ' alt' => 'Site Admin'); }
}
sub html_graphics_button {
    if ($lweb::text_mode) { $lweb::cgi->submit(-name => 'graphbtn', -value => 'graphics on').' '; }
    else { return '<a href="'.&lweb::HrefThisScript.'?site='.$lweb::cgi->param('site').'&text_mode=1"><img SRC="'.$lyris::lyris_url.'/graphoff.gif" width=109 height=15 ALT="Graphics Off" VALUE="graphics-off" BORDER="0"></a> ' };
}

sub html_bug_report {
    return 'If this problem persists, please submit a <a href="http://www.lyris.com/forms/">Lyris problem report.</a>';
}

sub HrefAdminPage {
    return &lweb::HrefThisScript.'site='.$lweb::cgi->param('site').'&?page=admin';
}

sub HrefHelpPage {
    return &lweb::HrefThisScript."?page=home";
}

sub HrefHomePage {
    return &lweb::HrefThisScript;
}

sub html_top_site_admin {
    return &lweb::html_top_generic;
}

sub html_top_generic {
    my $title = $_[0];
    my $ReturnString = &lweb::html_header;
    $ReturnString .= "\n<!-- start of generic top of page template -->\n";
    $ReturnString .= ('<center>');
    $ReturnString .= (&lweb::html_site_logo($lweb::cgi->param('site_desc')));
    $ReturnString .= '<table border=0><tr><td valign=bottom>'."\n";
    $ReturnString .= ('<font color="000000"><b><i>'.$title.'</i></b></font>');
    $ReturnString .= '<br>'."\n";
    if ($lweb::text_mode) {
        $ReturnString .= &lweb::HR;
        $ReturnString .= '</td></tr></table><P>'."\n";
    }
    else {
        $ReturnString .= '<img width=400 height=3 src="'.$lyris::lyris_url.'/line.gif" alt="----------"></td><td>'."\n";
        $ReturnString .= &lweb::html_for_lface.'</td></tr></table><p>'."\n";
    }
    $ReturnString .= "\n<!-- end of generic top of page template -->\n";
    return $ReturnString;
}


sub html_top_server_admin {
    return &lweb::html_top_site_admin;
}

sub html_top_list_admin {
    my ($title) = $_[0];

    my $ReturnString = &lweb::html_header;
    $ReturnString .= ('<center>');
    $ReturnString .= (&lweb::html_list_logo($lweb::cgi->param('list')));
    $ReturnString .= '<table border=0><tr><td valign=bottom>'."\n";
    $ReturnString .= ('<font color="000000"><b><i>'.$title.'</i></b></font>');
    $ReturnString .= '<br>'."\n";
    if ($lweb::text_mode) {
        $ReturnString .= &lweb::HR;
        $ReturnString .= '</td></tr></table><P>'."\n";
    }
    else {
        $ReturnString .= '<img width=400 height=3 src="'.$lyris::lyris_url.'/line.gif" alt="----------"></td><td>'."\n";
        $ReturnString .= &lweb::html_for_lface.'</td></tr></table><p>'."\n";
    }
    return $ReturnString;
}

sub html_bottom_site_admin {
    return &lweb::html_bottom_generic($_[0]);
}

sub html_bottom_generic {
    my $HelpUrl = $_[0];
    my $ReturnString = '';
    $ReturnString .= "\n<!-- start of generic bottom of page template -->\n";
    $ReturnString .= (&lweb::href_this_bookmark)."\n";
    $ReturnString .= &lweb::html_save_common_fields."\n";

    $ReturnString .= '<table><tr><td colspan=2>'."\n";
    $ReturnString .= &lweb::HR;
    $ReturnString .= '</td></tr><tr>'."\n";
    $ReturnString .= '<td valign=top>';
    $ReturnString .= (&lweb::html_home_button)."\n";

    if (length($HelpUrl) > 0) { $ReturnString .= &lweb::html_help_button($HelpUrl) }

    $ReturnString .= (&lweb::html_lyris_logo)."\n";
    $ReturnString .= '</tr></table></FORM>';

    $ReturnString .= "\n<!-- end of generic bottom of page template --></center>\n";
    $ReturnString .= &lweb::html_footer;
    return $ReturnString;
}

sub html_bottom_list_admin {
    my ($HelpUrl) = $_[0];
    my $ReturnString = '';
    $ReturnString .= "\n<!-- start of list-admin bottom of page template -->\n";
    $ReturnString .= (&lweb::href_this_bookmark)."\n";
    $ReturnString .= &lweb::html_save_common_fields."\n";

    $ReturnString .= '<table><tr><td colspan=2>'."\n";
    $ReturnString .= &lweb::HR;
    $ReturnString .= '</td></tr><tr>'."\n";
    $ReturnString .= '<td valign=top>';
    $ReturnString .= (&lweb::html_home_button)."\n";
    if (length($HelpUrl) > 0) { $ReturnString .= &lweb::html_help_button($HelpUrl) }
    $ReturnString .= (&lweb::html_admin_button)."\n";
    $ReturnString .= (&lweb::html_lyris_logo)."\n";
    $ReturnString .= '</tr></table></FORM>';

    $ReturnString .= "\n<!-- end of list-admin bottom of page template -->\n";
    $ReturnString .= &lweb::html_footer;
    return $ReturnString;
}

sub html_bottom_server_admin {
    return &lweb::html_bottom_site_admin($_[0]);
}

sub html_site_logo {

    my $site_desc = $lweb::cgi->param('site_desc');
    my $site_owner_gif = $lweb::cgi->param('site_owner_gif');
    my $site_url_owner = $lweb::cgi->param('site_url_owner');

    if ($lweb::text_mode) {
        if ((length($site_desc) > 0) && (length($site_url_owner) > 0)) {
            return("<!-- site: $lyris::site -->\n".'<h1><a HREF="'.$site_url_owner.'">'.$lweb::cgi->escapeHTML($site_desc)."</a></h1>\n");
        }
        elsif ((length($site_desc) > 0) && (length($site_url_owner) < 1)) {
            return("<!-- site: $lyris::site -->\n<h1>".$lweb::cgi->escapeHTML($site_desc)."</h1>\n");
        }
    }
    else {
        if ((length($site_desc) > 0) && (length($site_url_owner) > 0) && (length($site_owner_gif) > 0)) {
            return("<!-- site: $lyris::site -->\n".'<a HREF="'.$site_url_owner.'"><img BORDER="0" src="'.$site_owner_gif.'" alt="'.$lweb::cgi->escapeHTML($site_desc).'"></a>'."<br>\n");
        }
        elsif ((length($site_desc) > 0) && (length($site_url_owner) > 0) && (length($site_owner_gif) < 1)) {
            return("<!-- site: $lyris::site -->\n<h1>".'<a HREF="'.$site_url_owner.'">'.$lweb::cgi->escapeHTML($site_desc)."</a></h1>\n");
        }
        elsif ((length($site_desc) > 0) && (length($site_url_owner) < 1) && (length($site_owner_gif) > 0)) {
            return("<!-- site: $lyris::site -->\n".'<img BORDER="0" src="'.$site_owner_gif.'" alt="'.$lweb::cgi->escapeHTML($site_desc).'">'."<br>\n");
        }
        elsif ((length($site_desc) > 0) && (length($site_url_owner) < 1) && (length($site_owner_gif) < 1)) {
            return("<!-- site: $lyris::site -->\n<h1>".$lweb::cgi->escapeHTML($site_desc)."</h1>\n");
        }
    }
}

sub send_generic_conf_page {
    &Out::new_page('Information');
    &Out::add('<!-- start of generic user message page -->');
    &Out::add(&lweb::html_top_generic('Information'));

    &Out::add('<table border="0"><tr><td>');
    &Out::add('<h3>'.$_[0].'</h3>');
    if (length($_[1]) > 0) {
        &Out::add($_[1].'<p>');
    }
    &Out::add(&lweb::href_this_bookmark);
    &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Go to the home page'));
    &Out::add(&lweb::html_save_common_fields);
    $lweb::cgi->param('page', 'home');
    &Out::add($lweb::cgi->hidden(-name => 'page'));
    &Out::add('</form>');
    &Out::add('</td></tr><tr><td>');
    &Out::add('</td></tr>');
    &Out::add('</table>');
    &Out::add(&lweb::html_bottom_user_page(""));
    &Out::add('<!-- end of generic user message page -->');
    &Out::send;
    return;
}

sub send_site_admin_conf_page {
    &Out::new_page('Information');
    &Out::add('<!-- start of generic site admin message page -->');
    &Out::add(&lweb::html_top_site_admin('Information'));

    &Out::add('<table border="0"><tr><td>');
    &Out::add('<h3>'.$_[0].'</h3>');
    if (length($_[1]) > 0) {
        &Out::add($_[1].'<p>');
    }

    &Out::add(&lweb::href_this_bookmark);
    &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Go to site admin menu'));
    &Out::add(&lweb::html_save_common_fields);
    $lweb::cgi->param('page', 'site_admin2');
    &Out::add($lweb::cgi->hidden(-name => 'page'));
    &Out::add('</form>');
    &Out::add('</td></tr><tr><td></td></tr>');
    &Out::add('</table>');
    &Out::add(&lweb::html_bottom_site_admin(""));
    &Out::add('<!-- end of generic site admin message page -->');
    &Out::send;
    return;
}

sub send_user_conf_page {
    &Out::new_page('Information');
    &Out::add(&lweb::html_header);
    &Out::add('<!-- start of generic user message page --><center>');
    &Out::add(&lweb::html_list_logo);

    &Out::add(&lweb::html_top_user('Information'));

    &Out::add('<table border="0"><tr><td>');
    &Out::add('<h3>'.$_[0].'</h3>');
    if (length($_[1]) > 0) {
        &Out::add($_[1].'<p>');
    }

    if (length($_[2]) > 0) {
        &Out::add('<b><a href="'.$_[2].'">Click here</a></b>');
    }
    else {
        &Out::add(&lweb::href_this_bookmark_member);
        &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Go to the home page'));
        &Out::add(&lweb::html_save_common_fields);
        $lweb::cgi->param('page', 'home');
        &Out::add($lweb::cgi->hidden(-name => 'page'));
        &Out::add('</form>');
    }
    &Out::add('</td></tr><tr><td></td></tr>');
    &Out::add('</table>');
    &Out::add(&lweb::html_bottom_user_page(""));
    &Out::add('<!-- end of generic user message page -->');
    &Out::add('</center>');
    &Out::send;
    return;
}

sub send_user1_conf_page {
    &Out::new_page('Information');
    &Out::add(&lweb::html_header);
    &Out::add('<!-- start of generic user message page --><center>');
    &Out::add(&lweb::html_list_logo);

    &Out::add(&lweb::html_top_user('Information'));

    &Out::add('<table border="0"><tr><td>');
    &Out::add('<h3>'.$_[0].'</h3>');
    if (length($_[1]) > 0) {
        &Out::add($_[1].'<p>');
    }
    if (length($_[2]) > 0) {
        &Out::add('<b><a href="'.$_[2].'">Click here</a></b>');
    }
    else {
        &Out::add(&lweb::href_this_bookmark_member);
        &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Go to the user menu'));
        &Out::add(&lweb::html_save_common_fields);
        $lweb::cgi->param('page', 'user1');
        &Out::add($lweb::cgi->hidden(-name => 'page'));
        &Out::add('</form>');
    }
    &Out::add('</td></tr><tr><td></td></tr>');
    &Out::add('</table>');
    &Out::add(&lweb::html_bottom_user_page(""));
    &Out::add('<!-- end of generic user message page -->');
    &Out::add('</center>');
    &Out::send;
    return;

    &Out::new_page('Information');
    &Out::add('<!-- start of generic user message page -->');
    &Out::add(&lweb::html_top_user('Information'));

    &Out::add(&lweb::href_this_bookmark);
    &Out::add('<table border="0"><tr><td><hr size=1>');
    &Out::add('<h3>'.$_[0].'</h3>');
    if (length($_[1]) > 0) {
        &Out::add($_[1].'<p>');
    }
    &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Go to the user menu'));
    &Out::add(&lweb::html_save_common_fields);
    $lweb::cgi->param('page', 'user1');
    &Out::add($lweb::cgi->hidden(-name => 'page'));
    &Out::add('</td></tr><tr><td><hr size=1></td></tr>');
    &Out::add('</table>');
    &Out::add('</form>');
    &Out::add(&lweb::html_bottom_user_page(""));
    &Out::add('<!-- end of generic user message page -->');
    &Out::send;
    return;
}

sub send_server_admin_conf_page {
    &Out::new_page('Information');
    &Out::add('<!-- start of generic server admin message page -->');
    &Out::add(&lweb::html_top_site_admin('Information'));

    &Out::add('<table border="0"><tr><td>');
    &Out::add('<h3>'.$_[0].'</h3>');
    if (length($_[1]) > 0) {
        &Out::add($_[1].'<p>');
    }
    &Out::add(&lweb::href_this_bookmark);
    &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Go to server admin menu'));
    &Out::add(&lweb::html_save_common_fields);
    $lweb::cgi->param('page', 'Server Admin');
    &Out::add($lweb::cgi->hidden(-name => 'page'));
    &Out::add('</form>');
    &Out::add('</td></tr><tr><td></td></tr>');
    &Out::add('</table>');
    &Out::add(&lweb::html_bottom_server_admin(""));
    &Out::add('<!-- end of generic server admin message page -->');
    &Out::send;
    return;
}

sub send_list_admin_conf_page {
    &Out::new_page('Information');
    &Out::add('<!-- start of generic list admin message page -->');
    &Out::add(&lweb::html_top_site_admin('Information'));

    &Out::add('<table border="0"><tr><td>');
    &Out::add('<h3>'.$_[0].'</h3>');
    if (length($_[1]) > 0) {
        &Out::add($_[1].'<p>');
    }
    &Out::add(&href_this_bookmark);
    &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Go to list admin menu'));
    &Out::add(&lweb::html_save_common_fields);
    $lweb::cgi->param('page', 'list_admin2');
    &Out::add($lweb::cgi->hidden(-name => 'page'));
    &Out::add($lweb::cgi->hidden(-name => 'mlist'));
    &Out::add('</form>');
    &Out::add('</td></tr><tr><td></td></tr>');
    &Out::add('</table>');
    &Out::add(&lweb::html_bottom_server_admin(""));
    &Out::add('<!-- end of generic list admin message page -->');
    &Out::send;
    return;
}

sub getSiteAttribs {

    my $this_site = $lweb::cgi->param('site');
    if (length($this_site) > 0) {
        return &lyris::SiteAttribs ( $this_site );
    }

    if (length($lyris::site) > 0) {
        return &lyris::SiteAttribs ( $lyris::site );
    }
    else {
        my @Sites = &lyris::SiteAll;
        if (@Sites > 0) {
            return &lyris::SiteAttribs ( @Sites[0] );
        }
        else {
            return;
        }
    }
}

sub ReformatEuroDate {
    my $InDate = $_[0];
    if (length($InDate) < 1) {return "--.--.--";}
    my $ReturnDate = substr($InDate,2,2) . "." . substr($InDate,4,2) . "." . substr($InDate,6,2);
    return $ReturnDate;
}

sub ReformatDate {
    my $InDate = $_[0];
    if (length($InDate) < 1) {return "--/--/--";}
    if ($InDate < 1) {return "";}
    my $ReturnDate = substr($InDate,4,2) . "/" . substr($InDate,6,2) . "/" . substr($InDate,2,2);
    return $ReturnDate;
}

sub ReformatDate2000 {
    my $InDate = $_[0];
    if (length($InDate) < 1) {return "--/--/----";}
    if ($InDate < 1) {return "";}
    my $ReturnDate = substr($InDate,4,2) . "/" . substr($InDate,6,2) . "/" . substr($InDate,0,4);
    return $ReturnDate;
}
sub ReformatDateEuro2000 {
    my $InDate = $_[0];
    if (length($InDate) < 1) {return "----/--/--";}
    if ($InDate < 1) {return "";}
    my $ReturnDate = substr($InDate,0,4) . "/" . substr($InDate,4,2) . "/" . substr($InDate,6,2);
    return $ReturnDate;
}

sub UnformatDate {
    my $InDate = $_[0];
    if ($InDate =~ /(.*?)\/(.*?)\/(.*)/) {
        my $tmpYear = "0019".$3;
        if ($3 < 50) {
            # if less than 50, then assume that this is a year 2000
            $tmpYear = "0020".$3;
        }
        my $tmpMonth = "00".$1;
        my $tmpDay = "00".$2;
        my $ReturnDate = substr($tmpYear, length($tmpYear) - 4).substr($tmpMonth, length($tmpMonth) - 2).substr($tmpDay, length($tmpDay) - 2);
        return $ReturnDate;
    }
    return;
}

sub FormGroup {
    return '<tr><td> </td><td><p></td></tr><tr><td bgcolor=ffe4b0 colspan=2><h3>'.$_[0].'</he3></td></tr>';
}

sub FormItem {
    my ($Name, $Desc, $Field, $Optional, $Wide, $HelpUrl) = @_;
    my $ReturnString;
    $ReturnString .= '<!-- start of form field: "'.$Name.'" -->'."\n";
    if ($Wide != 1) {
        $ReturnString .= '<tr><td align=right valign=top bgcolor="d2d2d2">';
    }
    else {
        $ReturnString .= '<tr><td colspan=2 valign=top bgcolor="d2d2d2">';
    }

    # work around what appears to be an opera bug, where it can't handle \r characters
    # as carriage returns. So, change them all to \n instead. Netscape and IE do not 
    # need this.
    $Field =~ s/\r\n/\n/g;
    $Field =~ s/\r/\n/g;

    if (length($Name) > 0) {
        if ($Optional != 1) {
            $ReturnString .= '<b><font color="0055FF">'.$Name.':</font></b>';
        }
        else {
            if ($Wide != 1) {
                $ReturnString .= '<b><font color="FF0000">'.$Name.':</font></b><br><font size=2>(required)</font>';
            }
            else {
                $ReturnString .= '<b><font color="FF0000">'.$Name.':</font></b> <font size=2>(required)</font>';
            }
        }
    }
    if ($Wide != 1) {
        $ReturnString .= "</td>\n";
        $ReturnString .= "<td valign=top bgcolor=\"e2e2e2\"><font color=\"000000\">\n";
        $ReturnString .= $Field."<br></font>";
        if (length($Desc) > 0) { $ReturnString .= "<i><font size=-1 color=\"404040\">".$Desc."</font></i>"; }
        if (length(&lweb::help($HelpUrl)) > 0) { $ReturnString .= " <font size=-1>[<a target=\"help_window\" href=\"".&lweb::help($HelpUrl)."\" ALT=\"help\">help</a>]</font>"; }
    }
    else {

        $ReturnString .= "<br><font color=\"000000\">\n";
        $ReturnString .= $Field."<br></font>";
        if (length($Desc) > 0) { $ReturnString .= "<i><font size=-1 color=\"404040\">".$Desc."</font></i>"; }
        if (length(&lweb::help($HelpUrl)) > 0) { $ReturnString .= " <font size=-1>[<a target=\"help_window\" href=\"".&lweb::help($HelpUrl)."\" ALT=\"HELP\">help</a>]</font>"; }
    }
    $ReturnString .= '<!-- end of form field: "'.$Name.'" -->'."\n";
    return($ReturnString);
}

sub not_allowed {
    &Out::new_page('Sorry');
    my $ReturnString .= '<!-- start of not allowed page -->'."\n";
    &Out::add(&lweb::html_top_site_admin('Sorry'));

    &Out::add($lweb::cgi->startform(-action => &lweb::HrefThisScript));
    &Out::add('<table border="0"><tr><td>');
    &Out::add('You are not registered to use Lyris from<br>your current Internet location of '.$ENV{'REMOTE_ADDR'}."<p>");
    &Out::add('Please contact your Lyris administrator if<br>you believe you have reached this message in error.');
    &Out::add('</td></tr><tr><td></td></tr>');
    &Out::add('</table>');
    &Out::add('</form>');
    $ReturnString .= '<!-- end of not allowed page -->'."\n";
    &Out::send;
    return;
}

sub server_admin {
    my $nt_auth_ok;

    if (length($lweb::cgi->param('login_id')) < 1) {
        if ($lyris::nt_auth == 1) {
            do "lyntauth.pl";
            my $User = $lweb::cgi->param('login_name');
            my $Password = $lweb::cgi->param('login_password');
            if (&lyris::NTCheckPasswordIsValid($User, $Password)) {
                if (&lyris::NTCheckIfServerAdmin($User, $Password)) {
                    $nt_auth_ok = 1;
                };
            };
        };
        
        if ($nt_auth_ok != 1) {
    
            if (length($lweb::cgi->param('login_name')) < 1) {
                &lweb::send_generic_conf_page('You must enter a user name.');
                return;
            }
    
            %ThisPerson = &lyris::PeopleAttribs ( $lweb::cgi->param('login_name'));
            if (length($ThisPerson{'Name'}) < 1) {
                &lweb::send_generic_conf_page('The name "'.$lweb::cgi->param('login_name').'" was not found.');
                return;
            }
    
            if (uc(&lweb::Trim($ThisPerson{'Password'})) ne uc(&lweb::Trim($lweb::cgi->param('login_password')))) {
                # check to see if they have the NT authorization module
                &lweb::send_generic_conf_page('The password you specified is invalid.');
                return;
            }
    
            if ($nt_auth_ok != 1) {
                if ($ThisPerson{'ServerAdm'} ne 'T') {
                    &lweb::send_generic_conf_page('Sorry, you are not a server administrator.');
                    return;
                }
            };
            $lweb::cgi->param('login_id', $lweb::cgi->param('login_name'));
        };
    }

    &lweb::RetrieveSiteLogo;

    &Out::new_page('Lyris Server Admin Menu - '.$lweb::cgi->param('site_desc'));
    &Out::add(&lweb::html_top_site_admin('Server Admin Menu'));

    &Out::add(&lweb::href_this_bookmark);

    &Out::add('<table border="0"><tr><td>');

    &Out::add($lweb::cgi->submit(-name => 'page', -value => 'Sites'));
    &Out::add('</td></tr><tr><td>');

    &Out::add($lweb::cgi->submit(-name => 'page', -value => 'Server Config'));
    &Out::add('</td></tr><tr><td>');

    &Out::add($lweb::cgi->submit(-name => 'page', -value => 'Server Documents'));
    $lweb::cgi->param('doc_context', 'all');
    &Out::add($lweb::cgi->hidden(-name => 'doc_context'));
    &Out::add('</td></tr><tr><td>');

    $lweb::cgi->param('phrase_context', 'all');
    &Out::add($lweb::cgi->hidden(-name => 'phrase_context'));
    &Out::add($lweb::cgi->submit(-name => 'page', -value => 'Action Phrases'));
    &Out::add('</td></tr><tr><td>');

    $lweb::cgi->param('respond_context', 'all');
    &Out::add($lweb::cgi->hidden(-name => 'respond_context'));
    &Out::add($lweb::cgi->submit(-name => 'page', -value => 'Auto-responders'));
    &Out::add('</td></tr><tr><td>');

    $lweb::cgi->param('people_context', 'all');
    &Out::add($lweb::cgi->hidden(-name => 'people_context'));
    &Out::add($lweb::cgi->submit(-name => 'page', -value => 'People'));
    &Out::add('</td></tr><tr><td>');

    $lweb::cgi->param('log_context', 'server');
    &Out::add($lweb::cgi->hidden(-name => 'log_context'));
    &Out::add($lweb::cgi->submit(-name => 'page', -value => 'Log'));
    &Out::add('</td></tr><tr><td>');

    $lweb::cgi->param('mail_access_mode', 'server');
    &Out::add($lweb::cgi->hidden(-name => 'mail_access_mode'));
    &Out::add($lweb::cgi->submit(-name => 'page', -value => 'Incoming Mail'));
    &Out::add('</td></tr><tr><td>');

    &Out::add($lweb::cgi->submit(-name => 'page', -value => 'Outgoing Mail'));
    &Out::add('</td></tr><tr><td>');

    &Out::add($lweb::cgi->submit(-name => 'page', -value => 'Statistics'));
    #$lweb::cgi->param('stat_context', 'all');
    #&Out::add($lweb::cgi->hidden(-name => 'stat_context'));
    &Out::add('</td></tr><tr><td>');

    &Out::add($lweb::cgi->submit(-name => 'page', -value => 'Shutdown Server'));
    &Out::add('</td></tr><tr><td>');

    &Out::add($lweb::cgi->submit(-name => 'page', -value => 'List Admin'));
    &Out::add('</td></tr><tr><td>');

    &Out::add($lweb::cgi->submit(-name => 'page', -value => 'Site Admin'));
    &Out::add('</td></tr><tr><td>');

    &Out::add('</td></tr>');
    &Out::add(&lweb::html_save_common_fields);
    &Out::add('</table>');
    &Out::add('</form>');
    &Out::add('</center><center>');

    &Out::add(&lweb::html_bottom_site_admin('ServerAdminMenu'));
    &Out::send;
}


sub server_site1 {
    &lweb::RetrieveSiteLogo;

    my @sites=&lyris::SiteAll;

    &Out::new_page('Server Admin');
    &Out::add(&lweb::html_top_server_admin('Edit, Create or Delete a Site'));

    &Out::add(&lweb::href_this_bookmark);
    &Out::add(&lweb::html_save_common_fields);

    $lweb::cgi->param('page', 'Site Info');
    &Out::add($lweb::cgi->hidden(-name => 'page'));

    &Out::add('<table border="0"><tr><td>');

    my $Size = 5;
    if (@sites > 0) {
        &Out::add('<b>Select an existing site:</b><br>');
        if (@sites < 5) { $Size = @sites };
        &Out::add($lweb::cgi->scrolling_list(-name => 'Name', '-values' => \@sites, '-size' => $Size));
        &Out::add('<p>');
        &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Edit Site'));
        &Out::add(' ');
        &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Clone Site'));
        &Out::add('<p>');
        &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Delete Site'));
        &Out::add('<br><font size=-1>');
        &Out::add("Are you sure? ".$lweb::cgi->checkbox(-name => 'confirmed', -label => ''));
        &Out::add('</font>');
        &Out::add('</td></tr><tr><td valign=top>');
    }

    $lweb::cgi->param('site_context', 'create');
    &Out::add($lweb::cgi->hidden(-name => 'site_context'));

    &Out::add('<br>');
    &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Create Site'));

    &Out::add('</td></tr><tr><td valign=top>');
    &Out::add('</td></tr>');
    &Out::add('</table>');
    &Out::add('</form>');

    &Out::add(&lweb::html_bottom_server_admin("SitesMenu"));
    &Out::send;
}

sub home {

    if ($lweb::cgi->param('site_desc') eq "This Organization") {
        $lweb::cgi->param('site_desc', "");
    };

    if ((length($lyris::site) == 0) && (length($ENV{'HTTP_HOST'}) > 1)) {
        my %site_att = &lyris::SiteForHostname($ENV{'HTTP_HOST'});
        if (length($site_att{'Name'}) > 0) {
            $lyris::site = $site_att{'Name'};
            $site_desc = $site_att{'Desc'};
            $site_url_owner = $site_att{'URLOwner'};
            $site_owner_gif = $site_att{'OwnerGIF'};
            $lweb::cgi->param('site', $lyris::site);
            $lweb::cgi->param('site_desc', $site_desc);
            $lweb::cgi->param('site_url_owner', $site_url_owner);
            $lweb::cgi->param('site_owner_gif', $site_owner_gif);
        }

    }
    #&lweb::message("lyris::site: $lyris::site");
    &lweb::RetrieveSiteLogo;

    #&lweb::message("lyris::site: $lyris::site");
    &lyris::DisplayAssoc(%ENV);
    
    my %Topics = &lyris::TopicAllLogo($lyris::site);

    if (length($lweb::cgi->param('site_desc')) > 0 ) { &Out::new_page('Main Menu - '.$lweb::cgi->param('site_desc')); }
    else { &Out::new_page('Main Menu'); }


    if (length($lweb::cgi->param('site_desc')) > 0 ) { &Out::new_page('Main Menu - '.$lweb::cgi->param('site_desc')); }
    &Out::add(html_top_generic("Main Menu"));

    &Out::add('<table border=0>');
    &Out::add('<tr><td>');
    if (keys ( %Topics ) > 0) {
        if (length($lweb::cgi->param('site_desc')) > 0 ) {
            if (length($lyris::message_hosts) > 0) {
                &Out::add('<h3>'.$lweb::cgi->escapeHTML($lweb::cgi->param('site_desc')).' '.$lyris::message_hosts.':</h3>');
            }
            else {
                &Out::add('<h3>'.$lweb::cgi->escapeHTML($lweb::cgi->param('site_desc')).'<br>hosts the following:</h3>');
            }
        }
        else { &Out::add('<h3>The following topics are available:</h3>'); }
    }
    else {
        if ($lweb::cgi->param('site') eq "") {
            $lweb::cgi->param('site_context', 'create');
            &Out::add(&lweb::FormToGoSomeplace("Click here to Configure Lyris", 'Site Info', '<h3>Thank you for installing Lyris !</h3>Please click the button below to configure Lyris.<p>You will be led through the steps to create your<br>first mailing list.<p>'.$lweb::cgi->hidden(-name => 'site_context')));
        }
        else {
            &Out::add('<h3>There are no topics available.</h3>');
        }
    }
    &Out::add('</td></tr>');

    my $Topic;
    my $ThisTopic;
    my $this_field;
    foreach $Topic(sort keys(%Topics)) {
        $ThisTopic = $Topic;
        $ThisTopic =~ s/ /\+/g;

        $this_field = '<tr><td><a href="'.&lweb::HrefThisScript.'?site='.$lweb::cgi->param('site').'&page=topic&topic='.$ThisTopic.'&text_mode='.$lweb::text_mode.'">';
        if (($lweb::text_mode) || (length($Topics{$Topic}) < 1) ) {
            my %TempAttribs = &lyris::TopicAttribs($ThisTopic);
            $this_field .= '<b>'.$TempAttribs{'Desc'}.'</b>';
        }
        else {
            $this_field .= '<img SRC="'.$Topics{$Topic}.'" ALT="'.$Topic.'" BORDER="0">';
        }
        $this_field .= '</a></td></tr>';
        &Out::add($this_field);
    }

    &Out::add('</table>');

    &Out::add("\n<!-- start of home bottom of page template -->\n");
    &Out::add((&lweb::href_this_bookmark)."\n");
    &Out::add(&lweb::html_save_common_fields."\n");

    if ($lyris::admin_allowed == 1) {
        &Out::add('<table><tr><td colspan=3>'."\n");
    }
    else {
        &Out::add('<table><tr><td colspan=2>'."\n");
    }

    &Out::add(&lweb::HR);
    &Out::add('</td></tr><tr>'."\n");

    &Out::add('<td valign=top>');
    &Out::add((&lweb::html_graphics_button)."\n");
    if ($lyris::admin_allowed == 1) {
        &Out::add(&lweb::html_admin_button);
    };

    &Out::add('</td>');
    &Out::add((&lweb::html_lyris_logo)."\n");
    &Out::add('</tr></table></FORM>');

    &Out::add("\n<!-- end of home bottom of page template -->\n");
    &Out::add('</center>');
    &Out::add(&lweb::html_footer);
    &Out::send;
    return;
}

sub topic {
    &lweb::RetrieveSiteLogo;
    my %Lists = &lyris::ListForTopicLogo($lweb::cgi->param('topic'));

    if (keys(%Lists) < 1) {
        &lweb::send_user_conf_page('There are no mailing lists for topic "' . $lweb::cgi->param('topic') ."'");
        return;
    }

    &Out::new_page('Topic: "'.$lweb::cgi->escapeHTML($lweb::cgi->param('topic')).'"');
    &Out::add(&lweb::html_header);

    &Out::add('<center>');

    %ThisAttribs = &lyris::TopicAttribs ( $lweb::cgi->param('topic') );
    $lweb::cgi->param('topic_gif', $ThisAttribs{'URLLogo'});

    if ((length($lweb::cgi->param('topic_gif')) > 0) && (!($lweb::text_mode))){
        &Out::add('<img src="'.$lweb::cgi->param('topic_gif').'">');
    }
    else {
        &Out::add('<h2>'.$ThisAttribs{'Desc'}.'</h2>');
    }
    &Out::add('<br>');
    &Out::add(&lweb::html_top_user('Choose Mailing List for Topic: "'.$ThisAttribs{'Desc'}.'"'));
    &Out::add('<table border=0 cellspacing=10>');

    my $List;
    my $ThisList;
    my $this_field;
    foreach $List(sort keys(%Lists)) {
        $ThisList = $List;
        $ThisList =~ s/ /\+/g;

        $this_field = '<tr><td><a href="'.&lweb::HrefThisScript.'?enter='.$ThisList.'&text_mode='.$lweb::text_mode.'">';
        if (($lweb::text_mode) || (length($Lists{$List}) < 1) ) {
            $this_field .= '<b>'.$List.'</b>';
        }
        else {
            $this_field .= '<img SRC="'.$Lists{$List}.'" ALT="'.$List.'" BORDER="0">';
        }
        $this_field .= '</a></td></tr>';
        &Out::add($this_field);
    }

    &Out::add('</table>');
    &Out::add(&lweb::html_bottom_user_page(""));
    &Out::send;
}


sub list {
    $lweb::cgi->delete('member_type', '');
    $lweb::cgi->delete('posting');
    $lweb::cgi->delete('list_admin');
    $lweb::cgi->delete('login_id');
    $lweb::cgi->delete('list_gif');
    $lweb::cgi->delete('list_url');

    my $member_login = 0;

    if (length($lweb::cgi->param('sub')) > 0) {

        my $member = $lweb::cgi->param('sub');
        my %MemberAttrib = &lyris::MemberAttribs($member);

        if (length($MemberAttrib{'MemberID'}) < 1) {
            &lweb::send_generic_conf_page('No member exists with that ID');
            return;
        }

        my $login_name = $MemberAttrib{'FullName'};
        if (length($login_name) < 1) {
            $login_name = $MemberAttrib{'EmailAddr'};
        }
        $lweb::cgi->param('login_name', $login_name);

        my $list = $MemberAttrib{'List'};
        $lweb::cgi->param('list', $list);

        my %ListAttrib = &lyris::ListAttribs ( $lweb::cgi->param('list') );

        if (length($ListAttrib{'Name'}) < 1) {
            &lweb::send_generic_conf_page('No mailing list exists with the name "'.$lweb::cgi->param('list').'"');
            return;
        }

        my $site = &lweb::ListSiteLookup($list);
        $lweb::cgi->param('site', $site);

        my $list_gif = $ListAttrib{'URLLogo'};
        $lweb::cgi->param('list_gif', $list_gif);
        my $list_url = $ListAttrib{'URLList'};
        $lweb::cgi->param('list_url', $list_url);

        $member_login = 1;
    }

    if (length($lweb::cgi->param('enter')) > 0) {

        my $list = $lweb::cgi->param('enter');
        $lweb::cgi->param('list', $list);

        my %ListAttrib = &lyris::ListAttribs ( $lweb::cgi->param('list') );

        if (length($ListAttrib{'Name'}) < 1) {
            &lweb::send_generic_conf_page('No mailing list exists with the name "'.$lweb::cgi->param('list').'"');
            return;
        }

        my $site = &lweb::ListSiteLookup($list);
        $lweb::cgi->param('site', $site);

        my $list_gif = $ListAttrib{'URLLogo'};
        $lweb::cgi->param('list_gif', $list_gif);
        my $list_url = $ListAttrib{'URLList'};
        $lweb::cgi->param('list_url', $list_url);
    }

    &lweb::RetrieveListLogo;
    &Out::new_page('Mailing List: '.$lweb::cgi->escapeHTML($lweb::cgi->param('list')));
    &Out::add(&lweb::html_header);

    &Out::add('<center>');
    my %ThisAttribs = &lyris::ListAttribs ( $lweb::cgi->param('list') );

    if (length($ThisAttribs{'Name'}) < 1) {
        &lweb::send_generic_conf_page('No mailing list exists with the name "'.$lweb::cgi->param('list').'"');
        return;
    }

    &Out::add(&lweb::html_list_logo);
    &Out::add('<br>');

    &Out::add(&lweb::html_top_user('Enter Mailing List: "'.$lweb::cgi->param('list').'"'));

    &Out::add('<table border=0 cellspacing=10>');
    &Out::add('<tr><td>');
    &Out::add(&lweb::href_this_bookmark);
    $lweb::cgi->param('page', 'user1');
    &Out::add($lweb::cgi->hidden(-name => 'page'));

    if ($member_login == 0) {
        &Out::add('<h3>If you are a member of "'.$lweb::cgi->escapeHTML($lweb::cgi->param('list')).'" please type:</h3>');
        &Out::add('<P><dl>');
        &Out::add('<dd><b>Your email address:</b>');
        &Out::add($lweb::cgi->textfield(-name => 'login_name', -size => 20, -maxlength => 250));
        &Out::add('<p>');
    }
    else {
        &Out::add($lweb::cgi->hidden(-name => 'login_name'));
        &Out::add('<h3>'.$lweb::cgi->param('login_name').',<br>please enter your password<br>for "'.$lweb::cgi->escapeHTML($lweb::cgi->param('list')).'":</h3>');
        &Out::add('<P><dl>');
    }

    &Out::add('<dd><b>Your password:</b>');
    &Out::add($lweb::cgi->password_field(-name => 'login_password', -size => 20, -maxlength => 250));
    &Out::add('<br><font size=2>(leave blank if you have no personal password)</font>');
    &Out::add('<p>');
    &Out::add('<dd>');
    &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Click here to enter '.$lweb::cgi->param('list')));
    &Out::add('<br></dl>');
    &Out::add(&lweb::html_save_common_fields);
    &Out::add('</form>');
    &Out::add('</td></tr>');
    &Out::add('<tr><td>');

    if ($member_login == 0) {
        if (($ThisAttribs{'Security'} ne 'closed') || ($ThisAttribs{'Visitors'} eq 'T')) {
            &Out::add('<hr size=1>');
            &Out::add('<h3>If you are not a member of "'.$lweb::cgi->param('list').'", please choose:</h3>');
        }
        &Out::add('<P><dl>');

        if ($ThisAttribs{'Security'} ne 'closed') {
            &Out::add($lweb::cgi->startform(-action => &lweb::HrefThisScript.'?join='.$lweb::cgi->param('list')));
            &Out::add(&lweb::html_save_common_fields);
            $lweb::cgi->param('page', 'user_join');
            $lweb::cgi->param('user_context', 'create');
            &Out::add($lweb::cgi->hidden(-name => 'user_context'));
            &Out::add($lweb::cgi->hidden(-name => 'page'));
            &Out::add('<dd>');
            &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Join '.$lweb::cgi->param('list')));
            &Out::add('<p>');
            &Out::add('</form>');
        }

        # disabled until this page actually works
        #if ($ThisAttribs{'AllowInfo'} eq 'TT') {
        #    &Out::add(&lweb::href_this_bookmark);
        #    &Out::add(&lweb::html_save_common_fields);
        #    $lweb::cgi->param('page', 'user_info');
        #    &Out::add($lweb::cgi->hidden(-name => 'page'));
        #    &Out::add('<dd>');
        #    &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Get Information'));
        #    &Out::add('<p>');
        #    $lweb::cgi->param('info_context', 'visitor');
        #    &Out::add($lweb::cgi->hidden(-name => 'info_context'));
        #    &Out::add('</form>');
        #    #&Out::add($lweb::cgi->endform);
        #}

        if ($ThisAttribs{'Visitors'} eq 'T') {
            &Out::add($lweb::cgi->startform(-action => &lweb::HrefThisScript.'?visit='.$lweb::cgi->param('list')));
            &Out::add(&lweb::html_save_common_fields);
            $lweb::cgi->param('login_id', '-1');
            &Out::add($lweb::cgi->hidden(-name => 'login_id'));
            $lweb::cgi->param('page', 'user1');
            &Out::add($lweb::cgi->hidden(-name => 'page'));
            &Out::add('<dd>');
            &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Visit '.$lweb::cgi->param('list').' without joining'));
            &Out::add('</form>');
        }
    }

    &Out::add('</dl>');
    &Out::add("<hr size=1>");
    &Out::add($lweb::cgi->startform(-action => &lweb::HrefThisScript.'?join='.$lweb::cgi->param('list')));
    &Out::add(&lweb::html_save_common_fields);
    $lweb::cgi->param('page', 'get_password');
    &Out::add($lweb::cgi->hidden(-name => 'page'));
    &Out::add('<h3>Did you forget your password?</h3><dd>If so, type your email address here:<br>');
    &Out::add('<dd>');
    &Out::add($lweb::cgi->textfield(-name => 'email_addr', -size => 20, -maxlength => 250));
    &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Get password'));
    &Out::add('<p>');
    &Out::add('</form>');

    &Out::add('</td></tr></table>');

    &Out::add(&lweb::html_bottom_user_page(""));
    &Out::add('</center>');
    &Out::send;
}

sub admin {
    &lweb::RetrieveSiteLogo;

    if ($lyris::admin_allowed != 1) {
        &lweb::not_allowed;
        return;
    };

    &Out::new_page('Lyris Administrator Login - '.$lweb::cgi->param('site_desc'));
    &Out::add(&lweb::html_top_site_admin('Administrator Login'));

    &Out::add('<table border=0><tr><td>');
    &Out::add(&lweb::href_this_bookmark);
    &Out::add($lweb::cgi->hidden(-name => 'text_mode', -default => $lweb::text_mode));
    &Out::add($lweb::cgi->hidden(-name => 'site'));
    &Out::add($lweb::cgi->hidden(-name => 'site_desc'));
    &Out::add($lweb::cgi->hidden(-name => 'site_url_owner'));
    &Out::add($lweb::cgi->hidden(-name => 'site_owner_gif'));
    &Out::add('<B>Name:</B> ');
    &Out::add($lweb::cgi->textfield(-name => 'login_name', -size => 40, -maxlength => 80));
    &Out::add('<P>');
    &Out::add('<B>Password:</B> ');
    &Out::add($lweb::cgi->password_field(-name => 'login_password', -size => 40, -maxlength => 80));
    &Out::add('<br><font size=2>(leave blank if you have no personal password)</font>');
    &Out::add('<p>');
    &Out::add($lweb::cgi->submit(-name => 'page', -value => 'List Admin'));
    &Out::add($lweb::cgi->submit(-name => 'page', -value => 'Site Admin'));
    &Out::add($lweb::cgi->submit(-name => 'page', -value => 'Server Admin'));
    &Out::add('</form>');
    &Out::add('</td></tr></table>');

    &Out::add(&lweb::html_bottom_site_admin(""));
    &Out::send;
    return;
}

sub site_admin {
    &lweb::RetrieveSiteLogo;
    my @sites;
    if (length($lweb::cgi->param('login_name')) < 1) {
        &lweb::send_generic_conf_page('You must enter a user name.');
        return;
    }

    my %ThisPerson = &lyris::PeopleAttribs ( $lweb::cgi->param('login_name'));
    my $nt_auth_ok;

    # check to see if they have the NT authorization module
    if ($lyris::nt_auth == 1) {
        do "lyntauth.pl";
        my $User = $lweb::cgi->param('login_name');
        my $Password = $lweb::cgi->param('login_password');
        if (&lyris::NTCheckPasswordIsValid($User, $Password)) {
            if (&lyris::NTCheckIfServerAdmin($User, $Password)) {
                $nt_auth_ok = 1;
                @sites=&lyris::SiteAll;
            }
            else {
                @sites = &lyris::NTReturnForWhichIsSiteAdmin($User, $Password, &lyris::SiteAll);
                if (scalar(@sites) > 0) {
                    $nt_auth_ok = 1;
                }
            }
        };
    };
    
    if ($nt_auth_ok != 1) {

        if (length($ThisPerson{'Name'}) < 1) {
            &lweb::send_generic_conf_page('The name "'.$lweb::cgi->param('login_name').'" was not found.');
            return;
        }
    
        if (&lweb::Trim(uc(($ThisPerson{'Password'})) ne &lweb::Trim(uc($lweb::cgi->param('login_password'))))) {
            &lweb::send_generic_conf_page('The password you specified is invalid.');
            return;
        }
    
        if ($ThisPerson{'ServerAdm'} ne 'T') {
            if ($ThisPerson{'SiteAdmin'} ne 'T') {
                &lweb::send_generic_conf_page('Sorry, you are not a site administrator.');
                return;
            }
            @sites= split(/\|/, $ThisPerson{'WhatSites'});
            #&lyris::DisplayArray(@sites);
        }
        else {
            @sites=&lyris::SiteAll;
        }
        $lweb::cgi->param('login_id', $lweb::cgi->param('login_name'));
    };


    &Out::new_page('Choose site');
    &Out::add(&lweb::html_top_site_admin('Choose Site'));

    if (@sites < 1) {
        &lweb::send_generic_conf_page('You must first create a site with "server admin".');
    }
    elsif (@sites == 1) {
        $lweb::cgi->param('site_choose', $sites[0]);
        &lweb::site_admin2;
    }
    else {
        &Out::add(&lweb::href_this_bookmark);
        $lweb::cgi->param('page', 'site_admin2');
        &Out::add($lweb::cgi->hidden(-name => 'page'));
        &Out::add('<table border="0"><tr><td>');
        &Out::add('<h3>Choose a site to work on:</h3>');
        &Out::add('<ul>');
        my $Size = 15;
        if (@sites < 15) { $Size = @sites };
        $lweb::cgi->param('site_choose', $lweb::cgi->param('site'));
        &Out::add($lweb::cgi->scrolling_list(-name => 'site_choose', '-values' => \@sites, -default => $lweb::cgi->param('site'), '-size' => $Size));
        &Out::add('<p>');
        &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Choose'));
        &Out::add('</ul>');
        &Out::add('</td></tr><tr><td valign=top>');
        &Out::add('<tr><th>');
        &Out::add(&lweb::html_save_common_fields);
        &Out::add('</table>');
        &Out::add('</form>');
        &Out::add(&lweb::html_bottom_site_admin(""));
        &Out::send;
    }
}

sub site_admin2 {

    if ((length($lweb::cgi->param('site_choose')) > 0 ) && ($lweb::cgi->param('site_choose') ne $lweb::cgi->param('site'))) {
        $lweb::cgi->param('site_desc', '');
        $lweb::cgi->param('site_url_owner', '');
        $lweb::cgi->param('site_owner_gif', '');
        $lweb::cgi->param('site', $lweb::cgi->param('site_choose'));
        $lyris::site = $lweb::cgi->param('site_choose');
    }
    &lweb::RetrieveSiteLogo;

    &Out::new_page('Lyris Site Admin Menu - '.$lweb::cgi->param('site_desc'));
    &Out::add(&lweb::html_top_site_admin('Site Admin Menu'));

    &Out::add(&lweb::href_this_bookmark);
    &Out::add('<table border="0"><tr><td>');

    &Out::add($lweb::cgi->submit(-name => 'page', -value => 'Site Info'));
    $lweb::cgi->param('site_context', 'edit');
    &Out::add($lweb::cgi->hidden(-name => 'site_context'));
    &Out::add('</td></tr><tr><td>');

    &Out::add($lweb::cgi->submit(-name => 'page', -value => 'Topics'));
    &Out::add('</td></tr><tr><td>');

    &Out::add($lweb::cgi->submit(-name => 'page', -value => 'Mailing lists'));
    &Out::add('</td></tr><tr><td>');

    &Out::add($lweb::cgi->submit(-name => 'page', -value => 'Documents'));
    &Out::add('</td></tr><tr><td>');

    &Out::add($lweb::cgi->submit(-name => 'page', -value => 'Action Phrases'));
    &Out::add('</td></tr><tr><td>');

    $lweb::cgi->param('respond_context', 'site');
    &Out::add($lweb::cgi->hidden(-name => 'respond_context'));
    &Out::add($lweb::cgi->submit(-name => 'page', -value => 'Auto-responders'));
    &Out::add('</td></tr><tr><td>');

    &Out::add($lweb::cgi->submit(-name => 'page', -value => 'People'));
    &Out::add('</td></tr><tr><td>');

    #$lweb::cgi->param('log_context', 'site');
    #&Out::add($lweb::cgi->hidden(-name => 'log_context'));
    #&Out::add($lweb::cgi->submit(-name => 'page', -value => 'Log'));
    #&Out::add('</td></tr><tr><td>');
    
    &Out::add($lweb::cgi->submit(-name => 'page', -value => 'List Admin'));
    &Out::add('</td></tr><tr><td>');

    &Out::add(&lweb::html_save_common_fields);
    &Out::add('</dl>');
    &Out::add('</td></tr>');
    &Out::add('</table>');
    &Out::add('</form>');

    &Out::add(&lweb::html_bottom_site_admin("SiteAdminMenu"));
    &Out::send;
}

sub list_admin {
    &lweb::RetrieveListLogo;

    if (length($lweb::cgi->param('login_name')) < 1) {
        &lweb::send_generic_conf_page('You must enter a user name.');
        return;
    }

    my @lists;
    my @sites;

    my %ThisPerson = &lyris::PeopleAttribs ( $lweb::cgi->param('login_name'));
    if (length($ThisPerson{'Name'}) > 0) {
        # are they a server admin
        if ( ($ThisPerson{'ServerAdm'} eq 'T') && (uc(&lweb::Trim($ThisPerson{'Password'}))) eq uc(&lweb::Trim($lweb::cgi->param('login_password')))) {
            @lists=&lyris::ListAll;
        }
        # are they a site admin?
        elsif ( ($ThisPerson{'SiteAdmin'} eq 'T') && (uc(&lweb::Trim($ThisPerson{'Password'}))) eq uc(&lweb::Trim($lweb::cgi->param('login_password')))) {

            @sites = split(/\|/, $ThisPerson{'WhatSites'});
            foreach $site(@sites) {
                undef @these_lists;
                @these_lists=&lyris::ListForSite($site);
                push(@lists, @these_lists);
            }
        }
    }

    # check in the list membership table
    if (@lists < 1) {
        my $pass = $lweb::cgi->param('login_password');
        @lists = &lyris::MemberWhatAdmin ( $lweb::cgi->param('login_name') , $pass );
    }

    # check to see if they have the NT authorization module
    if ((@lists < 1) && ($lyris::nt_auth == 1)) {
        do "lyntauth.pl";
        my $User = $lweb::cgi->param('login_name');
        my $Password = $lweb::cgi->param('login_password');

        if (&lyris::NTCheckPasswordIsValid($User, $Password)) {
            if (&lyris::NTCheckIfServerAdmin($User, $Password)) {
               @lists=&lyris::ListAll;
            }
            else {
                @sites = &lyris::NTReturnForWhichIsSiteAdmin($User, $Password, &lyris::SiteAll);
                if (scalar(@sites) > 0) {
                    foreach $site(@sites) {
                        undef @these_lists;
                        @these_lists=&lyris::ListForSite($site);
                        push(@lists, @these_lists);
                    }
                }
                else {
                    push(@lists, &lyris::NTReturnForWhichIsListAdmin($User, $Password, &lyris::ListAll));
                }
            }
        }
    }

    $lweb::cgi->param('login_id', $lweb::cgi->param('login_name'));

    &Out::new_page('Choose list');
    &Out::add(&lweb::html_top_site_admin('Choose List'));

    if (@lists < 1) {
        &lweb::send_generic_conf_page('You are not the administrator of a mailing list.');
    }
    elsif (@lists == 1) {
        $lweb::cgi->param('list', $lists[0]);
        &lweb::list_admin2;
    }
    else {
        &Out::add(&lweb::href_this_bookmark);
        $lweb::cgi->param('page', 'list_admin2');
        &Out::add($lweb::cgi->hidden(-name => 'page'));
        &Out::add('<table border="0"><tr><td>');
        &Out::add('<h3>Choose a list to work on:</h3>');
        &Out::add('<ul>');
        my $Size = 15;
        if (@lists < 15) { $Size = @lists };
        &Out::add($lweb::cgi->scrolling_list(-name => 'list', '-values' => \@lists, '-size' => $Size));
        &Out::add('<p>');
        &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Choose'));
        &Out::add('</ul>');
        &Out::add('</td></tr><tr><td valign=top>');
        &Out::add('<tr><th>');
        $lweb::cgi->delete('list');
        &Out::add(&lweb::html_save_common_fields);
        &Out::add('</table>');
        &Out::add('</form>');

        &Out::add(&lweb::html_bottom_list_admin(""));
        &Out::add('</center>');
        &Out::send;
    }
}

sub list_admin2 {

    &lweb::RetrieveListLogo;

    if (length($lweb::cgi->param('list')) < 1) {
        &lweb::send_list_admin_conf_page('You must first choose a mailing list');
        return;
    }

    &Out::new_page('Lyris List Admin Menu - '.$lweb::cgi->param('list'));
    &Out::add(&lweb::html_top_list_admin('List Admin: '.$lweb::cgi->param('list')));

    &Out::add(&lweb::href_this_bookmark);
    &Out::add(&lweb::html_save_common_fields);
    &Out::add('<table border="0"><tr><td>');

    &Out::add($lweb::cgi->submit(-name => 'page', -value => 'List Info'));
    &Out::add('</td></tr><tr><td>');

    $lweb::cgi->param('list_context', 'list_admin');
    &Out::add($lweb::cgi->hidden(-name => 'list_context'));
    &Out::add($lweb::cgi->hidden(-name => 'list'));
    &Out::add($lweb::cgi->submit(-name => 'page', -value => 'Members'));
    &Out::add('</td></tr><tr><td>');

    &Out::add($lweb::cgi->submit(-name => 'page', -value => 'Moderate'));
    &Out::add('</td></tr><tr><td>');

    &Out::add($lweb::cgi->submit(-name => 'page', -value => 'Documents'));
    $lweb::cgi->param('doc_context', 'list');
    &Out::add($lweb::cgi->hidden(-name => 'doc_context'));
    &Out::add('</td></tr><tr><td>');

    $lweb::cgi->param('phrase_context', 'list');
    &Out::add($lweb::cgi->hidden(-name => 'phrase_context'));
    &Out::add($lweb::cgi->submit(-name => 'page', -value => 'Action Phrases'));
    &Out::add('</td></tr><tr><td>');

    $lweb::cgi->param('respond_context', 'list');
    &Out::add($lweb::cgi->hidden(-name => 'respond_context'));
    &Out::add($lweb::cgi->submit(-name => 'page', -value => 'Auto-responders'));
    &Out::add('</td></tr><tr><td>');

    $lweb::cgi->param('mail_access_mode', 'list');
    &Out::add($lweb::cgi->hidden(-name => 'mail_access_mode'));
    &Out::add($lweb::cgi->submit(-name => 'page', -value => 'Incoming Mail'));
    &Out::add('</td></tr><tr><td>');

    &Out::add($lweb::cgi->submit(-name => 'page', -value => 'Outgoing Mail'));
    &Out::add('</td></tr><tr><td>');
    
    #$lweb::cgi->param('log_context', 'list');
    #&Out::add($lweb::cgi->hidden(-name => 'log_context'));
    #&Out::add($lweb::cgi->submit(-name => 'page', -value => 'Log'));
    #&Out::add('</td></tr><tr><td>');

    &Out::add($lweb::cgi->submit(-name => 'page', -value => 'Enter List'));

    &Out::add('</form>');
    &Out::add('</td></tr></table>');

    #&Out::add($lweb::cgi->submit(-name => 'page', -value => 'Log'));
    #&Out::add('</td></tr><tr><td>');

    &Out::add(&lweb::html_bottom_site_admin("ListAdminMenu"));
    &Out::send;
}

sub site_edit1 {

    if ($lweb::cgi->param('button') eq 'Delete Site') {

        if ($lweb::cgi->param('confirmed') ne 'on') {
            &lweb::send_server_admin_conf_page('Sorry, but you did not click the<br>"Are your sure?" check box.', "In order to delete a Site, you must check the<br>\"Are your sure\" check box before pressing Delete.<p>This is a safety precaution to ensure that you<br>do not accidentally delete something important.<p>Please go back to the previous page and click the<br>\"Are you sure?\" check box if you are certain you<br>want to do delete this site.  Or, you can:");
            return;
        }

        my %Topics = &lyris::TopicAllLogo($lweb::cgi->param('Name'));
        my $topic_count = keys(%Topics);
        if ($topic_count > 0) {
            &lweb::send_server_admin_conf_page('Sorry, cannot delete site while topics exist.', 'Before you can delete a site, you must first delete all objects<br>within that site, such as topics, auto-responders, mailing lists<br> and members.  This is a security precaution.');
            return;
        }

        my $delete_result;
        $delete_result = &lyris::SiteDelete($lweb::cgi->param('Name'));

        if ($delete_result eq '1') {
            $lweb::cgi->param('site_desc', '');
            $lweb::cgi->param('site_url_owner', '');
            $lweb::cgi->param('site_owner_gif', '');
            &lweb::RetrieveSiteLogo;
            &lweb::send_server_admin_conf_page('Deleted site: '.$lweb::cgi->param('Name'));
        }
        else {
            &lweb::send_server_admin_conf_page('Failed to delete site: '.$lweb::cgi->param('Name'), &lweb::html_bug_report);
        }
        return;
    }

    # we always get site attribs rather than caching them, since we need them anyway for editing on this page

    # if they came in through the server admin menu, then
    if (($lweb::cgi->param('button') eq 'Clone Site') || ($lweb::cgi->param('button') eq 'Edit Site')) {
        my $new_site = $lweb::cgi->param('Name');
        if (length($new_site) > 0) {
            $lweb::cgi->param('site', $new_site);
        }
    }

    my %ThisSiteAttribs = &lweb::getSiteAttribs;
    my $site_desc = $lweb::cgi->escapeHTML( $ThisSiteAttribs{'Desc'});
    my $site_url_owner = $ThisSiteAttribs{'URLOwner'};
    my $site_owner_gif = $ThisSiteAttribs{'OwnerGIF'};

    #my %CountryLabels = &lyris::CountryEngNat;
    #my @Countries = &lweb::ConvertAssoc2VSortArray(%CountryLabels);

    my %LanguageLabels = &lyris::CountryLangListEngNat;
    my @Languages = &lweb::ConvertAssoc2VSortArray(%LanguageLabels);

    if (($lweb::cgi->param('site_context') eq 'create') && ($lweb::cgi->param('button') ne 'Clone Site') && ($lweb::cgi->param('button') ne 'Edit Site')) {
        $lweb::cgi->param('Name', '');
        &Out::new_page('Create a New Site');
        &Out::add(&lweb::html_top_site_admin('Create a New Site'));
    }
    elsif (($lweb::cgi->param('site_context') eq 'edit') || ($lweb::cgi->param('button') eq 'Clone Site') || ($lweb::cgi->param('button') eq 'Edit Site')) {
        $lweb::cgi->param('Name', $ThisSiteAttribs{'Name'});
        $lweb::cgi->param('DomainName', $ThisSiteAttribs{'DomainName'});
        $lweb::cgi->param('Country', $ThisSiteAttribs{'Country'});
        $lweb::cgi->param('City', $ThisSiteAttribs{'City'});
        $lweb::cgi->param('URLOwner', $ThisSiteAttribs{'URLOwner'});
        $lweb::cgi->param('URLLyris', $ThisSiteAttribs{'URLLyris'});
        $lweb::cgi->param('OwnerGIF', $ThisSiteAttribs{'OwnerGIF'});
        $lweb::cgi->param('MailAddr', $ThisSiteAttribs{'MailAddr'});
        $lweb::cgi->param('Desc', $ThisSiteAttribs{'Desc'});
        $lweb::cgi->param('Comments', $ThisSiteAttribs{'Comments'});
        $lweb::cgi->param('DefLang', $ThisSiteAttribs{'DefLang'});
        $lweb::cgi->param('MainAdmin', $ThisSiteAttribs{'MainAdmin'});
        $lweb::cgi->param('TechSupp', $ThisSiteAttribs{'TechSupp'});
        $lweb::cgi->param('WWWPort', $ThisSiteAttribs{'WWWPort'});

        if ($lweb::cgi->param('button') eq 'Clone Site') {
            &Out::new_page('Clone Site - '.$site_desc);
            &Out::add(&lweb::html_top_site_admin('Clone Site: "'.$lweb::cgi->param('Name').'"'));
            $lweb::cgi->param('Name', $ThisSiteAttribs{'Name'}."-clone");
            $lweb::cgi->param('site_context', 'create');
        }
        else {
            &Out::new_page('Edit Site Info - '.$site_desc);
            &Out::add(&lweb::html_top_site_admin('Edit Site: "'.$lweb::cgi->param('Name').'"'));
            $lweb::cgi->param('site_context', 'edit');
        }
    }
    else {
        &lweb::send_site_admin_conf_page('Unknown context!', &lweb::html_bug_report);
        return;
    }

    &Out::add(&lweb::href_this_bookmark);
    &Out::add(&lweb::TopOfGenericForm);
    &Out::add('<tr><td valign=top>');

    &Out::add(&lweb::FormGroup('Basic Settings'));
    if ($lweb::cgi->param('site_context') eq 'create') {
        &Out::add(&lweb::FormItem('Site Name', 'Single word which identifies this site (not seen by users).  eg: "shelby"', $lweb::cgi->textfield(-name => 'Name', -size => 40, -maxlength => 250), 1, 0, "SiteName"));
    }
    else {
        &Out::add($lweb::cgi->hidden(-name => 'Name'));
    }

    my @addresses= sort lowercasesort ('', &lweb::ArraySortAndUnDup(&lyris::DocTitleType("ADDRESS", "all"), &lyris::DocTitleType("ADDRESS", $lweb::cgi->param('site'))));

    my @people= sort lowercasesort (&lweb::ArraySortAndUnDup(&lyris::PeopleAll("all"), &lyris::PeopleAll($lweb::cgi->param('site'))));


    &Out::add(&lweb::FormItem('Internet<br>Host Name', 'Full Internet host name of this machine for this site (eg: lyris.shelby.com).<br>This is the name used for Reply-To: and From: in Lyris email from this site.', $lweb::cgi->textfield(-name => 'DomainName', -size => 40, -maxlength => 250), 1, 0, 'Host'));
    &Out::add(&lweb::FormItem('Description', 'short description of this site, eg: "Shelby Group Ltd." ', $lweb::cgi->textfield(-name => 'Desc', -size => 40, -maxlength => 250), 0, 0, "SiteDescription"));
    &Out::add(&lweb::FormItem('Site Logo', 'URL to site\'s GIF/JPEG logo.  eg: "/graphics/corplogo.gif"', $lweb::cgi->textfield(-name => 'OwnerGIF', -size => 40, -maxlength => 250), 0, 0, "SiteLogo"));
    &Out::add(&lweb::FormItem('URL', 'URL for this site.  eg: "http://www.shelby.com"', $lweb::cgi->textfield(-name => 'URLOwner', -size => 40, -maxlength => 250), 0, 0, "SiteURL"));

    &Out::add(&lweb::FormGroup('Informational'));
    &Out::add(&lweb::FormItem('Contact', 'Reference to main contact of this site (from people)', $lweb::cgi->popup_menu(-name => 'MainAdmin', '-values' => \@people), 0, 0, "SiteAdmin"));
    &Out::add(&lweb::FormItem('Tech', 'Reference to technical support contact for this site (from people)', $lweb::cgi->popup_menu(-name => 'TechSupp', '-values' => \@people), 0, 0, "Tech"));
    &Out::add(&lweb::FormItem('Language', 'Default language to use', $lweb::cgi->popup_menu(-name => 'DefLang', -default => 'English', '-values' => \@Languages, -labels => \%LanguageLabels), 0, 0, "Language"));
    &Out::add(&lweb::FormItem('Location', 'Location of this site, eg: "Oakland, California"', $lweb::cgi->textfield(-name => 'City', -size => 40, -maxlength => 250), 0, 0, "Location"));
    &Out::add(&lweb::FormItem('Address', 'Postal mailing address for this site (from documents)', $lweb::cgi->popup_menu(-name => 'MailAddr', '-values' => \@addresses ), 0, 0, "Address"));

    #&Out::add(&lweb::FormItem('Country', 'Country location of this site', $lweb::cgi->popup_menu(-name => 'Country', '-values' => \@Countries, -labels => \%CountryLabels, -default => 'USA Company')));
    #&Out::add(&lweb::FormItem('Lyris URL', 'URL to Lyris Web page for this site.  eg: "http://lyris.shelby.com/cgi-bin/lyris.pl"', $lweb::cgi->textfield(-name => 'URLLyris', -size => 40, -maxlength => 250), 0, 0, ""));
    #&Out::add(&lweb::FormItem('HTTP Port', 'What port to use for this web server.  eg: 80', $lweb::cgi->textfield(-name => 'WWWPort', -size => 8, -maxlength => 12, -default => 80)));
    &Out::add('</td></tr>');

    &Out::add('<tr><td colspan=2><br>');
    $lweb::cgi->param('page', 'site_edit2');
    &Out::add($lweb::cgi->hidden(-name => 'page'));
    &Out::add($lweb::cgi->hidden(-name => 'site_context'));

    &Out::add(&lweb::html_save_common_fields);

    &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Save').' '.$lweb::cgi->reset.' '.$lweb::cgi->submit(-name => 'button', -value => 'Do not save'));
    &Out::add('</td></tr></table>');
    &Out::add('</form>');

    &Out::add(&lweb::html_bottom_site_admin("CreateSite"));
    &Out::send;
}

sub site_edit2 {

    &lweb::RetrieveSiteLogo;
    if ($lweb::cgi->param('button') ne 'Save') {
        if ($lweb::cgi->param('site_context') eq 'edit') {
            &lweb::site_admin2;
            return;
        }
        else {
            &lweb::server_admin;
            return;
        }
    }
    else {
        my %ThisSiteAttribs;
        $ThisSiteAttribs{'Name'} = lc($lweb::cgi->param('Name'));
        $ThisSiteAttribs{'DomainName'} = $lweb::cgi->param('DomainName');
        $ThisSiteAttribs{'Country'} = $lweb::cgi->param('Country');
        $ThisSiteAttribs{'City'} = $lweb::cgi->param('City');
        $ThisSiteAttribs{'URLOwner'} = $lweb::cgi->param('URLOwner');
        $ThisSiteAttribs{'URLLyris'} = $lweb::cgi->param('URLLyris');
        $ThisSiteAttribs{'OwnerGIF'} = $lweb::cgi->param('OwnerGIF');
        $ThisSiteAttribs{'MailAddr'} = $lweb::cgi->param('MailAddr');
        $ThisSiteAttribs{'Desc'} = $lweb::cgi->param('Desc');
        $ThisSiteAttribs{'Comments'} = $lweb::cgi->param('Comments');
        $ThisSiteAttribs{'DefLang'} = $lweb::cgi->param('DefLang');
        $ThisSiteAttribs{'MainAdmin'} = $lweb::cgi->param('MainAdmin');
        $ThisSiteAttribs{'TechSupp'} = $lweb::cgi->param('TechSupp');
        $ThisSiteAttribs{'WWWPort'} = $lweb::cgi->param('WWWPort');

        if (index($ThisSiteAttribs{'DomainName'}, " ")  > 0) {
            if ($lweb::cgi->param('site_context') eq 'edit') {
                &lweb::send_site_admin_conf_page("Sorry, but the 'host name' cannot have spaces in it.<p>You should put the full name of this machine in that space.<p>For example: clio.lyris.net");
                return;
            }
            else {
                &lweb::send_server_admin_conf_page("Sorry, but the 'host name' cannot have spaces in it.<p>You should put the full name of this machine in that space.<p>For example: 'clio.lyris.net'");
                return;
            }
        }
        
        # reject hostname if it is a tcp/ip address
        if ($ThisSiteAttribs{'DomainName'} =~ /\d+\.\d+\.\d+\.\d+/) {
            if ($lweb::cgi->param('site_context') eq 'edit') {
                &lweb::send_site_admin_conf_page("Sorry, but the 'host name' cannot be a TCP/IP address.<br>It must be a real Internet hostname that people on the<br>Internet can reach.<p>You should put the full name of this machine in that space.<p>For example: clio.lyris.net");
                return;
            }
            else {
                &lweb::send_server_admin_conf_page("Sorry, but the 'host name' cannot be a TCP/IP address.<br>It must be a real Internet hostname that people on the<br>Internet can reach.<p>You should put the full name of this machine in that space.<p>For example: clio.lyris.net");
                return;
            }
        }

        if (index($ThisSiteAttribs{'Name'}, " ")  > 0) {
            if ($lweb::cgi->param('site_context') eq 'edit') {
                &lweb::send_site_admin_conf_page("Sorry, but the 'site name' cannot have spaces in it.<p>");
                return;
            }
            else {
                &lweb::send_server_admin_conf_page("Sorry, but the 'site name' cannot have spaces in it.<p>");
                return;
            }
        }

        if (length($ThisSiteAttribs{'DomainName'}) < 1) {
            if ($lweb::cgi->param('site_context') eq 'edit') {
                &lweb::send_site_admin_conf_page("Sorry, but the 'host' name is required.", "  This field holds the full host name to be used<br>in the Lyris email address.<p>For example: clio.lyris.net");
                return;
            }
            else {
                &lweb::send_server_admin_conf_page("Sorry, but the 'host' name is required.", "  This field holds the full host name to be used<br>in the Lyris email address.<p>For example: clio.lyris.net");
                return;
            }
        }

        my $delete_result;
        my $save_result;
        if ($lweb::cgi->param('site_context') eq 'edit') {

            $delete_result = '1';
            $save_result = &lyris::SiteUpdate(%ThisSiteAttribs);
        }
        elsif ($lweb::cgi->param('site_context') eq 'create') {
            if (length($lweb::cgi->param('Name')) < 1) {
                &lweb::send_server_admin_conf_page("Can't create: site name is required.", "Please go back to the previous page and enter a site name.<p>Or, press button to:");
                return;
            }

            %check_attribs = &lyris::SiteAttribs($lweb::cgi->param('Name'));
            if (length($check_attribs{'Name'}) > 0) {
                &lweb::send_site_admin_conf_page('A site by that name already exists!');
                return;
            }

            $save_result = &lyris::SiteCreate(%ThisSiteAttribs);
        }
        else {
            &lweb::send_site_admin_conf_page('Unknown context!', &lweb::html_bug_report);
        }

        if ($save_result eq '1') {
            if ($lweb::cgi->param('site_context') eq 'edit') {
                &lweb::send_site_admin_conf_page("Saved.");
            }
            else {
                $lweb::cgi->param('site_desc', $lweb::cgi->param('Desc'));
                $lweb::cgi->param('site_url_owner', $lweb::cgi->param('URLOwner'));
                $lweb::cgi->param('site_owner_gif', $lweb::cgi->param('OwnerGIF'));
                $lweb::cgi->param('site', lc($lweb::cgi->param('Name')));

                &Out::new_page('Information');
                &Out::add(&lweb::html_top_server_admin('Site Created'));
                &Out::add('<table border="0"><tr><td>');
                &Out::add(&lweb::FormToGoSomeplace("Click here to create a topic", 'site_topic2', '<h2>Your site was created.</h2>For your information, the email command address for this site is<br><a href="mailto:lyris@'.$lweb::cgi->param('DomainName').'">lyris@'.$lweb::cgi->param('DomainName').'</a> and the Lyris Web Interface URL for this<br>site is <a target="other" href="'.&lweb::HrefThisScript().'?site='.$lweb::cgi->param('Name').'">http://'.$lweb::cgi->param('DomainName').&lweb::HrefThisScript().'?site='.$lweb::cgi->param('Name').'</a><p><b>We recommend that you now create a topic in your site.</b><p>'));

                if (length($lweb::cgi->param('login_name')) > 0) {
                    &Out::add('<hr size=1>');
                    &Out::add(&lweb::FormToGoSomeplace("Go to the server admin menu", 'Server Admin', 'If you prefer, you can instead go to the<br>server admin menu.<p>'));
                }

                &Out::add('</td></tr><tr><td></td></tr>');
                &Out::add('</table>');
                &Out::add(&lweb::html_bottom_server_admin(""));
                &Out::send;
            }
        }
        else {
            if ($lweb::cgi->param('site_context') eq 'edit') {
                &lweb::send_site_admin_conf_page('Save failed!', &lweb::html_bug_report);
            }
            else {
                &lweb::send_server_admin_conf_page('Save failed!', &lweb::html_bug_report);
            }
        }
        return;
    }
}

sub site_topic1 {
    &lweb::RetrieveSiteLogo;

    my @topics=&lyris::TopicAll($lyris::site);

    &Out::new_page('Edit, create or delete a topic');
    &Out::add(&lweb::html_top_site_admin('Edit, Create or Delete a Topic'));

    &Out::add(&lweb::href_this_bookmark);
    &Out::add(&lweb::html_save_common_fields);
    $lweb::cgi->param('page', 'site_topic2');
    &Out::add($lweb::cgi->hidden(-name => 'page'));
    &Out::add('<table border="0"><tr><td>');

    if (@topics > 0) {
        &Out::add('<h3>Choose a command:</h3><ul>');
        &Out::add('<b>Edit or delete an existing topic:</b><br>');
        my $Size = 5;
        if (@topics < 5) { $Size = @topics };
        &Out::add($lweb::cgi->scrolling_list(-name => 'topic', '-values' => \@topics, '-size' => $Size));
        &Out::add('<p>');
        &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Edit Topic'));
        &Out::add(' ');
        &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Clone Topic'));
        &Out::add('<p>');
        &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Delete Topic'));
        &Out::add('<br><font size=-1>');
        &Out::add("Are you sure? ".$lweb::cgi->checkbox(-name => 'confirmed', -label => ''));
        &Out::add('</font>');

        &Out::add('</ul></td></tr><tr><td valign=top>');
    }

    &Out::add('<ul>');
    &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Create Topic'));
    &Out::add('</ul></td></tr><tr><td valign=top>');
    &Out::add('</td></tr>');
    &Out::add('</table>');
    &Out::add('</form>');
    &Out::add(&lweb::html_bottom_site_admin("Topics"));
    &Out::send;
}

sub site_topic2 {
    &lweb::RetrieveSiteLogo;

    if ((length($lweb::cgi->param('topic')) < 1) && (($lweb::cgi->param('button') eq 'Delete Topic') || ($lweb::cgi->param('button') eq 'Edit Topic'))) {
        &lweb::send_site_admin_conf_page('You must first choose a topic to act upon');
        return;
    }

    if ($lweb::cgi->param('button') eq 'Delete Topic') {

        if ($lweb::cgi->param('confirmed') ne 'on') {
            &lweb::send_site_admin_conf_page('Sorry, but you did not click the<br>"Are your sure?" check box.', "In order to delete a topic, you must check the<br>\"Are your sure\" check box before pressing Delete.<p>This is a safety precaution to ensure that you<br>do not accidentally delete something important.<p>Please go back to the previous page and click the<br>\"Are you sure?\" check box if you are certain you<br>want to do delete this topic.  Or, you can:");
            return;
        }

        my @mlists = &lyris::ListForTopicAll($lweb::cgi->param('topic'));
        my $list_count = scalar(@mlists);
        if ($list_count > 0) {
            &lweb::send_site_admin_conf_page('Sorry, cannot delete a topic while mailing lists exist.', 'Before you can delete a topic, you must first delete (or move<br>to another topic) all the mailing lists within that topic. This<br>is a security precaution.');
            return;
        }

        my $delete_result;
        my $topic_name = $lweb::cgi->param('topic');
        $delete_result = &lyris::TopicDelete($topic_name);

        if ($delete_result eq '1') {
            &lweb::send_site_admin_conf_page("Deleted.");
        }
        else {
            &lweb::send_site_admin_conf_page('Delete failed!', &lweb::html_bug_report);
        }
        return;
    }

    my %LanguageLabels = &lyris::CountryLangListEngNat;
    my @Languages = &lweb::ConvertAssoc2VSortArray(%LanguageLabels);

    my @orgs = ('', &lweb::ArraySortAndUnDup(&lyris::DocTitleType("ORGANIZATION", "all"), &lyris::DocTitleType("ORGANIZATION", $lweb::cgi->param('site'))));
    my @abouts = ('', &lweb::ArraySortAndUnDup(&lyris::DocTitleType("ABOUT", "all"), &lyris::DocTitleType("ABOUT", $lweb::cgi->param('site'))));
    my @people=(&lweb::ArraySortAndUnDup(&lyris::PeopleAll("all"), &lyris::PeopleAll($lweb::cgi->param('site'))));
    my $view_state;

    if (($lweb::cgi->param('button') eq 'Edit Topic') || ($lweb::cgi->param('button') eq 'Clone Topic')) {
        $view_state = 'edit';
        $lweb::cgi->param('Title', $lweb::cgi->param('topic'));
        my %ThisAttribs = &lyris::TopicAttribs($lweb::cgi->param('topic'));;
        $lweb::cgi->param('Title', $ThisAttribs{'Title'});
        $lweb::cgi->param('Desc', $ThisAttribs{'Desc'});
        $lweb::cgi->param('DescLong', $ThisAttribs{'DescLong'});
        $lweb::cgi->param('Comment', $ThisAttribs{'Comment'});
        $lweb::cgi->param('SponsOrg', $ThisAttribs{'SponsOrg'});
        $lweb::cgi->param('URLTopic', $ThisAttribs{'URLTopic'});
        $lweb::cgi->param('URLLogo', $ThisAttribs{'URLLogo'});
        $lweb::cgi->param('Keywords', $ThisAttribs{'Keywords'});
        $lweb::cgi->param('PrimLang', $ThisAttribs{'PrimLang'});
        $lweb::cgi->param('SecLang', $ThisAttribs{'SecLang'});
        $lweb::cgi->param('Admin', $ThisAttribs{'Admin'});
        $lweb::cgi->param('URLOrgLogo', $ThisAttribs{'URLOrgLogo'});
        $lweb::cgi->param('SiteName', $ThisAttribs{'SiteName'});
        $lweb::cgi->param('Hidden', $ThisAttribs{'Hidden'});
        if ($lweb::cgi->param('button') eq 'Clone Topic') {
            &Out::new_page('Clone Topic');
            &Out::add(&lweb::html_top_site_admin('Clone Topic: "'.$lweb::cgi->param('Title').'"'));
            $view_state = 'create';
            $lweb::cgi->param('Title', $lweb::cgi->param('Title')."-clone");
        }
        else {
            &Out::new_page('Edit Topic');
            &Out::add(&lweb::html_top_site_admin('Edit Topic: "'.$lweb::cgi->param('Title').'"'));
        }
    }
    else {
        $view_state = 'create';
        &Out::new_page('Create a New Topic');
        &Out::add(&lweb::html_top_site_admin('Create a New Topic'));
    }

    &Out::add(&lweb::href_this_bookmark);
    &Out::add(&lweb::TopOfGenericForm);
    &Out::add('<tr><td valign=top>');

    &Out::add(&lweb::FormGroup('Basic Settings'));
    if ($view_state eq 'create') {
        &Out::add(&lweb::FormItem('Topic name', 'Single word, short identifying phrase (displayed on Lyris main menu).  eg: "sports"', $lweb::cgi->textfield(-name => 'Title', -size => 40, -maxlength => 250), 1, 0, "TopicName"));
    }
    else {
        &Out::add($lweb::cgi->hidden(-name => 'Title'));
    }

    my @hidden = ('F', 'T');
    my %hidden_index = ('F' => 'No, do not hide this topic, have it be visible in the web interface', 'T' => 'Yes, hide this topic, do not have it be visible in the web interface');

    &Out::add(&lweb::FormItem('Description', 'Short description of this topic', $lweb::cgi->textfield(-name => 'Desc', -size => 40, -maxlength => 250), 1, 0, "TopicDescription"));
    &Out::add(&lweb::FormItem('Logo', 'URL to GIF/JPEG topic logo', $lweb::cgi->textfield(-name => 'URLLogo', -size => 40, -maxlength => 250), 0, 0, "Logo"));
    &Out::add(&lweb::FormItem('Hide', 'Hide this topic from users?', $lweb::cgi->popup_menu(-name => 'Hidden', '-values' => \@hidden, -labels => \%hidden_index), 0, 0, 'HideTopic'));
    #&Out::add(&lweb::FormItem('Home page', 'URL to topic\'s home page', $lweb::cgi->textfield(-name => 'URLTopic', -size => 40, -maxlength => 250), 0, 0, "HomePage"));
    #&Out::add(&lweb::FormItem('Sponsor\'s logo', 'URL to a gif/jpeg logo for this organization', $lweb::cgi->textfield(-name => 'URLOrgLogo', -size => 40, -maxlength => 250), 0, 0, "SponsorLogo"));

    &Out::add(&lweb::FormGroup('Informational'));
    &Out::add(&lweb::FormItem('Keywords', 'Keywords which describe this topic', $lweb::cgi->textfield(-name => 'Keywords', -size => 40, -maxlength => 250), 0, 0, "TopicKeywords"));
    &Out::add(&lweb::FormItem('#1 language', 'Primary language used for this topic', $lweb::cgi->popup_menu(-name => 'PrimLang', -default => 'English', '-values' => \@Languages, -labels => \%LanguageLabels), 0, 0, "FirstLanguage"));
    &Out::add(&lweb::FormItem('#2 language', 'Secondary language used for this topic', $lweb::cgi->popup_menu(-name => 'SecLang', -default => 'English', '-values' => \@Languages, -labels => \%LanguageLabels), 0, 0, "SecondLanguage"));
    &Out::add(&lweb::FormItem('Contact', 'Person reponsible for this topic (link to people)', $lweb::cgi->popup_menu(-name => 'Admin', '-values' => \@people), 0, 0, "TopicAdmin"));
    &Out::add(&lweb::FormItem('Long description', 'Long description of this topic (from documents)', $lweb::cgi->popup_menu(-name => 'DescLong', '-values' => \@abouts), 0, 0, "LongDescription"));
    &Out::add(&lweb::FormItem('Comment', 'Comment about this topic (from documents)', $lweb::cgi->popup_menu(-name => 'Comment', '-values' => \@abouts), 0, 0, "Comment2"));
    &Out::add(&lweb::FormItem('Sponsor', 'Organization that is sponsoring this topic (from documents)', $lweb::cgi->popup_menu(-name => 'SponsOrg', '-values' => \@orgs), 0, 0, "TopicSponsor"));
    &Out::add('</td></tr>');
    &Out::add('<tr><td colspan=2><br>');

    $lweb::cgi->param('page', 'site_topic3');
    &Out::add($lweb::cgi->hidden(-name => 'page'));

    $lweb::cgi->param('view_state', $view_state);
    &Out::add($lweb::cgi->hidden(-name => 'view_state'));

    &Out::add(&lweb::html_save_common_fields);
    &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Save').' '.$lweb::cgi->reset.' '.$lweb::cgi->submit(-name => 'button', -value => 'Do not save'));

    &Out::add('</td></tr>');
    &Out::add('</table>');
    &Out::add('</form>');

    &Out::add(&lweb::html_bottom_site_admin("CreateTopicPage"));
    &Out::send;
}

sub site_topic3 {

    my %ThisAttribs;
    $ThisAttribs{'Title'} = lc($lweb::cgi->param('Title'));
    $ThisAttribs{'Desc'} = $lweb::cgi->param('Desc');
    $ThisAttribs{'DescLong'} = $lweb::cgi->param('DescLong');
    $ThisAttribs{'Comment'} = $lweb::cgi->param('Comment');
    $ThisAttribs{'SponsOrg'} = $lweb::cgi->param('SponsOrg');
    $ThisAttribs{'URLTopic'} = $lweb::cgi->param('URLTopic');
    $ThisAttribs{'URLLogo'} = $lweb::cgi->param('URLLogo');
    $ThisAttribs{'Keywords'} = $lweb::cgi->param('Keywords');
    $ThisAttribs{'PrimLang'} = $lweb::cgi->param('PrimLang');
    $ThisAttribs{'SecLang'} = $lweb::cgi->param('SecLang');
    $ThisAttribs{'Admin'} = $lweb::cgi->param('Admin');
    $ThisAttribs{'URLOrgLogo'} = $lweb::cgi->param('URLOrgLogo');
    $ThisAttribs{'SiteName'} = $lyris::site;
    $ThisAttribs{'Hidden'} = $lweb::cgi->param('Hidden');

    if ($lweb::cgi->param('button') ne 'Save') {
        &lweb::site_admin2;
    }
    else {

        if ($lweb::cgi->param('view_state') eq 'create') {
            if (length($lweb::cgi->param('Title')) < 1) {
                &lweb::send_site_admin_conf_page('The topic title name is required', 'Please use your browser to go the previous<br>page and enter a topic title name.<p>Or, press button to:' );
                return;
            }

            my %TopAttrib = &lyris::TopicAttribs ( $ThisAttribs{'Title'} );

            if (length($TopAttrib{'Title'}) > 0) {
                &lweb::send_site_admin_conf_page("Sorry, but a Topic named \"".$ThisAttribs{'Title'}."\" already<br>exists on this Lyris Server.");
                return;
            }

            my $save_result = &lyris::TopicCreate(%ThisAttribs);

            if ($save_result eq '1') {

                &Out::new_page('Topic Created');
                &Out::add(&lweb::html_top_site_admin('Topic Created'));
                &Out::add('<table border="0"><tr><td>');
                &Out::add(&lweb::FormToGoSomeplace("Create Mailing List", 'site_mlist2', '<h2>Your topic was created.</h2><b>We recommend that you now create a<BR>mailing list for this topic.</b><p>'));

                if (length($lweb::cgi->param('login_name')) > 0) {
                    &Out::add('<hr size=1>');
                    &Out::add(&lweb::FormToGoSomeplace("Go to the site admin menu", 'site_admin2', 'If you prefer, you can instead go to the<br>site admin menu.<p>'));
                }

                &Out::add('</td></tr><tr><td></td></tr>');
                &Out::add('</table>');
                &Out::add(&lweb::html_bottom_site_admin(""));
                &Out::send;

            }
            else {
                &lweb::send_site_admin_conf_page('Save failed!', &lweb::html_bug_report);
            }
            return;
        }
        elsif ($lweb::cgi->param('view_state') eq 'edit') {
            my $save_result = &lyris::TopicUpdate(%ThisAttribs);

            if ($save_result eq '1') {
                &lweb::send_site_admin_conf_page("Saved.");
            }
            else {
                &lweb::send_site_admin_conf_page('Save failed!', &lweb::html_bug_report);
            }
            return;
        }
        else {
            &lweb::send_site_admin_conf_page('Unknown command!', &lweb::html_bug_report);
        }
    }
}

sub site_mlist1 {
    &lweb::RetrieveSiteLogo;

    my @topics=&lyris::TopicAll($lyris::site);
    if (@topics < 1) {
        &Out::new_page('Information');
        &Out::add(&lweb::html_top_server_admin('Mailing List'));
        &Out::add('<table border="0"><tr><td>');
        &Out::add(&lweb::FormToGoSomeplace("Click here to create a topic", 'site_topic2', '<h3>You must first create a topic.</h3>Before you can create a mailing list, you must first<br>have created at least one topic for this site.<p>'));
        
        &Out::add('</td></tr><tr><td></td></tr>');
        &Out::add('</table>');
        &Out::add(&lweb::html_bottom_server_admin(""));
        &Out::send;
        return;
    }

    my @mlists;
    foreach $topic(@topics) {
        &lweb::message("topic: $topic");
        @mlists = sort (@mlists, &lyris::ListForTopicAll($topic));
        &lweb::message("lists: ".join(",", @mlists));
    }

    &Out::new_page('Edit, create or delete a mailing list');
    &Out::add(&lweb::html_top_site_admin('Edit, Create or Delete a Mailing List'));

    &Out::add(&lweb::href_this_bookmark);
    $lweb::cgi->param('page', 'site_mlist2');
    &Out::add($lweb::cgi->hidden(-name => 'page'));
    &Out::add('<table border="0"><tr><td>');

    if (@mlists > 0) {
        &Out::add('<h3>Choose a command:</h3>');
        &Out::add('<ul><b>Edit or delete an existing mailing list:</b><br>');
        my $Size = 15;
        if (@mlists < 15) { $Size = @mlists };
        &Out::add($lweb::cgi->scrolling_list(-name => 'list', '-values' => \@mlists, '-size' => $Size));
        &Out::add('<p>');
        &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Edit Mailing List'));
        &Out::add(' ');
        &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Clone Mailing List'));
        &Out::add('<p>');
        &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Clone Mailing List and copy all members'));
        &Out::add('<p>');
        &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Delete Mailing List'));
        &Out::add('<br><font size=-1>');
        &Out::add("Are you sure? ".$lweb::cgi->checkbox(-name => 'confirmed', -label => ''));
        &Out::add('</font>');
        &Out::add('</ul></td></tr><tr><td valign=top>');
    }

    $lweb::cgi->delete('list');
    &Out::add(&lweb::html_save_common_fields);
    &Out::add('<ul>');
    &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Create Mailing List'));
    &Out::add('</ul></td></tr><tr><td valign=top>');
    &Out::add('</td></tr>');
    &Out::add('</table>');
    &Out::add('</form>');
    &Out::add(&lweb::html_bottom_site_admin("MailingLists"));
    &Out::send;
}

sub site_mlist2 {

    &lweb::RetrieveSiteLogo;

    if ((length($lweb::cgi->param('list')) < 1) && (($lweb::cgi->param('button') eq 'Delete Mailing List') || ($lweb::cgi->param('button') eq 'Clone Mailing List') || ($lweb::cgi->param('button') eq 'Clone Mailing List and copy all members') || ($lweb::cgi->param('button') eq 'Edit Mailing List'))) {
        &lweb::send_site_admin_conf_page('You must first choose a mailing list to act upon');
        return;
    }

    if ($lweb::cgi->param('button') eq 'Delete Mailing List') {

        if ($lweb::cgi->param('confirmed') ne 'on') {
            &lweb::send_site_admin_conf_page('Sorry, but you did not click the<br>"Are your sure?" check box.', "In order to delete a mailing list, you must check the<br>\"Are your sure\" check box before pressing Delete.<p>This is a safety precaution to ensure that you<br>do not accidentally delete something important.<p>Please go back to the previous page and click the<br>\"Are you sure?\" check box if you are certain you<br>want to do delete this mailing list.  Or, you can:");
            return;
        }

        my %members_index = &lyris::MemberFromListText($lweb::cgi->param('list'));
        my $member_count = keys(%members_index);
        if ($member_count > 0) {
            &lweb::send_site_admin_conf_page('Sorry, cannot delete mailing list while members exist.', 'Before you can delete a mailing list, you must first delete all members<br>within that mailing list.  This is a security precaution.');
            return;
        }


        my $delete_result;
        $delete_result = &lyris::ListDelete($lweb::cgi->param('list'));

        if ($delete_result eq '1') {
            &lweb::send_site_admin_conf_page('Deleted mailing list: '.$lweb::cgi->param('list'));
        }
        else {
            &lweb::send_site_admin_conf_page('Failed to delete mailing list: '.$lweb::cgi->param('list'), &lweb::html_bug_report);
        }
        return;
    }

    my @people= sort lowercasesort (&lweb::ArraySortAndUnDup(&lyris::PeopleAll("all"), &lyris::PeopleAll($lweb::cgi->param('site'))));

    my %LanguageLabels = &lyris::CountryLangListEngNat;
    my @Languages = &lweb::ConvertAssoc2VSortArray(%LanguageLabels);

    #my %orgs_labels = ('', '', &lyris::DocTitleTypeText("ORGANIZATION", "all"), &lyris::DocTitleTypeText("ORGANIZATION", $lweb::cgi->param('site')));
    #my @orgs = &lweb::ConvertAssoc2VSortArray(%orgs_labels);

    #my %abouts_labels = ('', '', &lyris::DocTitleTypeText("ABOUT", "all"), &lyris::DocTitleTypeText("ABOUT", $lweb::cgi->param('site')));
    #my @abouts = &lweb::ConvertAssoc2VSortArray(%abouts_labels);

    #my %hellos_labels = ('', '', &lyris::DocTitleTypeText("HELLO", "all"), &lyris::DocTitleTypeText("HELLO", $lweb::cgi->param('site')));
    #my @hellos = &lweb::ConvertAssoc2VSortArray(%hellos_labels);

    my @orgs = sort lowercasesort ('', &lweb::ArraySortAndUnDup(&lyris::DocTitleType("ORGANIZATION", "all"), &lyris::DocTitleType("ORGANIZATION", $lweb::cgi->param('site')), &lyris::DocTitleType("ORGANIZATION", "list: ".$lweb::cgi->param('list'))));
    my @abouts = sort lowercasesort ('', &lweb::ArraySortAndUnDup(&lyris::DocTitleType("ABOUT", "all"), &lyris::DocTitleType("ABOUT", $lweb::cgi->param('site')), &lyris::DocTitleType("ABOUT", "list: ".$lweb::cgi->param('list'))));
    my @hellos = sort lowercasesort ('', &lweb::ArraySortAndUnDup(&lyris::DocTitleType("HELLO", "all"), &lyris::DocTitleType("HELLO", $lweb::cgi->param('site')), &lyris::DocTitleType("HELLO", "list: ".$lweb::cgi->param('list'))));
    my @goodbyes = sort lowercasesort ('', &lweb::ArraySortAndUnDup(&lyris::DocTitleType("BYE", "all"), &lyris::DocTitleType("BYE", $lweb::cgi->param('site')), &lyris::DocTitleType("BYE", "list: ".$lweb::cgi->param('list'))));

    #my %goodbye_labels = ('', '', &lyris::DocTitleTypeText("BYE", "all"), &lyris::DocTitleTypeText("BYE", $lweb::cgi->param('site')));
    #my @goodbyes = &lweb::ConvertAssoc2VSortArray(%goodbye_labels);

    my $copy_all_members = 0;
    if ($lweb::cgi->param('button') eq 'Clone Mailing List and copy all members') {
        $lweb::cgi->param('button', 'Clone Mailing List');
        $copy_all_members = 1;
    }
    $lweb::cgi->param('copy_all_members', $copy_all_members);

    if ($lweb::cgi->param('button') eq 'Create Mailing List') {
        $lweb::cgi->param('Name', '');
        &Out::new_page('Create a New Mailing List');
        &Out::add(&lweb::html_top_site_admin('Create a New Mailing List'));

        $lweb::cgi->param('MessageFtr', "---\nYou are currently subscribed to \$subst('List.Name') as: \$subst('PurgeID')\nTo unsubscribe send email to \$subst('Email.UnSub')");
        $lweb::cgi->param('DigestFtr', $lweb::cgi->param('MessageFtr'));
        $lweb::cgi->param('HdrRemove', "received");

    }
    elsif (($lweb::cgi->param('button') eq 'Edit Mailing List') || ($lweb::cgi->param('button') eq 'Clone Mailing List') || ($lweb::cgi->param('list_context') eq 'list_admin')) {
        my %ThisAttribs = &lyris::ListAttribs($lweb::cgi->param('list'));

        $lweb::cgi->param('Name', $ThisAttribs{'Name'});
        $lweb::cgi->param('Topic', $ThisAttribs{'Topic'});
        $lweb::cgi->param('DescShort', $ThisAttribs{'DescShort'});
        $lweb::cgi->param('DescLong', $ThisAttribs{'DescLong'});
        $lweb::cgi->param('Comments', $ThisAttribs{'Comments'});
        $lweb::cgi->param('PrimLang', $ThisAttribs{'PrimLang'});
        $lweb::cgi->param('SecLang', $ThisAttribs{'SecLang'});
        $lweb::cgi->param('Admin', $ThisAttribs{'Admin'});
        $lweb::cgi->param('SponsOrg', $ThisAttribs{'SponsOrg'});
        $lweb::cgi->param('URLList', $ThisAttribs{'URLList'});
        $lweb::cgi->param('URLLogo', $ThisAttribs{'URLLogo'});
        $lweb::cgi->param('Keywords', $ThisAttribs{'Keywords'});
        $lweb::cgi->param('MessageHdr', $ThisAttribs{'MessageHdr'});
        $lweb::cgi->param('MessageFtr', $ThisAttribs{'MessageFtr'});
        $lweb::cgi->param('DigestHdr', $ThisAttribs{'DigestHdr'});
        $lweb::cgi->param('DigestFtr', $ThisAttribs{'DigestFtr'});
        $lweb::cgi->param('SMTPHdrs', $ThisAttribs{'SMTPHdrs'});
        $lweb::cgi->param('ArchivKeep', $ThisAttribs{'ArchivKeep'});
        $lweb::cgi->param('VisibGlobl', $ThisAttribs{'VisibGlobl'});
        $lweb::cgi->param('RelPending', $ThisAttribs{'RelPending'});
        $lweb::cgi->param('PrsrvXTags', $ThisAttribs{'PrsrvXTags'});
        $lweb::cgi->param('MaxMessNum', $ThisAttribs{'MaxMessNum'});
        $lweb::cgi->param('MaxMessSiz', $ThisAttribs{'MaxMessSiz'});
        $lweb::cgi->param('ConfInterv', $ThisAttribs{'ConfInterv'});
        $lweb::cgi->param('ActSuspect', $ThisAttribs{'ActSuspect'});
        $lweb::cgi->param('ActBouncng', $ThisAttribs{'ActBouncng'});
        $lweb::cgi->param('BouncngNum', $ThisAttribs{'BouncngNum'});
        $lweb::cgi->param('BouncngTim', $ThisAttribs{'BouncngTim'});
        $lweb::cgi->param('SndActMess', $ThisAttribs{'SndActMess'});
        $lweb::cgi->param('ListSubj', $ThisAttribs{'ListSubj'});
        $lweb::cgi->param('NoConfirm', $ThisAttribs{'NoConfirm'});
        $lweb::cgi->param('AdminSend', $ThisAttribs{'AdminSend'});
        $lweb::cgi->param('Security', $ThisAttribs{'Security'});
        $lweb::cgi->param('SubPasswd', $ThisAttribs{'SubPasswd'});
        $lweb::cgi->param('Moderated', $ThisAttribs{'Moderated'});
        $lweb::cgi->param('ApproveNum', $ThisAttribs{'ApproveNum'});
        $lweb::cgi->param('ReplyTo', $ThisAttribs{'ReplyTo'});
        $lweb::cgi->param('From', $ThisAttribs{'From'});
        $lweb::cgi->param('SMTPFrom', $ThisAttribs{'SMTPFrom'});
        $lweb::cgi->param('Visitors', $ThisAttribs{'Visitors'});
        $lweb::cgi->param('AllowInfo', $ThisAttribs{'AllowInfo'});
        $lweb::cgi->param('Hello', $ThisAttribs{'Hello'});
        $lweb::cgi->param('Goodbye', $ThisAttribs{'Goodbye'});
        $lweb::cgi->param('To', $ThisAttribs{'To'});
        $lweb::cgi->param('HdrRemove', $ThisAttribs{'HdrRemove'});
        $lweb::cgi->param('NoArchive', $ThisAttribs{'NoArchive'});
        $lweb::cgi->param('NoSearch', $ThisAttribs{'NoSearch'});
        $lweb::cgi->param('CleanAuto', $ThisAttribs{'CleanAuto'});
        $lweb::cgi->param('PgmBefore', $ThisAttribs{'PgmBefore'});
        $lweb::cgi->param('PgmAfter', $ThisAttribs{'PgmAfter'});
        $lweb::cgi->param('ArchivDays', $ThisAttribs{'ArchivDays'});
        $lweb::cgi->param('ArchivNum', $ThisAttribs{'ArchivNum'});
        $lweb::cgi->param('AnyonePost', $ThisAttribs{'AnyonePost'});
        $lweb::cgi->param('NoEmail', $ThisAttribs{'NoEmail'});
        $lweb::cgi->param('NoNNTP', $ThisAttribs{'NoNNTP'});
        $lweb::cgi->param('AllowCross', $ThisAttribs{'AllowCross'});
        $lweb::cgi->param('AllowDupe', $ThisAttribs{'AllowDupe'});
        $lweb::cgi->param('CrossClean', $ThisAttribs{'CrossClean'});
        $lweb::cgi->param('ConfNotify', $ThisAttribs{'ConfNotify'});
        $lweb::cgi->param('CleanDoc', $ThisAttribs{'CleanDoc'});
        $lweb::cgi->param('CleanDays', $ThisAttribs{'CleanDays'});
        $lweb::cgi->param('ConfDays', $ThisAttribs{'ConfDays'});
        $lweb::cgi->param('PrivDays', $ThisAttribs{'PrivDays'});
        $lweb::cgi->param('ExpireDays', $ThisAttribs{'ExpireDays'});
        $lweb::cgi->param('CleanNotif', $ThisAttribs{'CleanNotif'});
        $lweb::cgi->param('SimpleSub', $ThisAttribs{'SimpleSub'});
        $lweb::cgi->param('NameReqd', $ThisAttribs{'NameReqd'});
        $lweb::cgi->param('PasswdReqd', $ThisAttribs{'PasswdReqd'});
        $lweb::cgi->param('NoEmailSub', $ThisAttribs{'NoEmailSub'});
        $lweb::cgi->param('Banned', $ThisAttribs{'Banned'});
        $lweb::cgi->param('ConfUnsub', $ThisAttribs{'ConfUnsub'});
        $lweb::cgi->param('ReviewPerm', $ThisAttribs{'ReviewPerm'});
        $lweb::cgi->param('Hidden', $ThisAttribs{'Hidden'});
        $lweb::cgi->param('NoListHdr', $ThisAttribs{'NoListHdr'});
        $lweb::cgi->param('ErrReset', $ThisAttribs{'ErrReset'});
        $lweb::cgi->param('ErrHold', $ThisAttribs{'ErrHold'});
        $lweb::cgi->param('Anonymous', $ThisAttribs{'Anonymous'});
        $lweb::cgi->param('MaxPerUser', $ThisAttribs{'MaxPerUser'});
        $lweb::cgi->param('MaxQuoting', $ThisAttribs{'MaxQuoting'});
        $lweb::cgi->param('Transact', $ThisAttribs{'Transact'});
        $lweb::cgi->param('RelHour', $ThisAttribs{'RelHour'});
        $lweb::cgi->param('PostPass', $ThisAttribs{'PostPass'});
        $lweb::cgi->param('ModHdrDate', $ThisAttribs{'ModHdrDate'});
        
        if ($lweb::cgi->param('ErrReset') == 0) {
            $lweb::cgi->param('ErrReset', 5);
        }
        if ($lweb::cgi->param('ErrHold') == 0) {
            $lweb::cgi->param('ErrHold', 5);
        }

        $lweb::cgi->param('list_gif', $ThisAttribs{'URLLogo'});
        $lweb::cgi->param('list_url', $ThisAttribs{'URLList'});

        if ($lweb::cgi->param('button') eq 'Clone Mailing List') {
            &Out::new_page('Clone Mailing List - '.$lweb::cgi->param('list'));
            &Out::add(&lweb::html_top_list_admin('Clone Mailing List: "'.$lweb::cgi->param('list').'"'));
            $lweb::cgi->param('OriginalName', $ThisAttribs{'Name'});
            $lweb::cgi->param('Name', $ThisAttribs{'Name'}."-clone");
        }
        else {
            &Out::new_page('Edit Mailing List - '.$lweb::cgi->param('list'));
            &Out::add(&lweb::html_top_list_admin('Edit Mailing List: "'.$lweb::cgi->param('list').'"'));
        }
    }
    else {
        &lweb::send_site_admin_conf_page('Unknown context!', &lweb::html_bug_report);
        return;
    }

    &Out::add(&lweb::href_this_bookmark);
    &Out::add(&lweb::TopOfGenericForm);
    &Out::add('<tr><td valign=top>');

    &Out::add(&lweb::FormGroup('Basic Information'));
    if (($lweb::cgi->param('button') eq 'Create Mailing List') || ($lweb::cgi->param('button') eq 'Clone Mailing List')) {
        &Out::add(&lweb::FormItem('Name', 'One word name for this mailing list.  This will be its email address (eg: "jazztalk")', $lweb::cgi->textfield(-name => 'Name', -size => 40, -maxlength => 250), 1, 0, "ListName"));
        $lweb::cgi->param('mlist_state', 'create');
    }
    else {
        $lweb::cgi->param('mlist_state', 'edit');
        &Out::add($lweb::cgi->hidden(-name => 'Name'));
    }

    my @topics= &lyris::TopicAll($lyris::site);

    my @purge_after_days = (0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,25,30,40,45,50,60,90,120,150,180,210,240,270,300,330,365);
    foreach $item (@purge_after_days) {
        $purge_after_days_labels{$item} = "after $item days";
        if ($item == 0) {
            $purge_after_days_labels{$item} = "never purge";
        }
    }

    my @archive_days = (7, 14, 30, 180, 365, 1825, 0);
    my %archive_index = (7 => 'One week', 14 => 'Two weeks', 30 => 'One month', 180 => 'Six months', 365 => 'One year', 1825 => 'Five years', 0 => 'Forever');

    my @held_interval = (0, 1,2,3,4,5,6, 7, 10, 14, 30, 60);
    my %held_interval_labels;
    foreach $item (@held_interval) {
        $held_interval_labels{$item} = "notify held members every $item days";
    }
    $held_interval_labels{'0'} = "never notify held members";
    $held_interval_labels{'1'} = "notify held members every day";

    my @held_notify_days = (0, 1,2,3,4,5,6, 7, 10, 14, 30, 60, 90, 120, 240, 365);
    my %held_notify_days_labels;
    foreach $item (@held_notify_days) {
        $held_notify_days_labels{$item} = "notify held members for $item days";
    }
    $held_notify_days_labels{'0'} = "do not notify held members";
    $held_notify_days_labels{'1'} = "notify held members for one day";

    my @yes_no = ('F', 'T');
    my %yes_no_index = ('F' => 'No', 'T' => 'Yes');

    my %no_archives_index = ('F' => 'Yes, save and archive messages sent on this mailing list', 'T' => 'No, do not keep archives (digest and index mailings will not be available)');
    my %no_search_index = ('F' => 'Yes, archives of this mailing list should be searchable', 'T' => 'No, archives should not be searchable');
    my %no_hold_index = ('F' => 'Yes, members who bounce too much mail should be held', 'T' => 'No, never hold members, no matter how much mail they bounce');
    my %visitor_index = ('F' => 'No, do not allow visitors', 'T' => 'Yes, allow visitors');
    my %info_index = ('F' => 'No, do not allow non-members to see any information', 'T' => 'Yes, allow non-members to see the list information');
    my %admin_send_index = ('F' => 'No, normal members are also allowed to contribute', 'T' => 'Yes, only admins can contribute, all others are rejected.');
    my %global_index = ('F' => 'Yes, the list should be globally visible', 'T' => 'No, the list should not be globally visible.');
    my %subject_index = ('F' => 'No, leave the subject line untouched', 'T' => 'Yes, prepend the list name to the subject');
    my %xtags_index = ('F' => 'No, leave the X-tags untouched', 'T' => 'Yes, remove all X-tags');
    my %anyone_index = ('F' => 'No, only members are allowed to contribute to the list', 'T' => 'Yes, anyone can contribute to the list');
    my %no_email_index = ('F' => 'No, allow submissions by email, do not automatically reject them', 'T' => 'Yes, automatically reject any attempted submission by email');
    my %no_nntp_index = ('F' => 'Yes, make this list available as a secure Newsgroup', 'T' => 'No, do not make this list available as a secure Newsgroup');
    my %dupe_index = ('F' => 'No, duplicate postings should be rejected', 'T' => 'Yes, allow postings which appear identical');
    my %cross_post_index = ('F' => 'No, cross-posted messages should be rejected', 'T' => 'Yes, allow cross-posted messages');
    my %cross_clean_index = ('F' => 'Cross-posted copies should be sent to recipients as listed', 'T' => 'Make sure that multiple copies of cross-postings are removed');

    my @confirm = ('F', 'T');
    my %confirm_index = ('F' => 'Yes, require confirmation', 'T' => 'No, do not require confirmation');

    my %no_list_hdr_index = ('T' => 'Yes, include helpful headers', 'F' => 'No, do not include the helpful headers');
    my %hidden_index = ('F' => 'No, do not hide this mailing list', 'T' => 'Yes, hide the existence of this mailing list');

    my %simple_sub_index = ('F' => 'No, allow members to choose their own membership options', 'T' => 'Yes, restrict members to the bare mininum: just name, email and password');

    my @rel_pending = (0, 1, 2, 3, 4, 5, 6, 7, 8, 11, 15);
    my %rel_pending_index = (0 => 'approval is always required', 1 => 'The same day', 2 => 'The next day', 3 => 'After 2 days', 4 => 'After 3 days', 5 => 'After 4 days', 6 => 'After 5 days', 7 => 'After 6 days', 8 => 'After one week', 11 => 'After 10 days', 15 => 'After two weeks');

    my @max_message_number = (0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 15, 20, 25, 30, 40, 50, 60, 70, 80, 90, 100, 150, 200, 250, 300, 400, 500, 750, 1000);
    my %max_message_number_index = (0 => 'no limit', 1 => 1, 2 => 2, 3 => 3, 4 => 4, 5 => 5, 6 => 6, 7 => 7, 8 => 8, 9 => 9, 10 => 10, 15 => 15, 20 => 20, 25 => 25, 30 => 30, 40 => 40, 50 => 50, 60 => 60, 70 => 70, 80 => 80, 90 => 90, 100 => 100, 150 => 150, 200 => 200, 250 => 250, 300 => 300, 400 => 400, 500 => 500, 750 => 750, 1000 => 1000);
    #my @max_message_number = (0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 15, 20, 25, 30, 40, 50, 60, 70, 80, 90, 100);
    #my %max_message_number_index = (0 => 'no limit', 1 => 1, 2 => 2, 3 => 3, 4 => 4, 5 => 5, 6 => 6, 7 => 7, 8 => 8, 9 => 9, 10 => 10, 15 => 15, 20 => 20, 25 => 25, 30 => 30, 40 => 40, 50 => 50, 60 => 60, 70 => 70, 80 => 80, 90 => 90, 100 => 100);

    my @moderate_number = (0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 20, 50, 100);
    my %moderate_number_index = (0 => '0 - no approvals needed', 1 => 1, 2 => 2, 3 => 3, 4 => 4, 5 => 5, 6 => 6, 7 => 7, 8 => 8, 9 => 9, 10 => 10, 20 => 20, 50 => 50, 100 => 100);

    my @max_message_size = (1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 20, 30, 40, 50, 100, 200, 300, 400, 500, 600, 700, 800, 900, 1000, 1500, 2000, 2500, 3000, 3500, 4000, 4500, 5000, 10000);
    my %max_message_size_index = (1 => '1k', 2 => '2k', 3 => '3k', 4 => '4k', 5 => '5k', 6 => '6k', 7 => '7k', 8 => '8k', 9 => '9k', 10 => '10k', 20 => '20k', 30 => '30k', 40 => '40k', 50 => '50k', 100 => '100k', 200 => '200k', 300 => '300k', 400 => '400k', 500 => '500k', 600 => '600k', 700 => '700k', 800 => '800k', 900 => '900k', 1000 => '1 meg', 1500 => '1.5 megs', 2000 => '2 megs', 2500 => '2.5 megs', 3000 => '3 megs', 3500 => '3.5 megs', 4000 => '4 megs', 4500 => '4.5 megs', 5000 => '5 megs', 10000 => '10 megs');

    my @conf_interval = (0, 7, 14, 30, 60, 90, 120, 150, 180, 270, 365, 1825, 0);
    my %conf_interval_index = (0 => 'Never', 7 => 'One week', 14 => 'Two weeks', 30 => 'One month', 60 => 'Two months', 90 => 'Three months', 120 => 'Four months', 150 => 'Five months', 180 => 'Six months', 270 => 'Nine months', 365 => 'One year', 1825 => 'Five years');

    my @act_suspect = ('auto', 'notify');
    my %act_suspect_index = ('auto' => 'proceed automatically', 'notify' => 'notify administrators of any actions taken');

    my @moderate = ('no', 'all', 'number');
    my %moderate_index = ('no' => 'not moderated - messages never need approval', 'all' => 'moderated - all messages must be approved', 'number' => 'number moderated - members have their first few messages approved');

    my @security = ('open', 'private', 'password', 'closed');
    my %security_index = ('open' => 'open - anyone can join (no approval needed)', 'private' => 'private - administrator must approve new members', 'password' => 'password - new members need to know the password to join', 'closed' => 'closed - only an administrator can add new members');

    my @name_reqd = (0,1,2);
    my %name_reqd_index = (0 => 'Ask for name when joining, but it is not required (it is optional)', 1 => 'Do not ask for their name at all', 2 => 'Ask for their name when joining, and make it required');

    my @pass_reqd = (0,1,2);
    my %pass_reqd_index = (0 => 'Ask for password, but it is not required (it is optional)', 1 => 'Do not ask for a password at all', 2 => 'Ask for a password when joining, and make it required');

    my @unsub_conf_reqd = (0,1,2);
    my %unsub_conf_reqd_index = (0 => 'Require confirmation only when the unsubscription request is questionable', 1 => 'Require confirmation for all email unsubscriptions', 2 => 'Never ask for confirmation when a member unsubscribes by email');

    my @review_allowed = (0,1,2);
    my %review_allowed_index = (0 => 'Only allow the list administrator to obtain the member listing', 1 => 'Allow only members to obtain the member listing ', 2 => 'Allow anyone to obtain the member listing');

    my %no_email_sub_index = ('F' => 'Allow membership requests by email and through the web', 'T' => 'Disallow membership requests by email, require the web');
    my %anon_index = ('F' => 'No, do not make this mailing list anonymous', 'T' => 'Yes, make all postings to this mailing list anonymous');

    my @transact_values = ('', 'f', 'l', 'b', 'a');
    my %transact_index = ('' => 'Do not email delivery reports to list admins', 'f' => 'Email delivery report after the first delivery attempt', 'l' => 'Email delivery report after the last delivery attempt', 'b' => 'Email delivery report after the first and last delivery attempts', 'a' => 'Email delivery report after each delivery attempt');

    #my @act_bounce = ('none', 'remove', 'nomail', 'notify_admin');
    #my %act_bounce_index = ('none' => 'none', 'remove' => 'remove', 'nomail' => 'disable their mail reception', 'notify_admin' => 'notify the list administrator');

    #my @bounce_num = (0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10);
    #my %bounce_num_index = (0 => 'never take action', 1 => '1', 2 => '2', 3 => '3', 4 => '4', 5 => '5', 6 => '6', 7 => '7', 8 => '8', 9 => '9', 10 => '10');

    #my @bounce_time = (0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24);
    #my %bounce_time_index = (0 => 'never take action', 1 => '1h', 2 => '2h', 3 => '3h', 4 => '4h', 5 => '5h', 6 => '6h', 7 => '7h', 8 => '8h', 9 => '9h', 10 => '10h', 1 => '11h', 12 => '12h', 13 => '13h', 14 => '14h', 15 => '15h', 16 => '16h', 17 => '17h', 18 => '18h', 19 => '19h', 20 => '20h', 21 => '21h', 22 => '23h', 24 => '24h', );

    my @relhour_time = (0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 0);
    my %relhour_time_index = (0 => 'midnight (0:00)', 1 => '1 AM (1:00)', 2 => '2 AM (2:00)', 3 => '3 AM (3:00)', 4 => '4 AM (4:00)', 5 => '5 AM (5:00)', 6 => '6 AM (6:00)', 7 => '7 AM (7:00)', 8 => '8 AM (8:00)', 9 => '9 AM (9:00)', 10 => '10 AM (10:00)', 11 => '11 AM (11:00)', 12 => 'noon (12:00)', 13 => '1 PM (13:00)', 14 => '2 PM (14:00)', 15 => '3 PM (15:00)', 16 => '4 PM (16:00)', 17 => '5 PM (17:00)', 18 => '6 PM (18:00)', 19 => '7 PM (19:00)', 20 => '8 PM (20:00)', 21 => '9 PM (21:00)', 22 => '10 PM (22:00)', 23 => '11 PM (23:00)' );

    my @PostPass_numbers = (0, 1, 2);
    my %PostPass_index = (0 => 'no, password is not required in the message body (default)', 1 => 'yes, if the member has a password, then it must be in the body', 2 => 'yes, all members must have a password, and it must be in the body');

    my %ModHdrDate_index = ('F' => 'No, do not rewrite; leave the Date: header untouched', 'T' => 'Yes, rewrite the Date: header; have it match the approval date and time');
    my @ModHdrDate_keys = ('F', 'T');

    if ($lweb::cgi->param('list_context') eq 'list_admin') {
        @archive_days = $lweb::cgi->param('ArchivKeep');
    }

    &Out::add(&lweb::FormItem('Description', 'Short description of this mailing list. This will appear on the To: line.', $lweb::cgi->textfield(-name => 'DescShort', -size => 40, -maxlength => 250), 1, 0, "ListDescription"));
    &Out::add(&lweb::FormItem('Topic', 'The topic this list belongs to', $lweb::cgi->popup_menu(-name => 'Topic', '-values' => \@topics), 1, 0, "Topic"));

    &Out::add(&lweb::FormGroup('World-Wide-Web URLs'));
    &Out::add(&lweb::FormItem('URL Logo', 'URL to GIF/JPEG list logo', $lweb::cgi->textfield(-name => 'URLLogo', -size => 40, -maxlength => 250), 0, 0, "URLLogo"));
    &Out::add(&lweb::FormItem('URL List', 'URL to list\'s home page, if one exists', $lweb::cgi->textfield(-name => 'URLList', -size => 40, -maxlength => 250), 0, 0, "URLList"));

    &Out::add(&lweb::FormGroup('Headers and footers'));
    &Out::add(&lweb::FormItem('Message<br>header', 'Text that should be pre-prepended to every message', $lweb::cgi->textarea(-name => 'MessageHdr', -columns => 55, -rows => 2), 0, 0, "Messageheader"));
    &Out::add(&lweb::FormItem('Message<br>footer', 'Text that should be appended to every message', $lweb::cgi->textarea(-name => 'MessageFtr', -columns => 55, -rows => 3), 0, 0, "Messagefooter"));
    &Out::add(&lweb::FormItem('Digest<br>header', 'Text that should be pre-prepended to every digest', $lweb::cgi->textarea(-name => 'DigestHdr', -columns => 55, -rows => 2), 0, 0, "DigestHeader"));
    &Out::add(&lweb::FormItem('Digest<br>footer', 'Text that should be appended to every digest', $lweb::cgi->textarea(-name => 'DigestFtr', -columns => 55, -rows => 3), 0, 0, "DigestFooter"));

    &Out::add(&lweb::FormGroup('Security for Subscribers'));
    &Out::add(&lweb::FormItem('Security', 'How are new members admitted to this mailing list?', $lweb::cgi->popup_menu(-name => 'Security', -default => 'open', '-values' => \@security, -labels => \%security_index), 0, 0, "Security"));
    &Out::add(&lweb::FormItem('Password', 'If this list is "password" protected for new subscribers, what is the password?', $lweb::cgi->password_field(-name => 'SubPasswd', -size => 40, -maxlength => 250), 0, 0, "ListPassword"));
    &Out::add(&lweb::FormItem('Restrict Member<br>Options', 'Disable all member options, such as mail type, ack, repro and passwords.', $lweb::cgi->popup_menu(-name => 'SimpleSub', -default => 'F', '-values' => \@yes_no, -labels => \%simple_sub_index), 0, 0, "RestrictMemberOptions"));
    &Out::add(&lweb::FormItem('Ask Subscribers<br>for Name', "When subscribing using the Lyris Web Interface, should Lyris ask for the person's name?", $lweb::cgi->popup_menu(-name => 'NameReqd', -default => '0', '-values' => \@name_reqd, -labels => \%name_reqd_index), 0, 0, "AskSubscribersforName"));
    &Out::add(&lweb::FormItem('Require<br>Password', "When subscribing using the Lyris Web Interface, ask the person to pick a password?<br>If you require a password, subscribers by email are given a random password.", $lweb::cgi->popup_menu(-name => 'PasswdReqd', -default => '0', '-values' => \@pass_reqd, -labels => \%pass_reqd_index), 0, 0, "AskSubscribersforPassword"));
    &Out::add(&lweb::FormItem('Allow joining<br>by email?', "Allow membership requests for this list to come by email, or only through the web interface?", $lweb::cgi->popup_menu(-name => 'NoEmailSub', -default => 'F', '-values' => \@yes_no, -labels => \%no_email_sub_index), 0, 0, "AllowJoiningbyEmail"));
    &Out::add(&lweb::FormItem('Banned<br>Members', 'Subscription requests and postings from these members will be rejected.', $lweb::cgi->textarea(-name => 'Banned', -columns => 40, -rows => 2), 0, 0, "BannedMembers"));
    &Out::add(&lweb::FormItem('Visitors', 'Allow non-members to visit the list\'s web site without joining (they cannot contribute)', $lweb::cgi->popup_menu(-name => 'Visitors', -default => 'T', '-values' => \@yes_no, -labels => \%visitor_index), 0, 0, "Visitors"));

    &Out::add(&lweb::FormGroup('Security of List Information'));
    &Out::add(&lweb::FormItem('Hide', 'Should Lyris hide the existence of this mailing list?', $lweb::cgi->popup_menu(-name => 'Hidden', -default => 'F', '-values' => \@yes_no, -labels => \%hidden_index), 0, 0, "Hide"));
    &Out::add(&lweb::FormItem('Allow Info', 'Allow non-members to read general information about this list', $lweb::cgi->popup_menu(-name => 'AllowInfo', -default => 'F', '-values' => \@yes_no, -labels => \%info_index), 0, 0, "AllowInfo"));
    &Out::add(&lweb::FormItem('Global', 'Should this mailing list be listed in the global directory of all mailing lists?', $lweb::cgi->popup_menu(-name => 'VisibGlobl', -default => 'F', '-values' => \@yes_no, -labels => \%global_index), 0, 0, "Global"));
    &Out::add(&lweb::FormItem('Security of<br>Member List', "Should the member listing be available to only admins, only members, or to anyone?", $lweb::cgi->popup_menu(-name => 'ReviewPerm', -default => '0', '-values' => \@review_allowed, -labels => \%review_allowed_index), 0, 0, "SecurityofMemberList"));

    &Out::add(&lweb::FormGroup('Confirmations'));
    &Out::add(&lweb::FormItem('Confirm<br>Subscribes?', 'Require an email confirmation message from new subscribers', $lweb::cgi->popup_menu(-name => 'NoConfirm', -default => 'T', '-values' => \@confirm, -labels => \%confirm_index), 0, 0, "Confirm"));
    &Out::add(&lweb::FormItem('Confirm<br>Unsubscribes?', "When members unsubscribe by email, when should Lyris require a confirmation message?", $lweb::cgi->popup_menu(-name => 'ConfUnsub', -default => '0', '-values' => \@unsub_conf_reqd, -labels => \%unsub_conf_reqd_index), 0, 0, "ConfirmUnsubscribes"));

    &Out::add(&lweb::FormGroup('Posting Privileges and Moderation'));
    &Out::add(&lweb::FormItem('Admin Send', 'Only Admins can send mail to the list', $lweb::cgi->popup_menu(-name => 'AdminSend', -default => 'F', '-values' => \@yes_no, -labels => \%admin_send_index), 0, 0, "AdminSend"));
    &Out::add(&lweb::FormItem('Password<br>Required', 'Should postings require that the sender include their member password in the message body?', $lweb::cgi->popup_menu(-name => 'PostPass', -default => '0', '-values' => \@PostPass_numbers, -labels => \%PostPass_index), 0, 0, ""));
    &Out::add(&lweb::FormItem('Moderated', 'How is this list moderated?', $lweb::cgi->popup_menu(-name => 'Moderated', -default => 'number', '-values' => \@moderate, -labels => \%moderate_index), 0, 0, "Moderated"));
    &Out::add(&lweb::FormItem('Approve #', 'If number moderated, how many approvals before can post unapproved?<br>This sets the number of approvals needed for each new member who joins.', $lweb::cgi->popup_menu(-name => 'ApproveNum', -default => '0', '-values' => \@moderate_number, -labels => \%moderate_number_index), 0, 0, "ApproveNumber"));
    &Out::add(&lweb::FormItem('Release<br>Days', 'If a moderated message has not been aproved after this number of days, then automatically approve it.', $lweb::cgi->popup_menu(-name => 'RelPending', -default => 1, '-values' => \@rel_pending, -labels => \%rel_pending_index), 0, 0, "Release"));
    &Out::add(&lweb::FormItem('Release<br>Time', 'Automatically approve the message at what time of the day?', $lweb::cgi->popup_menu(-name => 'RelHour', -default => 0, '-values' => \@relhour_time, -labels => \%relhour_time_index), 0, 0, ""));
    &Out::add(&lweb::FormItem('Non-Members<br>Can Post', 'Allow non-members to contribute messages to this mailing list?', $lweb::cgi->popup_menu(-name => 'AnyonePost', -default => 'F', '-values' => \@yes_no, -labels => \%anyone_index), 0, 0, "Non_MembersCanPost"));
    &Out::add(&lweb::FormItem('Reject Email<br>Submissions', 'Should Lyris automatically reject all email submissions to the mailing list?', $lweb::cgi->popup_menu(-name => 'NoEmail', -default => 'F', '-values' => \@yes_no, -labels => \%no_email_index), 0, 0, "RejectEmailSubmissions"));
    &Out::add(&lweb::FormItem('Allow<br>Cross-Posting', 'Reject messages that were also posted to other mailing lists the same day by the same person?', $lweb::cgi->popup_menu(-name => 'AllowCross', -default => 'F', '-values' => \@yes_no, -labels => \%cross_post_index), 0, 0, "AllowCrossposting"));
    &Out::add(&lweb::FormItem('Allow Duplicate<br>Posting', 'Reject messages which appear identical to one posted the same day by the same person?', $lweb::cgi->popup_menu(-name => 'AllowDupe', -default => 'F', '-values' => \@yes_no, -labels => \%dupe_index), 0, 0, "AllowDuplicatePosting"));
    &Out::add(&lweb::FormItem('Cross-postings<br>and duplicates', 'Should cross-posted recipient lists be cleaned to remove multiple copies to recipients?', $lweb::cgi->popup_menu(-name => 'CrossClean', -default => 'T', '-values' => \@yes_no, -labels => \%cross_clean_index), 0, 0, "CrosspostingandDuplicates"));
    &Out::add(&lweb::FormItem('Max Posts<br>Per Member', 'Sets the maximum number of messages that a single user is allowed to post in a single day.<br>If this feature is not set, there is no limit.', $lweb::cgi->textfield(-name => 'MaxPerUser', -size => 5, -maxlength => 10), 0, 0, ""));
    &Out::add(&lweb::FormItem('Max Quoting<br>Allowed', 'Sets the maximum number of contiguous quoted messages lines allowed in a posting.', $lweb::cgi->textfield(-name => 'MaxQuoting', -size => 5, -maxlength => 5), 0, 0, ""));

    &Out::add(&lweb::FormGroup('Documents'));
    &Out::add(&lweb::FormItem('Hello', 'Document to display to new members (from documents)', $lweb::cgi->popup_menu(-name => 'Hello', '-values' => \@hellos), 0, 0, "Hello"));
    &Out::add(&lweb::FormItem('Goodbye', 'Document to display to departing users (from documents)', $lweb::cgi->popup_menu(-name => 'Goodbye', -labels => \%goodbye_labels, '-values' => \@goodbyes), 0, 0, "Goodbye"));

    &Out::add(&lweb::FormGroup('Limits'));
    &Out::add(&lweb::FormItem('Daily message<br>limit', 'Maximum number of messages that can be sent to the list in a 24 hour period', $lweb::cgi->popup_menu(-name => 'MaxMessNum', -default => 300, '-values' => \@max_message_number, -labels => \%max_message_number_index), 0, 0, "DailyMessageLimit"));
    &Out::add(&lweb::FormItem('Message size<br>limit', 'In kilobytes, the maximum size of allowed messages from non-admin members', $lweb::cgi->popup_menu(-name => 'MaxMessSiz', -default => 50, '-values' => \@max_message_size, -labels => \%max_message_size_index), 0, 0, "MessageSizeLimit"));

    &Out::add(&lweb::FormGroup('Email Headers'));
    &Out::add(&lweb::FormItem('List Subject', 'Prepend the list name to the subject line of every outgoing list message?', $lweb::cgi->popup_menu(-name => 'ListSubj', -default => 'F', '-values' => \@yes_no, -labels => \%subject_index), 0, 0, "ListSubject"));
    &Out::add(&lweb::FormItem('From', 'If filled in, overrides the default "From:" header of every message sent on this list', $lweb::cgi->textfield(-name => 'SMTPFrom', -size => 40, -maxlength => 250), 0, 0, "SMTPFrom"));
    &Out::add(&lweb::FormItem('Reply To', 'If filled in, overrides the default "Reply-to:" header of every message sent on this list.<br>Or, enter "author" to use the message author, or "nochange" to use existing value.', $lweb::cgi->textfield(-name => 'ReplyTo', -size => 40, -maxlength => 250), 0, 0, "ReplyTo"));
    &Out::add(&lweb::FormItem('To: Header', 'If filled in, this replaces the default To: for messages sent to this list. Or, enter "nochange"<br>to use the existing value.  Note: this must be a valid email address.', $lweb::cgi->textfield(-name => 'To', -size => 40, -maxlength => 250), 0, 0, "To_Header"));
    &Out::add(&lweb::FormItem('Remove<br>Headers', 'Headers which should be removed from outgoing list mail.', $lweb::cgi->textarea(-name => 'HdrRemove', -columns => 40, -rows => 2), 0, 0, "RemoveHeaders"));
    &Out::add(&lweb::FormItem('SMTP<br>Header', 'Text that should be appended to the header of every message', $lweb::cgi->textarea(-name => 'SMTPHdrs', -columns => 55, -rows => 2), 0, 0, "SMTPheaders"));
    &Out::add(&lweb::FormItem('MAIL FROM', 'If filled in, specifies the mail-transaction "MAIL FROM" field of every message sent on this list<br><b>Warning! For advanced users only.</b>  Please read the manual before using this feature.', $lweb::cgi->textfield(-name => 'From', -size => 40, -maxlength => 250), 0, 0, "From"));
    &Out::add(&lweb::FormItem('List-Help<br>Headers', 'Add helpful List-*, Sender and X-Message-Id message headers to list postings?', $lweb::cgi->popup_menu(-name => 'NoListHdr', -default => 'F', '-values' => \@yes_no, -labels => \%no_list_hdr_index), 0, 0, "List_HelpHeaders"));
    &Out::add(&lweb::FormItem('Anonymous<br>Headers', 'Remove all identifying headers on postings, and make postings come from "Anonymous?"?', $lweb::cgi->popup_menu(-name => 'Anonymous', -default => 'F', '-values' => \@yes_no, -labels => \%anon_index), 0, 0, ""));
    &Out::add(&lweb::FormItem('Rewrite<br>Moderated<br>Date: header', 'Rewrite the message Date: header of moderated messages to match the approval date and time?', $lweb::cgi->popup_menu(-name => 'ModHdrDate', -default => 'F', '-values' => \@ModHdrDate_keys, -labels => \%ModHdrDate_index), 0, 0, ""));

    &Out::add(&lweb::FormGroup('Archives'));
    &Out::add(&lweb::FormItem('Archive<br>Days', 'Keep how many days worth of message archives? (0 = forever)', $lweb::cgi->textfield(-name => 'ArchivDays', -size => 10, -maxlength => 10), 0, 0, "ArchiveDays"));
    &Out::add(&lweb::FormItem('Archive<br>Number', 'Keep how many messages worth of archives? (0 = all)', $lweb::cgi->textfield(-name => 'ArchivNum', -size => 10, -maxlength => 10), 0, 0, "ArchiveNumber"));
    &Out::add(&lweb::FormItem('Archives', 'Should we keep archives of messages on this mailing list?', $lweb::cgi->popup_menu(-name => 'NoArchive', -default => 'F', '-values' => \@yes_no, -labels => \%no_archives_index), 0, 0, "Archives"));
    &Out::add(&lweb::FormItem('Archive<br>Searching', 'Should archived messages be full text indexed (and thus searchable).', $lweb::cgi->popup_menu(-name => 'NoSearch', -default => 'T', '-values' => \@yes_no, -labels => \%no_search_index), 0, 0, "ArchiveSearching"));

    &Out::add(&lweb::FormGroup('Error Mail Handling'));
    &Out::add(&lweb::FormItem('Hold users', 'Should we mark members as "held" when they bounce too much email, or<br>should we let them bounce all they want, and never mark them as "held" ?', $lweb::cgi->popup_menu(-name => 'CleanAuto', -default => 'F', '-values' => \@yes_no, -labels => \%no_hold_index), 0, 0, "HoldUsers"));
    &Out::add(&lweb::FormItem('Held Notify<br>Interval', 'Notify held members how often of their situation?', $lweb::cgi->popup_menu(-name => 'ConfNotify', -default => '2', '-values' => \@held_interval, -labels => \%held_interval_labels), 0, 0, "HeldNotifyInterval"));
    &Out::add(&lweb::FormItem('Held Notify<br>Days', 'Notify held members for how many days of their situation?', $lweb::cgi->popup_menu(-name => 'CleanNotif', -default => '7', '-values' => \@held_notify_days, -labels => \%held_notify_days_labels), 0, 0, "HeldNotifyDays"));
    &Out::add(&lweb::FormItem('Held<br>Document', 'Document to email to people who are held (from documents, type ABOUT)', $lweb::cgi->popup_menu(-name => 'CleanDoc', -default => '', '-values' => \@abouts), 0, 0, "HeldDocument"));
    &Out::add(&lweb::FormItem('Purge<br>Held', 'Permanently remove members how many days after they are "held" ?', $lweb::cgi->popup_menu(-name => 'CleanDays', -default => 7, '-values' => \@purge_after_days, -labels => \%purge_after_days_labels), 0, 0, "PurgeHeld"));
    &Out::add(&lweb::FormItem('Purge<br>Unconfirmed', 'Permanently remove members after how many days left unconfirmed ?', $lweb::cgi->popup_menu(-name => 'ConfDays', -default => 7, '-values' => \@purge_after_days, -labels => \%purge_after_days_labels), 0, 0, "PurgeUnconfirmed"));
    &Out::add(&lweb::FormItem('Purge<br>Unapproved', 'Permanently remove members after how many days left "unapproved" (if this list is private) ?', $lweb::cgi->popup_menu(-name => 'PrivDays', -default => 7, '-values' => \@purge_after_days, -labels => \%purge_after_days_labels), 0, 0, "PurgeUnapproved"));
    &Out::add(&lweb::FormItem('Purge<br>Expired', 'Permanently remove members after how many days after they are "expired" ?', $lweb::cgi->popup_menu(-name => 'ExpireDays', -default => 7, '-values' => \@purge_after_days, -labels => \%purge_after_days_labels), 0, 0, "PurgeExpired"));
    &Out::add(&lweb::FormItem('Bounce<br>Reset', 'After how many days of not bouncing mail should a member\'s bounce count be reset to 0?', $lweb::cgi->textfield(-name => 'ErrReset', -default => 5), 0, 0, ""));
    &Out::add(&lweb::FormItem('Bounce<br>Days', 'After how many days of mail bounces should a member be placed on hold?', $lweb::cgi->textfield(-name => 'ErrHold', -default => 5), 0, 0, ""));
                            
    &Out::add(&lweb::FormGroup('Informational'));
    &Out::add(&lweb::FormItem('Keywords', 'Keywords which describe this list', $lweb::cgi->textfield(-name => 'Keywords', -size => 40, -maxlength => 250), 0, 0, "ListKeywords"));
    &Out::add(&lweb::FormItem('Language #1', 'Primary language used for this list', $lweb::cgi->popup_menu(-name => 'PrimLang', -default => 'English', '-values' => \@Languages, -labels => \%LanguageLabels), 0, 0, "Language_1"));
    &Out::add(&lweb::FormItem('Language #2', 'Secondary language used for this list', $lweb::cgi->popup_menu(-name => 'SecLang', -default => 'English', '-values' => \@Languages, -labels => \%LanguageLabels), 0, 0, "Language_2"));
    &Out::add(&lweb::FormItem('Contact', 'Person responsible for this list (from people). Note: for information only, does not<br>give this person any security rights. Use Member/Create to create administrators.', $lweb::cgi->popup_menu(-name => 'Admin', '-values' => \@people), 0, 0, "MailingListAdmin"));
    &Out::add(&lweb::FormItem('Sponsor', 'Organization that is sponsoring this mailing list (from documents)', $lweb::cgi->popup_menu(-name => 'SponsOrg', '-values' => \@orgs), 0, 0, "ListSponsor"));
    &Out::add(&lweb::FormItem('Long<br>description', 'Long description of this mailing list (from documents)', $lweb::cgi->popup_menu(-name => 'DescLong', -labels => \%abouts_labels, '-values' => \@abouts), 0, 0, "LongDescriptionofList"));
    &Out::add(&lweb::FormItem('Comments', 'Comments about this topic (from documents)', $lweb::cgi->popup_menu(-name => 'Comment', -labels => \%abouts_labels, '-values' => \@abouts), 0, 0, "Comments"));

    &Out::add(&lweb::FormGroup('Programming Extensions'));
    &Out::add(&lweb::FormItem('Run a program<br>before', 'Optional: run a program before posting a message to this mailing list.', $lweb::cgi->textfield(-name => 'PgmBefore', -size => 55, -maxlength => 250), 0, 0, "Runaprogrambefore"));
    &Out::add(&lweb::FormItem('Run a program<br>after', 'Optional: run a program after posting a message to this mailing list.', $lweb::cgi->textfield(-name => 'PgmAfter', -size => 55, -maxlength => 250), 0, 0, "Runaprogramafter"));

    &Out::add(&lweb::FormGroup('Miscellaneous'));
    &Out::add(&lweb::FormItem('Available as a<br>Newsgroup', 'Make this mailing list available as a newsgroup at news://server-name/listname ?', $lweb::cgi->popup_menu(-name => 'NoNNTP', -default => 'F', '-values' => \@yes_no, -labels => \%no_nntp_index), 0, 0, "AvailableasaNewsgroup"));
    &Out::add(&lweb::FormItem('Delivery<br>Reports', 'Send delivery progress reports to list administrators?', $lweb::cgi->popup_menu(-name => 'Transact', -default => '', '-values' => \@transact_values, -labels => \%transact_index), 0, 0, ""));


    #&Out::add(&lweb::FormItem('Description', 'Short description of this topic', $lweb::cgi->textfield(-name => 'DescShort', -size => 40, -maxlength => 250)));
    #&Out::add(&lweb::FormItem('Keep archives', 'Keep archives for how many days', $lweb::cgi->popup_menu(-name => 'ArchivKeep', -default => 1825, '-values' => \@archive_days, -labels => \%archive_index)));
    #&Out::add(&lweb::FormItem('Confirmation', 'After how many days should Lyris automatically send a "you must confirm your membership" message?', $lweb::cgi->popup_menu(-name => 'ConfInterv', -default => 180, '-values' => \@conf_interval, -labels => \%conf_interval_index)));
    #&Out::add(&lweb::FormItem('Bounce action', 'What action to take on email addresses Lyris determines are bouncing mail', $lweb::cgi->popup_menu(-name => 'ActBouncing', -default => 'nomail', '-values' => \@act_bounce, -labels => \%act_bounce_index)));
    #&Out::add(&lweb::FormItem('Bouncing Number', 'How many messages can a user bounce before action is taken', $lweb::cgi->popup_menu(-name => 'BouncngNum', -default => 3, '-values' => \@bounce_num, -labels => \%bounce_num_index)));
    #&Out::add(&lweb::FormItem('Bouncing time', 'How much time has to pass with a user bouncing messages before action is taken (in hours)', $lweb::cgi->popup_menu(-name => 'BouncngTim', -default => 6, '-values' => \@bounce_time, -labels => \%bounce_time_index)));
    #&Out::add(&lweb::FormItem('SndActMess', 'Send "this action was done to you" messages to people who have had an action taken against them', $lweb::cgi->popup_menu(-name => 'SndActMess', -default => 1, '-values' => \@yes_no, -labels => \%yes_no_index)));

    &Out::add('</td></tr>');
    &Out::add('<tr><td colspan=2><br>');
    $lweb::cgi->param('page', 'site_mlist3');
    &Out::add($lweb::cgi->hidden(-name => 'list_context'));
    &Out::add($lweb::cgi->hidden(-name => 'list'));
    &Out::add($lweb::cgi->hidden(-name => 'page'));
    &Out::add($lweb::cgi->hidden(-name => 'mlist_state'));
    &Out::add($lweb::cgi->hidden(-name => 'text_mode', -default => $lweb::text_mode));
    &Out::add($lweb::cgi->hidden(-name => 'site'));
    &Out::add($lweb::cgi->hidden(-name => 'login_name', ));
    &Out::add($lweb::cgi->hidden(-name => 'login_password', ));
    &Out::add($lweb::cgi->hidden(-name => 'copy_all_members', ));
    &Out::add($lweb::cgi->hidden(-name => 'OriginalName', ));
    
    &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Save').' '.$lweb::cgi->reset.' '.$lweb::cgi->submit(-name => 'button', -value => 'Do not save'));

    if ($copy_all_members == 1) {
        &Out::add('<p>It will take about 2 seconds per member to clone each member of this entire mailing list.');
    }

    &Out::add('</td></tr></table>');
    &Out::add('</form>');

    &Out::add(&lweb::html_bottom_site_admin("ListInfo"));
    &Out::send;
}

sub site_mlist3 {

    &lweb::RetrieveSiteLogo;
    my %ThisAttribs;
    $ThisAttribs{'Name'} = lc($lweb::cgi->param('Name'));
    $ThisAttribs{'Topic'} = $lweb::cgi->param('Topic');
    $ThisAttribs{'DescShort'} = $lweb::cgi->param('DescShort');
    $ThisAttribs{'DescLong'} = $lweb::cgi->param('DescLong');
    $ThisAttribs{'Comments'} = $lweb::cgi->param('Comments');
    $ThisAttribs{'PrimLang'} = $lweb::cgi->param('PrimLang');
    $ThisAttribs{'SecLang'} = $lweb::cgi->param('SecLang');
    $ThisAttribs{'Admin'} = $lweb::cgi->param('Admin');
    $ThisAttribs{'SponsOrg'} = $lweb::cgi->param('SponsOrg');
    $ThisAttribs{'URLList'} = $lweb::cgi->param('URLList');
    $ThisAttribs{'URLLogo'} = $lweb::cgi->param('URLLogo');
    $ThisAttribs{'Keywords'} = $lweb::cgi->param('Keywords');
    $ThisAttribs{'MessageHdr'} = $lweb::cgi->param('MessageHdr');
    $ThisAttribs{'MessageFtr'} = $lweb::cgi->param('MessageFtr');
    $ThisAttribs{'DigestHdr'} = $lweb::cgi->param('DigestHdr');
    $ThisAttribs{'DigestFtr'} = $lweb::cgi->param('DigestFtr');
    $ThisAttribs{'SMTPHdrs'} = $lweb::cgi->param('SMTPHdrs');
    $ThisAttribs{'ArchivKeep'} = $lweb::cgi->param('ArchivKeep');
    $ThisAttribs{'VisibGlobl'} = $lweb::cgi->param('VisibGlobl');
    $ThisAttribs{'RelPending'} = $lweb::cgi->param('RelPending');
    $ThisAttribs{'PrsrvXTags'} = $lweb::cgi->param('PrsrvXTags');
    $ThisAttribs{'MaxMessNum'} = $lweb::cgi->param('MaxMessNum');
    $ThisAttribs{'MaxMessSiz'} = $lweb::cgi->param('MaxMessSiz');
    $ThisAttribs{'ConfInterv'} = $lweb::cgi->param('ConfInterv');
    $ThisAttribs{'ActSuspect'} = $lweb::cgi->param('ActSuspect');
    $ThisAttribs{'ActBouncng'} = $lweb::cgi->param('ActBouncng');
    $ThisAttribs{'BouncngNum'} = $lweb::cgi->param('BouncngNum');
    $ThisAttribs{'BouncngTim'} = $lweb::cgi->param('BouncngTim');
    $ThisAttribs{'SndActMess'} = $lweb::cgi->param('SndActMess');
    $ThisAttribs{'ListSubj'} = $lweb::cgi->param('ListSubj');
    $ThisAttribs{'NoConfirm'} = $lweb::cgi->param('NoConfirm');
    $ThisAttribs{'AdminSend'} = $lweb::cgi->param('AdminSend');
    $ThisAttribs{'Security'} = $lweb::cgi->param('Security');
    $ThisAttribs{'SubPasswd'} = $lweb::cgi->param('SubPasswd');
    $ThisAttribs{'Moderated'} = $lweb::cgi->param('Moderated');
    $ThisAttribs{'ApproveNum'} = $lweb::cgi->param('ApproveNum');
    $ThisAttribs{'ReplyTo'} = $lweb::cgi->param('ReplyTo');
    $ThisAttribs{'From'} = $lweb::cgi->param('From');
    $ThisAttribs{'SMTPFrom'} = $lweb::cgi->param('SMTPFrom');
    $ThisAttribs{'Visitors'} = $lweb::cgi->param('Visitors');
    $ThisAttribs{'AllowInfo'} = $lweb::cgi->param('AllowInfo');
    $ThisAttribs{'Hello'} = $lweb::cgi->param('Hello');
    $ThisAttribs{'Goodbye'} = $lweb::cgi->param('Goodbye');
    $ThisAttribs{'To'} = $lweb::cgi->param('To');
    $ThisAttribs{'HdrRemove'} = $lweb::cgi->param('HdrRemove');
    $ThisAttribs{'NoArchive'} = $lweb::cgi->param('NoArchive');
    $ThisAttribs{'NoSearch'} = $lweb::cgi->param('NoSearch');
    $ThisAttribs{'CleanAuto'} = $lweb::cgi->param('CleanAuto');
    $ThisAttribs{'PgmBefore'} = $lweb::cgi->param('PgmBefore');
    $ThisAttribs{'PgmAfter'} = $lweb::cgi->param('PgmAfter');
    $ThisAttribs{'ArchivDays'} = $lweb::cgi->param('ArchivDays');
    $ThisAttribs{'ArchivNum'} = $lweb::cgi->param('ArchivNum');
    $ThisAttribs{'AnyonePost'} = $lweb::cgi->param('AnyonePost');
    $ThisAttribs{'NoEmail'} = $lweb::cgi->param('NoEmail');
    $ThisAttribs{'NoNNTP'} = $lweb::cgi->param('NoNNTP');
    $ThisAttribs{'AllowCross'} = $lweb::cgi->param('AllowCross');
    $ThisAttribs{'AllowDupe'} = $lweb::cgi->param('AllowDupe');
    $ThisAttribs{'CrossClean'} = $lweb::cgi->param('CrossClean');
    $ThisAttribs{'ConfNotify'} = $lweb::cgi->param('ConfNotify');
    $ThisAttribs{'CleanDoc'} = $lweb::cgi->param('CleanDoc');
    $ThisAttribs{'CleanDays'} = $lweb::cgi->param('CleanDays');
    $ThisAttribs{'ConfDays'} = $lweb::cgi->param('ConfDays');
    $ThisAttribs{'PrivDays'} = $lweb::cgi->param('PrivDays');
    $ThisAttribs{'ExpireDays'} = $lweb::cgi->param('ExpireDays');
    $ThisAttribs{'CleanNotif'} = $lweb::cgi->param('CleanNotif');
    $ThisAttribs{'SimpleSub'} = $lweb::cgi->param('SimpleSub');
    $ThisAttribs{'NameReqd'} = $lweb::cgi->param('NameReqd');
    $ThisAttribs{'PasswdReqd'} = $lweb::cgi->param('PasswdReqd');
    $ThisAttribs{'NoEmailSub'} = $lweb::cgi->param('NoEmailSub');
    $ThisAttribs{'Banned'} = $lweb::cgi->param('Banned');
    $ThisAttribs{'ConfUnsub'} = $lweb::cgi->param('ConfUnsub');
    $ThisAttribs{'ReviewPerm'} = $lweb::cgi->param('ReviewPerm');
    $ThisAttribs{'Hidden'} = $lweb::cgi->param('Hidden');
    $ThisAttribs{'NoListHdr'} = $lweb::cgi->param('NoListHdr');
    $ThisAttribs{'ErrReset'} = ($lweb::cgi->param('ErrReset') + 0);
    $ThisAttribs{'ErrHold'} = ($lweb::cgi->param('ErrHold') + 0);
    $ThisAttribs{'Anonymous'} = $lweb::cgi->param('Anonymous');
    $ThisAttribs{'MaxPerUser'} = $lweb::cgi->param('MaxPerUser');
    $ThisAttribs{'MaxQuoting'} = $lweb::cgi->param('MaxQuoting');
    $ThisAttribs{'Transact'} = $lweb::cgi->param('Transact');
    $ThisAttribs{'RelHour'} = $lweb::cgi->param('RelHour');
    $ThisAttribs{'PostPass'} = $lweb::cgi->param('PostPass');
    $ThisAttribs{'ModHdrDate'} = $lweb::cgi->param('ModHdrDate');
                  
    if ((length($ThisAttribs{'To'}) > 0) && ((index($ThisAttribs{'To'}, '@') == -1) && (index($ThisAttribs{'To'}, 'subst') == -1) && (index($ThisAttribs{'To'}, 'nochange') == -1))) {
        if ($lweb::cgi->param('list_context') eq 'list_admin') {
            &lweb::send_list_admin_conf_page("Sorry, the 'To' setting must be a valid email address.", "The setting you gave: '$ThisAttribs{'To'}' is not a valid email address.");
        }
        else {
            &lweb::send_site_admin_conf_page("Sorry, the 'To' setting must be a valid email address.", "The setting you gave: '$ThisAttribs{'To'}' is not a valid email address.");
        }
        return;
    }

    if ((length($ThisAttribs{'ReplyTo'}) > 0) && ((index($ThisAttribs{'ReplyTo'}, '@') == -1) && (index($ThisAttribs{'ReplyTo'}, 'subst') == -1)  && (index($ThisAttribs{'ReplyTo'}, 'author') == -1)  && (index($ThisAttribs{'ReplyTo'}, 'nochange') == -1))) {
        if ($lweb::cgi->param('list_context') eq 'list_admin') {
            &lweb::send_list_admin_conf_page("Sorry, the 'ReplyTo' setting must be a valid email address.", "The setting you gave: '$ThisAttribs{'ReplyTo'}' is not a valid email address.");
        }
        else {
            &lweb::send_site_admin_conf_page("Sorry, the 'ReplyTo' setting must be a valid email address.", "The setting you gave: '$ThisAttribs{'ReplyTo'}' is not a valid email address.");
        }
        return;
    }

    if ((length($ThisAttribs{'SMTPFrom'}) > 0) && ((index($ThisAttribs{'SMTPFrom'}, '@') == -1) && (index($ThisAttribs{'SMTPFrom'}, 'subst') == -1))) {
        if ($lweb::cgi->param('list_context') eq 'list_admin') {
            &lweb::send_list_admin_conf_page("Sorry, the 'From' setting must be a valid email address.", "The setting you gave: '$ThisAttribs{'SMTPFrom'}' is not a valid email address.");
        }
        else {
            &lweb::send_site_admin_conf_page("Sorry, the 'From' setting must be a valid email address.", "The setting you gave: '$ThisAttribs{'SMTPFrom'}' is not a valid email address.");
        }
        return;
    }

    if ((length($ThisAttribs{'From'}) > 0) && ((index($ThisAttribs{'From'}, '@') == -1) && (index($ThisAttribs{'From'}, 'subst') == -1))) {
        if ($lweb::cgi->param('list_context') eq 'list_admin') {
            &lweb::send_list_admin_conf_page("Sorry, the 'MAIL FROM' setting must be a valid email address.", "The setting you gave: '$ThisAttribs{'From'}' is not a valid email address.");
        }
        else {
            &lweb::send_site_admin_conf_page("Sorry, the 'MAIL FROM' setting must be a valid email address.", "The setting you gave: '$ThisAttribs{'From'}' is not a valid email address.");
        }
        return;
    }

    if (index($ThisAttribs{'Name'}, " ") > -1) {
        if ($lweb::cgi->param('list_context') eq 'list_admin') {
            &lweb::send_list_admin_conf_page("Sorry, the list name cannot have any spaces in it.");
        }
        else {
            &lweb::send_site_admin_conf_page("Sorry, the list name cannot have any spaces in it.");
        }
        return;
    }

    if (index($ThisAttribs{'Name'}, "\"") > -1) {
        if ($lweb::cgi->param('list_context') eq 'list_admin') {
            &lweb::send_list_admin_conf_page("Sorry, the list name cannot have any quotation marks in it.");
        }
        else {
            &lweb::send_site_admin_conf_page("Sorry, the list name cannot have any quotation marks in it.");
        }
        return;
    }

    if (length($ThisAttribs{'Name'}) > 30) {
        &lweb::send_site_admin_conf_page("Sorry, but the mailing list name is limited to 30 characters.<p>The name you picked is ".length($ThisAttribs{'Name'})." characters long.", "Please go back to the previous page and choose a shorter name.<p>Or, press button to:");
        return;
    }
    
    if ($lweb::cgi->param('button') ne 'Save') {
        if ($lweb::cgi->param('list_context') eq 'list_admin') {
            &lweb::list_admin2;
        }
        else {
            &lweb::site_admin2;
        }
        return;
    }
    else {
        if (length($lweb::cgi->param('Name')) < 1) {
            &lweb::send_site_admin_conf_page("Can't create: a mailing list name is required.", "Please go back to the previous page and enter a list name.<p>Or, press button to:");
            return;
        }

        if (length($lweb::cgi->param('DescShort')) < 1) {
            &lweb::send_site_admin_conf_page("Can't create: a mailing list description is required.", "Please go back to the previous page and enter a list description.<p>Or, press button to:");
            return;
        }

        if ($lweb::cgi->param('mlist_state') eq 'create') {

            my $delete_result;
            my $save_result;

            my %ListAttrib = &lyris::ListAttribs ( $ThisAttribs{'Name'} );

            if (length($ListAttrib{'Name'}) > 0) {
                &lweb::send_site_admin_conf_page("Sorry, but a list named \"".$ListAttrib{'Name'}."\" already<br>exists on this Lyris Server.");
                return;
            }

            $delete_result = &lyris::ListDelete($lweb::cgi->param('Title'));

            $save_result = &lyris::ListCreate(%ThisAttribs);

            if ($save_result eq '1') {

                # if clone w/members is on, then copy all the members now
                if ($lweb::cgi->param('copy_all_members') == 1) {
                    my $log;
                    undef $log;
                    undef $member_counter;
                    @AllIDs = &lyris::MemberFromList($lweb::cgi->param('OriginalName'));
                    foreach $ThisID(@AllIDs) {
                        undef %MemberAttrib;
                        %MemberAttrib = &lyris::MemberAttribs($ThisID);
                        if (length($MemberAttrib{'List'}) < 1) {
                            $log .= "Unable to find member id: $ThisID<br>\n";
                        }
                        else {
                            $MemberAttrib{'List'} = $ThisAttribs{'Name'};
                            $member_id = &lyris::MemberCreate(%MemberAttrib);
                            if ($member_id > 0) {
                                #$log .= "Copied: ".$MemberAttrib{'EmailAddr'}."<br>\n";
                                $member_counter++;
                            }
                            else {
                                $log .= "Unable to copy member: ".$MemberAttrib{'EmailAddr'}."<br>\n";
                            }
                        }
                    }
                }
                #&lweb::send_site_admin_conf_page("Saved.");

                $lweb::cgi->param('list', lc($lweb::cgi->param('Name')));
                $lweb::cgi->param('list_gif', $lweb::cgi->param('URLLogo'));

                $lweb::cgi->param('IsListAdm', "T");
                $lweb::cgi->param('NotifySubm', "T");
                $lweb::cgi->param('RcvAdmMail', "T");

                my %ThisSiteAttribs = &lyris::SiteAttribs($lweb::cgi->param('site'));
                $site_host = $ThisSiteAttribs{'DomainName'};
                $list_name = $lweb::cgi->param('list');
        
                &Out::new_page('Information');
                &Out::add(&lweb::html_top_server_admin('Mailing List Created'));
                &Out::add('<table border="0"><tr><td>');

                if ($ThisAttribs{'NoNNTP'} ne 'T') {
                    $NNTPString = '<li>As a secure newsgroup: <a href="news://'.$site_host.'/'.$list_name.'">news://'.$site_host.'/'.$list_name.'</a>';
                }
                else {
                    $NNTPString = "";
                }

                if ($lweb::cgi->param('copy_all_members') != 1) {
                    &Out::add(&lweb::FormToGoSomeplace("Create One Member", 'site_mem2', '<h2>Your mailing list was created.</h2>This mailing list is now available at:<ul><li>By email: <a href="mailto:'.$list_name.'@'.$site_host.'">'.$list_name.'@'.$site_host.'</a><li>Over the web: <a target="other" href="'.&lweb::HrefThisScript().'?enter='.$list_name.'">click here</a>'.$NNTPString.'</ul> <b>We recommend that you now create an<br>administrator for your mailing list.</b><p>'.$lweb::cgi->hidden(-name => 'IsListAdm').$lweb::cgi->hidden(-name => 'NotifySubm').$lweb::cgi->hidden(-name => 'RcvAdmMail')));
                }
                else {
                    if (length($log) > 0) {
                        &Out::add(&lweb::FormToGoSomeplace("Create One Member", 'site_mem2', '<h2>Your mailing list was created.</h2>'.($member_counter+0).' members were successfully copied over from '.$lweb::cgi->param('OriginalName')."<p>\nSome errors occurred:<ul>".$log."</ul><p>\n".'This mailing list is now available at:<ul><li>By email: <a href="mailto:'.$list_name.'@'.$site_host.'">'.$list_name.'@'.$site_host.'</a><li>Over the web: <a target="other" href="'.&lweb::HrefThisScript().'?enter='.$list_name.'">click here</a>'.$NNTPString.'</ul> <b>We recommend that you now create an<br>administrator for your mailing list.</b><p>'.$lweb::cgi->hidden(-name => 'IsListAdm').$lweb::cgi->hidden(-name => 'NotifySubm').$lweb::cgi->hidden(-name => 'RcvAdmMail')));
                    }
                    else {
                        &Out::add(&lweb::FormToGoSomeplace("Create One Member", 'site_mem2', '<h2>Your mailing list was created.</h2>All '.($member_counter+0).' members were successfully copied over from '.$lweb::cgi->param('OriginalName')."<p>\n".'This mailing list is now available at:<ul><li>By email: <a href="mailto:'.$list_name.'@'.$site_host.'">'.$list_name.'@'.$site_host.'</a><li>Over the web: <a target="other" href="'.&lweb::HrefThisScript().'?enter='.$list_name.'">click here</a>'.$NNTPString.'</ul> <b>We recommend that you now create an<br>administrator for your mailing list.</b><p>'.$lweb::cgi->hidden(-name => 'IsListAdm').$lweb::cgi->hidden(-name => 'NotifySubm').$lweb::cgi->hidden(-name => 'RcvAdmMail')));
                    }
                }

                if (length($lweb::cgi->param('login_name')) > 0) {
                    &Out::add('<hr size=1>');
                    &Out::add(&lweb::FormToGoSomeplace("Go to the site admin menu", 'site_admin2', 'If you prefer, you can instead go to the<br>site admin menu.<p>'));

                    &Out::add('<hr size=1>');
                    &Out::add(&lweb::FormToGoSomeplace("Go to the list admin menu", 'list_admin2', 'Or go to the list admin menu.<p>'));
                }

                &Out::add('</td></tr><tr><td></td></tr>');
                &Out::add('</table>');
                &Out::add(&lweb::html_bottom_server_admin(""));
                &Out::send;


            }
            else {
                &lweb::send_site_admin_conf_page('Sorry, your mailing list could not be created.', "Please try again or contact technical support at<br>http://www.lyris.com/forms/ for help.");
            }
            return;
        }
        elsif ($lweb::cgi->param('mlist_state') eq 'edit') {
            my $delete_result;
            my $save_result;
            $save_result = &lyris::ListUpdate(%ThisAttribs);

            if ($save_result eq '1') {
                if ($lweb::cgi->param('list_context') eq 'list_admin') {
                    &lweb::send_list_admin_conf_page("Saved.");
                }
                else {
                    &lweb::send_site_admin_conf_page("Saved.");
                }
            }
            else {
                if ($lweb::cgi->param('list_context') eq 'list_admin') {
                    &lweb::send_list_admin_conf_page('Save failed!', &lweb::html_bug_report);
                }
                else {
                    &lweb::send_site_admin_conf_page('Save failed!', &lweb::html_bug_report);
                }
            }
            return;
        }
        else {
            if ($lweb::cgi->param('list_context') eq 'list_admin') {
                &lweb::send_list_admin_conf_page('Unknown command!', &lweb::html_bug_report);
            }
            else {
                &lweb::send_site_admin_conf_page('Unknown command!', &lweb::html_bug_report);
            }
        }

    }
}

sub site_doc1 {
    &lweb::RetrieveSiteLogo;

    # if doc_context is 'all' then user came here from server menu, so show server global docs
    my %Docs;
    if ($lweb::cgi->param('doc_context') eq 'all') {
        %Docs = &lyris::DocIDLangTitle('all');
    }
    elsif ($lweb::cgi->param('doc_context') eq 'list') {
        %Docs = &lyris::DocIDLangTitle("list: ".$lweb::cgi->param('list'));
    }
    else {
        %Docs = &lyris::DocIDLangTitle($lweb::cgi->param('site'));
    }
    my @docids = &lweb::ConvertAssoc2VSortArray(%Docs);

    &Out::new_page('Edit, create or delete a document');
    &Out::add(&lweb::html_top_site_admin('Edit, Create or Delete a Document'));

    &Out::add(&lweb::href_this_bookmark);
    &Out::add(&lweb::html_save_common_fields);
    $lweb::cgi->param('page', 'site_doc2');
    &Out::add($lweb::cgi->hidden(-name => 'doc_context'));
    &Out::add($lweb::cgi->hidden(-name => 'page'));
    &Out::add('<table border="0"><tr><td>');

    if (@docids > 0) {
        my $Size = 5;
        if (@docids < 5) { $Size = @docids };
        &Out::add($lweb::cgi->scrolling_list(-name => 'doc', '-values' => \@docids, -labels => \%Docs, '-size' => $Size));
        &Out::add('<p>');
        &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Edit Document'));
        &Out::add(' ');
        &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Create Document'));
        &Out::add(' ');
        &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Clone Document'));
    
        &Out::add('<p>');
        &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Delete Document'));
        &Out::add('<font size=-1>');
        &Out::add($lweb::cgi->checkbox(-name => 'confirmed', -label => '')."Are you sure? ");
        &Out::add('</font>');
    }
    else {
        &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Create Document'));
    }

    &Out::add('</td></tr>');
    &Out::add('</table>');
    &Out::add('</form>');

    if ($lweb::cgi->param('doc_context') eq 'all') {
        &Out::add(&lweb::html_bottom_site_admin("ServerDocuments"));
    }
    elsif ($lweb::cgi->param('doc_context') eq 'list') {
        &Out::add(&lweb::html_bottom_list_admin("ListDocuments"));
    }
    else {
        &Out::add(&lweb::html_bottom_site_admin("Documents"));
    }
    &Out::send;
}

sub site_doc2 {

    &lweb::RetrieveSiteLogo;

    if ((length($lweb::cgi->param('doc')) < 1) && (($lweb::cgi->param('button') eq 'Delete Document') || ($lweb::cgi->param('button') eq 'Edit Document'))) {
        if ($lweb::cgi->param('doc_context') eq 'all') {
            &lweb::send_server_admin_conf_page('You must first choose a document to act upon');
        }
        elsif ($lweb::cgi->param('doc_context') eq 'list') {
            &lweb::send_list_admin_conf_page('You must first choose a document to act upon');
        }
        else {
            &lweb::send_site_admin_conf_page('You must first choose a document to act upon');
        }
    return;
    }

    if ($lweb::cgi->param('button') eq 'Delete Document') {

        if ($lweb::cgi->param('confirmed') ne 'on') {
            if ($lweb::cgi->param('doc_context') eq 'all') {
                &lweb::send_server_admin_conf_page('Sorry, but you did not click the<br>"Are your sure?" check box.', "In order to delete a document, you must check the<br>\"Are your sure\" check box before pressing Delete.<p>This is a safety precaution to ensure that you<br>do not accidentally delete something important.<p>Please go back to the previous page and click the<br>\"Are you sure?\" check box if you are certain you<br>want to do delete this document.  Or, you can:");
            }
            elsif ($lweb::cgi->param('doc_context') eq 'list') {
                &lweb::send_list_admin_conf_page('Sorry, but you did not click the<br>"Are your sure?" check box.', "In order to delete a document, you must check the<br>\"Are your sure\" check box before pressing Delete.<p>This is a safety precaution to ensure that you<br>do not accidentally delete something important.<p>Please go back to the previous page and click the<br>\"Are you sure?\" check box if you are certain you<br>want to do delete this document.  Or, you can:");
            }
            else {
                &lweb::send_site_admin_conf_page('Sorry, but you did not click the<br>"Are your sure?" check box.', "In order to delete a document, you must check the<br>\"Are your sure\" check box before pressing Delete.<p>This is a safety precaution to ensure that you<br>do not accidentally delete something important.<p>Please go back to the previous page and click the<br>\"Are you sure?\" check box if you are certain you<br>want to do delete this document.  Or, you can:");
            }
            return;
        }

        my $delete_result;
        $delete_result = &lyris::DocDeleteID($lweb::cgi->param('doc'));

        if ($delete_result eq '1') {
            if ($lweb::cgi->param('doc_context') eq 'all') {
                &lweb::send_server_admin_conf_page('Deleted document.');
            }
            elsif ($lweb::cgi->param('doc_context') eq 'list') {
                &lweb::send_list_admin_conf_page('Deleted document.');
            }
            else {
                &lweb::send_site_admin_conf_page('Deleted document.');
            }
        }
        else {
            if ($lweb::cgi->param('doc_context') eq 'all') {
                &lweb::send_server_admin_conf_page('Failed to delete document.', &lweb::html_bug_report);
            }
            elsif ($lweb::cgi->param('doc_context') eq 'list') {
                &lweb::send_list_admin_conf_page('Failed to delete document.', &lweb::html_bug_report);
            }
            else {
                &lweb::send_site_admin_conf_page('Failed to delete document.', &lweb::html_bug_report);
            }
        }
        return;
    }

    my %LanguageLabels = &lyris::CountryLangListEngNat;
    my @Languages = &lweb::ConvertAssoc2VSortArray(%LanguageLabels);

    if ($lweb::cgi->param('button') eq 'Create Document') {
        $lweb::cgi->param('Title', '');
        &Out::new_page('Create New Document');
        &Out::add(&lweb::html_top_site_admin('Create a New Document'));
    }
    elsif (($lweb::cgi->param('button') eq 'Edit Document') || ($lweb::cgi->param('button') eq 'Clone Document')) {
        my %ThisAttribs = &lyris::DocAttribsID($lweb::cgi->param('doc'));
        $lweb::cgi->param('DocID', $ThisAttribs{'DocID'});
        $lweb::cgi->param('Title', $ThisAttribs{'Title'});
        $lweb::cgi->param('Language', $ThisAttribs{'Language'});
        $lweb::cgi->param('DocType', $ThisAttribs{'DocType'});
        $lweb::cgi->param('NativTitle', $ThisAttribs{'NativTitle'});
        $lweb::cgi->param('Body', $ThisAttribs{'Body'});
        $lweb::cgi->param('Author', $ThisAttribs{'Author'});
        $lweb::cgi->param('Created', $ThisAttribs{'Created'});
        $lweb::cgi->param('Modified', $ThisAttribs{'Modified'});
        $lweb::cgi->param('Modifier', $ThisAttribs{'Modifier'});
        if ($lweb::cgi->param('button') eq 'Clone Document') {
            &Out::new_page('Clone of Document - '.$lweb::cgi->param('Title'));
            &Out::add(&lweb::html_top_site_admin('Clone of Document: "'.$lweb::cgi->param('Title').'"'));
        }
        else {
            &Out::new_page('Edit Document - '.$lweb::cgi->param('Title'));
            &Out::add(&lweb::html_top_site_admin('Edit Document: "'.$lweb::cgi->param('Title').'"'));
        }
    }
    else {
        if ($lweb::cgi->param('doc_context') eq 'all') {
            &lweb::send_server_admin_conf_page('Unknown context!', &lweb::html_bug_report);
        }
        elsif ($lweb::cgi->param('doc_context') eq 'list') {
            &lweb::send_list_admin_conf_page('Unknown context!', &lweb::html_bug_report);
        }
        else {
            &lweb::send_site_admin_conf_page('Unknown context!', &lweb::html_bug_report);
        }
        return;
    }

    &Out::add(&lweb::href_this_bookmark);
    &Out::add(&lweb::TopOfGenericForm);

    if ($lweb::cgi->param('button') eq 'Create Document') {
        $lweb::cgi->param('doc_state', 'create');
    }
    elsif ($lweb::cgi->param('button') eq 'Clone Document') {
        $lweb::cgi->param('doc_state', 'create');
        $lweb::cgi->param('Title', $lweb::cgi->param('Title')."-clone");
    }
    else {
        $lweb::cgi->param('doc_state', 'edit');
        &Out::add($lweb::cgi->hidden(-name => 'DocID'));
    }

    my %docdesc=&lyris::DocTypesAllDesc;

    my $key;
    foreach $key( keys (%docdesc) ) {
        $docdesc{$key} = substr(($key . ": ".$docdesc{$key}), 0, 70);
    }
    my @doctypes = &lweb::ConvertAssoc2VSortArray(%docdesc);

    &Out::add(&lweb::FormItem('Name', 'Name of the document.  Spaces are not allowed.', $lweb::cgi->textfield(-name => 'Title', -size => 40, -maxlength => 250), 1, 0 ));
    &Out::add(&lweb::FormItem('Language', 'Language used in this document.', $lweb::cgi->popup_menu(-name => 'Language', -default => 'English', '-values' => \@Languages, -labels => \%LanguageLabels), 1));
    &Out::add(&lweb::FormItem('Type', 'Type of the document, defines the contexts in which this document will be visible.', $lweb::cgi->popup_menu(-name => 'DocType', -default => '', '-values' => \@doctypes, -labels => \%docdesc), 1));
    &Out::add(&lweb::FormItem('Title', 'Title of the document, in its native language.  Will be used as the message subject.', $lweb::cgi->textfield(-name => 'NativTitle', -size => 40, -maxlength => 250), 1));
    &Out::add(&lweb::FormItem('Body', 'Full text of the document. '.$lweb::cgi->checkbox(-name => 'wrap', -checked => 'checked', -label => 'Word-wrap on'), $lweb::cgi->textarea(-name => 'Body', -columns => 75, -rows => 15, '-wrap' => 'virtual'), 1, 1));
    #&Out::add(&lweb::FormItem('Body', 'Full text of the document', $lweb::cgi->textarea(-name => 'Body', -columns => 60, -rows => 15, 'wrap' => 'VIRTUAL')));

    &Out::add('<tr><td colspan=2><br>');
    $lweb::cgi->param('page', 'site_doc3');
    &Out::add(&lweb::html_save_common_fields);
    &Out::add($lweb::cgi->hidden(-name => 'page'));
    &Out::add($lweb::cgi->hidden(-name => 'doc_state'));
    &Out::add($lweb::cgi->hidden(-name => 'doc_context'));
    &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Save').' '.$lweb::cgi->reset.' '.$lweb::cgi->submit(-name => 'button', -value => 'Do not save'));
    &Out::add('</td></tr>');
    &Out::add('</table>');
    &Out::add('</form>');

    &Out::add(&lweb::html_bottom_site_admin("CreateDocument"));
    &Out::send;
}

sub site_doc3 {

    &lweb::RetrieveSiteLogo;
    my %ThisAttribs;
    $ThisAttribs{'DocID'} = $lweb::cgi->param('DocID');
    $ThisAttribs{'Title'} = $lweb::cgi->param('Title');
    $ThisAttribs{'Language'} = $lweb::cgi->param('Language');
    $ThisAttribs{'DocType'} = $lweb::cgi->param('DocType');
    $ThisAttribs{'NativTitle'} = $lweb::cgi->param('NativTitle');

    if ($lweb::cgi->param('wrap') eq 'on') {
        $ThisAttribs{'Body'} = &lweb::LineWrap($lweb::cgi->param('Body'));
    }
    else {
        $ThisAttribs{'Body'} = $lweb::cgi->param('Body');
    }

    if ($lweb::cgi->param('doc_context') eq 'all') {
        $ThisAttribs{'Site'} = 'all';
    }
    elsif ($lweb::cgi->param('doc_context') eq 'list') {
        $ThisAttribs{'Site'} = "list: ".$lweb::cgi->param('list');
    }
    else {
        $ThisAttribs{'Site'} = $lweb::cgi->param('site');
    }

    if (length($lweb::cgi->param('login_name')) > 0) {
        $ThisAttribs{'Author'} = $lweb::cgi->param('login_name');
    }
    else {
        $ThisAttribs{'Author'} = 'unknown';
    }

    if ($lweb::cgi->param('button') ne 'Save') {
        if ($lweb::cgi->param('doc_context') eq 'all') {
            &lweb::server_admin;
        }
        elsif ($lweb::cgi->param('doc_context') eq 'list') {
            &lweb::list_admin2;
        }
        else {
            &lweb::site_admin2;
        }
    }
    else {
        if ((length($ThisAttribs{'Title'}) < 1) || (length($ThisAttribs{'NativTitle'}) < 1) || (length($ThisAttribs{'Body'}) < 1)) {
            if ($lweb::cgi->param('doc_context') eq 'all') {
                &lweb::send_server_admin_conf_page('The "Name", "Title" and "Body" fields must be filled in.', "Please go back to the previous page and enter these fields.<p>Or, press button to:");
            }
            elsif ($lweb::cgi->param('doc_context') eq 'list') {
                &lweb::send_list_admin_conf_page('The "Name", "Title" and "Body" fields must be filled in.', "Please go back to the previous page and enter these fields.<p>Or, press button to:");
            }
            else {
                &lweb::send_site_admin_conf_page('The "Name", "Title" and "Body" fields must be filled in.', "Please go back to the previous page and enter these fields.<p>Or, press button to:");
            }
            return;
        }

        # check for spaces in the name - spaces are not allowed
        if ((index($ThisAttribs{'Title'}, " ") > 0)) {
            if ($lweb::cgi->param('doc_context') eq 'all') {
                &lweb::send_server_admin_conf_page('The "Name" of the document must not have spaces in it.', "Please go back to the previous page and correct this.<p>Or, press button to:");
            }
            elsif ($lweb::cgi->param('doc_context') eq 'list') {
                &lweb::send_list_admin_conf_page('The "Name" of the document must not have spaces in it.', "Please go back to the previous page and correct this.<p>Or, press button to:");
            }
            else {
                &lweb::send_site_admin_conf_page('The "Name" of the document must not have spaces in it.', "Please go back to the previous page and correct this.<p>Or, press button to:");
            }
            return;
        }

        if ($lweb::cgi->param('doc_state') eq 'create') {

            # check for a already-existing document
            my %test_attribs = &lyris::DocAttribs($ThisAttribs{'Title'}, $ThisAttribs{'Language'});
            if ($test_attribs{"DocID"} > 0) {
                if ($lweb::cgi->param('doc_context') eq 'all') {
                    &lweb::send_server_admin_conf_page('Sorry, but a document with that name<br>and language already exists.', "Please go back to the previous page and choose<br>a different document name.<p>Or, press button to:");
                }
                elsif ($lweb::cgi->param('doc_context') eq 'list') {
                    &lweb::send_list_admin_conf_page('Sorry, but a document with that name<br>and language already exists.', "Please go back to the previous page and choose<br>a different document name.<p>Or, press button to:");
                }
                else {
                    &lweb::send_site_admin_conf_page('Sorry, but a document with that name<br>and language already exists.', "Please go back to the previous page and choose<br>a different document name.<p>Or, press button to:");
                }
                return;
            }

            my $delete_result;
            my $save_result;
            $save_result = &lyris::DocCreate(%ThisAttribs);
            $lweb::cgi->param('doc', $save_result);

            if ($save_result > 1) {
                if ($lweb::cgi->param('doc_context') eq 'all') {
                    &lweb::send_server_admin_conf_page("Saved.", &lweb::FormToGoSomeplace("Edit Document", 'site_doc2', 'To go back and edit your document, click here: '.$lweb::cgi->hidden(-name => 'doc').$lweb::cgi->hidden(-name => 'doc_context'))."<p>For your reference, this is how your document will look in email:<pre><hr>Subject: ".$lweb::cgi->escapeHTML($ThisAttribs{'NativTitle'})."\n\n".$lweb::cgi->escapeHTML($ThisAttribs{'Body'})."<hr></pre>");
                }
                elsif ($lweb::cgi->param('doc_context') eq 'list') {
                    &lweb::send_list_admin_conf_page("Saved.", &lweb::FormToGoSomeplace("Edit Document", 'site_doc2', 'To go back and edit your document, click here: '.$lweb::cgi->hidden(-name => 'doc').$lweb::cgi->hidden(-name => 'doc_context'))."<p>For your reference, this is how your document will look in email:<pre><hr>Subject: ".$lweb::cgi->escapeHTML($ThisAttribs{'NativTitle'})."\n\n".$lweb::cgi->escapeHTML($ThisAttribs{'Body'})."<hr></pre>");
                }
                else {
                    &lweb::send_site_admin_conf_page("Saved.", &lweb::FormToGoSomeplace("Edit Document", 'site_doc2', 'To go back and edit your document, click here: '.$lweb::cgi->hidden(-name => 'doc').$lweb::cgi->hidden(-name => 'doc_context'))."<p>For your reference, this is how your document will look in email:<pre><hr>Subject: ".$lweb::cgi->escapeHTML($ThisAttribs{'NativTitle'})."\n\n".$lweb::cgi->escapeHTML($ThisAttribs{'Body'})."<hr></pre>");
                }
            }
            else {
                if ($lweb::cgi->param('doc_context') eq 'all') {
                    &lweb::send_server_admin_conf_page('Save failed!', &lweb::html_bug_report);
                }
                elsif ($lweb::cgi->param('doc_context') eq 'list') {
                    &lweb::send_list_admin_conf_page('Save failed!', &lweb::html_bug_report);
                }
                else {
                    &lweb::send_site_admin_conf_page('Save failed!', &lweb::html_bug_report);
                }
            }
            return;
        }
        elsif ($lweb::cgi->param('doc_state') eq 'edit') {
            my $delete_result;
            my $save_result;
            $save_result = &lyris::DocUpdateID(%ThisAttribs);
            $lweb::cgi->param('doc', $ThisAttribs{'DocID'});

            if ($save_result eq '1') {
                if ($lweb::cgi->param('doc_context') eq 'all') {
                    &lweb::send_server_admin_conf_page("Saved.", &lweb::FormToGoSomeplace("Edit Document", 'site_doc2', 'To go back and edit your document, click here: '.$lweb::cgi->hidden(-name => 'doc').$lweb::cgi->hidden(-name => 'doc_context'))."<p>For your reference, this is how your document will look in email:<pre><hr>Subject: ".$lweb::cgi->escapeHTML($ThisAttribs{'NativTitle'})."\n\n".$lweb::cgi->escapeHTML($ThisAttribs{'Body'})."<hr></pre>");
                }
                elsif ($lweb::cgi->param('doc_context') eq 'list') {
                    &lweb::send_list_admin_conf_page("Saved.", &lweb::FormToGoSomeplace("Edit Document", 'site_doc2', 'To go back and edit your document, click here: '.$lweb::cgi->hidden(-name => 'doc').$lweb::cgi->hidden(-name => 'doc_context'))."<p>For your reference, this is how your document will look in email:<pre><hr>Subject: ".$lweb::cgi->escapeHTML($ThisAttribs{'NativTitle'})."\n\n".$lweb::cgi->escapeHTML($ThisAttribs{'Body'})."<hr></pre>");
                }
                else {
                    &lweb::send_site_admin_conf_page("Saved.", &lweb::FormToGoSomeplace("Edit Document", 'site_doc2', 'To go back and edit your document, click here: '.$lweb::cgi->hidden(-name => 'doc').$lweb::cgi->hidden(-name => 'doc_context'))."<p>For your reference, this is how your document will look in email:<pre><hr>Subject: ".$lweb::cgi->escapeHTML($ThisAttribs{'NativTitle'})."\n\n".$lweb::cgi->escapeHTML($ThisAttribs{'Body'})."<hr></pre>");
                }
            }
            else {
                if ($lweb::cgi->param('doc_context') eq 'all') {
                    &lweb::send_server_admin_conf_page('Save failed!', &lweb::html_bug_report);
                }
                elsif ($lweb::cgi->param('doc_context') eq 'list') {
                    &lweb::send_list_admin_conf_page('Save failed!', &lweb::html_bug_report);
                }
                else {
                    &lweb::send_site_admin_conf_page('Save failed!', &lweb::html_bug_report);
                }
            }
            return;
        }
        else {
            if ($lweb::cgi->param('doc_context') eq 'all') {
                &lweb::send_server_admin_conf_page('Unknown command!', &lweb::html_bug_report);
            }
            elsif ($lweb::cgi->param('doc_context') eq 'list') {
                &lweb::send_list_admin_conf_page('Unknown command!', &lweb::html_bug_report);
            }
            else {
                &lweb::send_site_admin_conf_page('Unknown command!', &lweb::html_bug_report);
            }
        }

    }
}


sub site_act1 {
    &lweb::RetrieveSiteLogo;

    # if doc_context is 'all' then user came here from server menu, so show server global refused phrases
    my %Docs;
    if ($lweb::cgi->param('phrase_context') eq 'all') {
        %Acts = &lyris::PhraseAllText("all");
    }
    elsif ($lweb::cgi->param('phrase_context') eq 'list') {
        %Acts = &lyris::PhraseAllText("list: ".$lweb::cgi->param('list'));
    }
    else {
        %Acts = &lyris::PhraseAllText($lweb::cgi->param('site'));
    }

    foreach $key(keys(%Acts)) {
        if (length($Acts{$key}) > 40) {
            $Acts{$key} = substr($Acts{$key}, 0, 40).'...';
        }
    }

    my @phrases = &lweb::ConvertAssoc2VSortArray(%Acts);

    &Out::new_page('Edit, create or delete an action phrase');
    &Out::add(&lweb::html_top_site_admin('Edit, Create or Delete an Action Phrase'));

    &Out::add(&lweb::href_this_bookmark);
    &Out::add(&lweb::html_save_common_fields);
    $lweb::cgi->param('page', 'site_act2');
    &Out::add($lweb::cgi->hidden(-name => 'list_context'));
    &Out::add($lweb::cgi->hidden(-name => 'list'));
    &Out::add($lweb::cgi->hidden(-name => 'page'));
    &Out::add($lweb::cgi->hidden(-name => 'phrase_context'));
    &Out::add('<table border="0"><tr><td>');

    if (@phrases > 0) {
        #&Out::add('<h3>Choose a command:</h3>');
        #&Out::add('<ul><b>Edit or delete an existing action phrase:</b><br>');
        my $Size = 5;
        if (@phrases < 5) { $Size = @phrases };
        &Out::add($lweb::cgi->scrolling_list(-name => 'phrase', '-values' => \@phrases, -labels => \%Acts, '-size' => $Size));
        &Out::add('<p>');
        &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Edit Phrase'));
        &Out::add(' ');
        &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Create Phrase'));
        &Out::add(' ');
        &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Clone Phrase'));
        &Out::add('<p>');
        &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Delete Phrase'));
        &Out::add('<br><font size=-1>');
        &Out::add($lweb::cgi->checkbox(-name => 'confirmed', -label => '')."Are you sure?");
        &Out::add('</font>');

    }
    else {
        &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Create Phrase'));
    }

    &Out::add('</td></tr>');
    &Out::add('</table>');
    &Out::add('</form>');
    #&Out::add($lweb::cgi->endform);
    if ($lweb::cgi->param('phrase_context') eq 'all') {
        &Out::add(&lweb::html_bottom_site_admin("ServerActionPhrases"));
    }
    elsif ($lweb::cgi->param('phrase_context') eq 'list') {
        &Out::add(&lweb::html_bottom_list_admin("ListActionPhrases"));
    }
    else {
        &Out::add(&lweb::html_bottom_site_admin("SiteActionPhrases"));
    }
    &Out::send;
}

sub site_act2 {

    &lweb::RetrieveSiteLogo;

    if ((length($lweb::cgi->param('phrase')) < 1) && (($lweb::cgi->param('button') eq 'Delete Phrase') || ($lweb::cgi->param('button') eq 'Edit Phrase'))) {
        &lweb::send_site_admin_conf_page('You must first choose a phrase to act upon');
        return;
    }

    if ($lweb::cgi->param('button') eq 'Delete Phrase') {

        if ($lweb::cgi->param('confirmed') ne 'on') {
            if ($lweb::cgi->param('phrase_context') eq 'all') {
                &lweb::send_server_admin_conf_page('Sorry, but you did not click the<br>"Are your sure?" check box.', "In order to delete an action phrase, you must check the<br>\"Are your sure\" check box before pressing Delete.<p>This is a safety precaution to ensure that you<br>do not accidentally delete something important.<p>Please go back to the previous page and click the<br>\"Are you sure?\" check box if you are certain you<br>want to do delete this action phrase.  Or, you can:");
            }
            elsif ($lweb::cgi->param('phrase_context') eq 'list') {
                &lweb::send_list_admin_conf_page('Sorry, but you did not click the<br>"Are your sure?" check box.', "In order to delete an action phrase, you must check the<br>\"Are your sure\" check box before pressing Delete.<p>This is a safety precaution to ensure that you<br>do not accidentally delete something important.<p>Please go back to the previous page and click the<br>\"Are you sure?\" check box if you are certain you<br>want to do delete this action phrase.  Or, you can:");
            }
            else {
                &lweb::send_site_admin_conf_page('Sorry, but you did not click the<br>"Are your sure?" check box.', "In order to delete an action phrase, you must check the<br>\"Are your sure\" check box before pressing Delete.<p>This is a safety precaution to ensure that you<br>do not accidentally delete something important.<p>Please go back to the previous page and click the<br>\"Are you sure?\" check box if you are certain you<br>want to do delete this action phrase.  Or, you can:");
            }
            return;
        }
    
        my $delete_result;
        $delete_result = &lyris::PhraseDelete($lweb::cgi->param('phrase'));

        if ($delete_result eq '1') {
            if ($lweb::cgi->param('phrase_context') eq 'all') {
                &lweb::send_server_admin_conf_page('Deleted phrase.');
            }
            elsif ($lweb::cgi->param('phrase_context') eq 'list') {
                &lweb::send_list_admin_conf_page('Deleted phrase.');
            }
            else {
                &lweb::send_site_admin_conf_page('Deleted phrase.');
            }
        }
        else {
            if ($lweb::cgi->param('phrase_context') eq 'all') {
                &lweb::send_server_admin_conf_page('Failed to delete phrase.', &lweb::html_bug_report);
            }
            if ($lweb::cgi->param('phrase_context') eq 'list') {
                &lweb::send_list_admin_conf_page('Failed to delete phrase.', &lweb::html_bug_report);
            }
            else {
                &lweb::send_site_admin_conf_page('Failed to delete phrase.', &lweb::html_bug_report);
            }
        }
        return;
    }

    my %LanguageLabels = &lyris::CountryLangListEngNat;
    my @Languages = &lweb::ConvertAssoc2VSortArray(%LanguageLabels);

    if ($lweb::cgi->param('phrase_context') eq 'list') {
        @responses=(&lweb::ArraySortAndUnDup(&lyris::DocTitleType("ACTION", "all"), &lyris::DocTitleType("ACTION", $lweb::cgi->param('site')), &lyris::DocTitleType("ACTION", "list: ".$lweb::cgi->param('list'))));
    }
    else {
        @responses=(&lweb::ArraySortAndUnDup(&lyris::DocTitleType("ACTION", "all"), &lyris::DocTitleType("ACTION", $lweb::cgi->param('site'))));
    }


    %applies = ('all' => 'phrase appears anywhere in the message', 'body'=> 'phrase appears in the message body', 'subject' => 'phrase appears in the subject line', 'from' => 'phrase appears in the message From: line', 'header' => 'phrase appears in the message header', 'subject-body' => 'phrase appears in the message body or subject', 'not-body' => 'phrase does not appear in the message body', 'not-header' => 'phrase does not appear in the message header', 'not-all' => 'phrase does not appear anywhere in the message', 'not-subject' => 'phrase does not appear in the subject line', 'not-from' => 'phrase does not appear in the message From: line', 'not-subject-body' => 'phrase does not appear in the message body or subject');
    @applies_list = &lweb::ConvertAssoc2VSortArray(%applies);

    if ($lweb::cgi->param('button') eq 'Create Phrase') {
        $lweb::cgi->param('Title', '');
        &Out::new_page('Create New Phrase');
        &Out::add(&lweb::html_top_site_admin('Create a New Action Phrase'));
    }
    elsif (($lweb::cgi->param('button') eq 'Edit Phrase') || ($lweb::cgi->param('button') eq 'Clone Phrase')) {
        my %ThisAttribs = &lyris::PhraseAttribs($lweb::cgi->param('phrase'));
        $lweb::cgi->param('PhraseID', $ThisAttribs{'PhraseID'});
        $lweb::cgi->param('Phrase', $ThisAttribs{'Phrase'});
        $lweb::cgi->param('Context', $ThisAttribs{'Context'});
        $lweb::cgi->param('DocTitle', $ThisAttribs{'DocTitle'});
        $lweb::cgi->param('AppliesTo', $ThisAttribs{'AppliesTo'});
        $lweb::cgi->param('PgmBefore', $ThisAttribs{'PgmBefore'});
        $lweb::cgi->param('PgmAfter', $ThisAttribs{'PgmAfter'});
        $lweb::cgi->param('Notify', $ThisAttribs{'Notify'});
        $lweb::cgi->param('Replace', $ThisAttribs{'Replace'});

        if ($lweb::cgi->param('button') eq 'Clone Phrase') {
            &Out::new_page('Clone Phrase');
            &Out::add(&lweb::html_top_site_admin('Clone Phrase'));
        }
        else {
            &Out::new_page('Edit Phrase');
            &Out::add(&lweb::html_top_site_admin('Edit Phrase'));
        }

    }
    else {
        if ($lweb::cgi->param('phrase_context') eq 'all') {
            &lweb::send_server_admin_conf_page('Unknown context!', &lweb::html_bug_report);
        }
        elsif ($lweb::cgi->param('phrase_context') eq 'list') {
            &lweb::send_list_admin_conf_page('Unknown context!', &lweb::html_bug_report);
        }
        else {
            &lweb::send_site_admin_conf_page('Unknown context!', &lweb::html_bug_report);
        }
        return;
    }

    &Out::add(&lweb::href_this_bookmark);
    &Out::add(&lweb::TopOfGenericForm);

    if (($lweb::cgi->param('button') eq 'Create Phrase') || ($lweb::cgi->param('button') eq 'Clone Phrase')) {
        $lweb::cgi->param('phrase_state', 'create');
        $lweb::cgi->param('PhraseID', '');
    }
    else {
        $lweb::cgi->param('phrase_state', 'edit');
        &Out::add($lweb::cgi->hidden(-name => 'PhraseID'));
        $lweb::cgi->param('Title', $lweb::cgi->param('Title')."-clone");
    }

    my %docdesc=&lyris::DocTypesAllDesc;

    my $key;
    foreach $key( keys (%docdesc) ) {
        $docdesc{$key} = substr(($key . ": ".$docdesc{$key}), 0, 70);
    }
    my @doctypes = &lweb::ConvertAssoc2VSortArray(%docdesc);


    my @lists;
    my %lists_index;
    if ($lweb::cgi->param('phrase_context') eq 'all') {
        #@lists = ('lyris@', 'all sites', 'all lists', &lyris::ListForSite($lweb::cgi->param('site')));
        #@lists = ('lyris@', 'all sites', &lyris::ListAll);
        @lists = (&lyris::ListAll);

        foreach $list(@lists) {
            $lists_index{$list} = "Mailing list: '".$list."'";
        }
        $lists_index{"all sites"} = "All mailing lists on this server";
        $lists_index{"lyris@"} = "Mail sent to the lyris@ command address";

        unshift(@lists, "all sites");
        unshift(@lists, "lyris@");

        %Responders = &lyris::RespondBySite("");
        foreach $item(keys(%Responders)) {
            push (@lists, "responder: ".$item);
            $lists_index{"responder: ".$item} = "Auto-responder: '".$Responders{$item}."'";
        }
    

    }
    elsif ($lweb::cgi->param('phrase_context') eq 'list') {
        #@lists = ('all lists', &lyris::ListForSite($lweb::cgi->param('site')));
        $list = $lweb::cgi->param('list');
        @lists = $list;
        $lists_index{$list} = "Mailing list: '".$list."'";

        %Responders = &lyris::RespondBySite("list: ".$lweb::cgi->param('list'));
        foreach $item(keys(%Responders)) {
            push (@lists, "responder: ".$item);
            $lists_index{"responder: ".$item} = "Auto-responder: '".$Responders{$item}."'";
        }

        #unshift(@lists, "lyris@");
    }
    else {
        #@lists = ('all lists', &lyris::ListForSite($lweb::cgi->param('site')));
        @lists = (&lyris::ListForSite($lweb::cgi->param('site')));

        foreach $list(@lists) {
            $lists_index{$list} = "Mailing list: '".$list."'";
        }
        $lists_index{"all lists"} = "All mailing lists on this site";
        #$lists_index{"lyris@"} = "lyris@ command address";

        unshift(@lists, "all lists");

        %Responders = &lyris::RespondBySite($lweb::cgi->param('site'));
        foreach $item(keys(%Responders)) {
            push (@lists, "responder: ".$item);
            $lists_index{"responder: ".$item} = "Auto-responder: '".$Responders{$item}."'";
        }

        #unshift(@lists, "lyris@");
    }


    #if ($lweb::cgi->param('list_context') eq 'list_admin') {
    #    @lists = $lweb::cgi->param('list');
    #}

    $ResponseCount = @responses;
    #if ($ResponseCount < 1) {
    #    if ($lweb::cgi->param('phrase_context') eq 'all') {
    #        &lweb::send_server_admin_conf_page('Before you can create an action phrase, <br>you must first create at least one<br>document of type "ACTION"','You can use the "Server Documents" button from the<br>Server Admin Menu menu to create documents.');
    #        return;
    #    }
    #    elsif ($lweb::cgi->param('phrase_context') eq 'list') {
    #        &lweb::send_list_admin_conf_page('Before you can create an action phrase, <br>you must first create at least one<br>document of type "ACTION"','You can use the "Server Documents" button from the<br>Server Admin Menu menu to create documents.');
    #        return;
    #    }
    #    else {
    #        &lweb::send_site_admin_conf_page('Before you can create an action phrase, <br>you must first create at least one<br>document of type "ACTION"','You can use the "Documents" button from the<br>Site Admin Menu menu to create documents.');
    #        return;
    #    }
    #}

    @responses = (@responses, "nothing", "continue");

    #&Out::add(&lweb::FormItem('Phrase', 'Word or phrase which should produce an action.  To have several<br>phrases, separate each with a carriage return. (240 character limit)', $lweb::cgi->textfield(-name => 'Phrase', -size => 40, -maxlength => 250), 1));
    &Out::add(&lweb::FormItem('Phrase', 'Word or phrase which should produce an action.  To have several<br>phrases, separate each with a carriage return.', $lweb::cgi->textarea(-name => 'Phrase', -columns => 50, -rows => 5), 1, 0, 'Phrase'));
    &Out::add(&lweb::FormItem('Response', 'What should be sent when this action happens (from documents)', $lweb::cgi->popup_menu(-name => 'DocTitle', '-values' => \@responses), 1, 0, 'Response1'));
    &Out::add(&lweb::FormItem('Rule', 'What rule determines when this action occurs', $lweb::cgi->popup_menu(-name => 'AppliesTo', -default => 'subject-body', '-values' => \@applies_list, -labels => \%applies), 0, 0, 'Rule'));
    &Out::add(&lweb::FormItem('Context', 'In what context does this apply', $lweb::cgi->popup_menu(-name => 'Context', -default => 'English', '-values' => \@lists, -labels => \%lists_index), 0, 0, 'Context'));
    &Out::add(&lweb::FormItem('Notify', 'Email addresses of people to notify when this action occurs', $lweb::cgi->textarea(-name => 'Notify', -columns => 50, -rows => 2), 0, 0, 'Notify1'));
    &Out::add(&lweb::FormItem('Replace<br>With', 'Optional: replace any matched text with this text', $lweb::cgi->textfield(-name => 'Replace', -size => 55, -maxlength => 250), 0, 0, 'ReplaceWith'));
    &Out::add(&lweb::FormItem('Run a program<br>before', 'Optional: run a program before processing this action phrase', $lweb::cgi->textfield(-name => 'PgmBefore', -size => 55, -maxlength => 250), 0, 0, 'Runaprogrambefore1'));
    &Out::add(&lweb::FormItem('Run a program<br>after', 'Optional: run a program after processing this action phrase', $lweb::cgi->textfield(-name => 'PgmAfter', -size => 55, -maxlength => 250), 0, 0, 'Runaprogramafter1'));

    &Out::add('<tr><td colspan=2><br>');
    $lweb::cgi->param('page', 'site_act3');
    &Out::add(&lweb::html_save_common_fields);
    &Out::add($lweb::cgi->hidden(-name => 'page'));
    &Out::add($lweb::cgi->hidden(-name => 'list_context'));
    &Out::add($lweb::cgi->hidden(-name => 'list'));
    &Out::add($lweb::cgi->hidden(-name => 'phrase_state'));
    &Out::add($lweb::cgi->hidden(-name => 'phrase_context'));
    &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Save').' '.$lweb::cgi->reset.' '.$lweb::cgi->submit(-name => 'button', -value => 'Do not save'));
    &Out::add('</td></tr>');
    &Out::add('</table>');
    &Out::add('</form>');
    #&Out::add($lweb::cgi->endform);

    &Out::add(&lweb::html_bottom_site_admin("CreatePhrase"));
    &Out::send;
}

sub site_act3 {

    &lweb::RetrieveSiteLogo;
    my %ThisAttribs;
    $ThisAttribs{'PhraseID'} = $lweb::cgi->param('PhraseID');
    $ThisAttribs{'Phrase'} = $lweb::cgi->param('Phrase');
    $ThisAttribs{'Context'} = $lweb::cgi->param('Context');
    $ThisAttribs{'DocTitle'} = $lweb::cgi->param('DocTitle');
    $ThisAttribs{'AppliesTo'} = $lweb::cgi->param('AppliesTo');
    $ThisAttribs{'PgmBefore'} = $lweb::cgi->param('PgmBefore');
    $ThisAttribs{'PgmAfter'} = $lweb::cgi->param('PgmAfter');
    $ThisAttribs{'Notify'} = $lweb::cgi->param('Notify');
    $ThisAttribs{'Replace'} = $lweb::cgi->param('Replace');

    if (length($ThisAttribs{'Phrase'}) > 240) {
        if ($lweb::cgi->param('phrase_context') eq 'all') {
            &lweb::send_server_admin_conf_page('Sorry, but the Phrase field is limited to a<br>total of 240 characters.', 'You entered more than 240 characters in the Phrase field.<br>Please go back to the previous page and correct this.<p>Your phrase has not yet been saved.<p>For your information, the first 240 characters of your phrase are:<pre>'.substr($ThisAttribs{'Phrase'},0,239).'</pre>');
        }
        elsif ($lweb::cgi->param('phrase_context') eq 'list') {
            &lweb::send_list_admin_conf_page('Sorry, but the Phrase field is limited to a<br>total of 240 characters.', 'You entered more than 240 characters in the Phrase field.<br>Please go back to the previous page and correct this.<p>Your phrase has not yet been saved.<p>For your information, the first 240 characters of your phrase are:<pre>'.substr($ThisAttribs{'Phrase'},0,239).'</pre>');
        }
        else {
            &lweb::send_site_admin_conf_page('Sorry, but the Phrase field is limited to a<br>total of 240 characters.', 'You entered more than 240 characters in the Phrase field.<br>Please go back to the previous page and correct this.<p>Your phrase has not yet been saved.<p>For your information, the first 240 characters of your phrase are:<pre>'.substr($ThisAttribs{'Phrase'},0,239).'</pre>');
        }
        return;
    }
    

    if ($lweb::cgi->param('phrase_context') eq 'all') {
        $ThisAttribs{'Site'} = 'all';
    }
    elsif ($lweb::cgi->param('phrase_context') eq 'list') {
        $ThisAttribs{'Site'} = 'list: '.$lweb::cgi->param('list');
    }
    else {
        $ThisAttribs{'Site'} = $lweb::cgi->param('site');
    }

    if ($lweb::cgi->param('button') ne 'Save') {
        if ($lweb::cgi->param('phrase_context') eq 'all') {
            &lweb::server_admin;
        }
        elsif ($lweb::cgi->param('phrase_context') eq 'list') {
            &lweb::list_admin2;
        }
        else {
            &lweb::site_admin2;
        }
    }
    else {
        if (length($ThisAttribs{'Phrase'}) < 1) {
            if ($lweb::cgi->param('phrase_context') eq 'all') {
                &lweb::send_server_admin_conf_page('The "Phrase" field must be filled in.', "Please go back to the previous page and enter these fields.<p>Or, press button to:");
            }
            elsif ($lweb::cgi->param('phrase_context') eq 'list') {
                &lweb::send_list_admin_conf_page('The "Phrase" field must be filled in.', "Please go back to the previous page and enter these fields.<p>Or, press button to:");
            }
            else {
                &lweb::send_site_admin_conf_page('The "Phrase" field must be filled in.', "Please go back to the previous page and enter these fields.<p>Or, press button to:");
            }
            return;
        }

        if (length($ThisAttribs{'DocTitle'}) < 1) {
            if ($lweb::cgi->param('phrase_context') eq 'all') {
                &lweb::send_server_admin_conf_page('The "Response" field must be filled in<br>with a response document name.', "Please go back to the previous page and enter this information.<p>Or, press button to:");
            }
            elsif ($lweb::cgi->param('phrase_context') eq 'list') {
                &lweb::send_list_admin_conf_page('The "Response" field must be filled in<br>with a response document name.', "Please go back to the previous page and enter this information.<p>Or, press button to:");
            }
            else {
                &lweb::send_site_admin_conf_page('The "Response" field must be filled in<br>with a response document name.', "Please go back to the previous page and enter this information.<p>Or, press button to:");
            }
            return;
        }

        if ($lweb::cgi->param('phrase_state') eq 'create') {
            my $delete_result;
            my $save_result;
            $phrase_id = &lyris::PhraseCreate(%ThisAttribs);

            if ($phrase_id > 0) {
                if ($lweb::cgi->param('phrase_context') eq 'all') {
                    &lweb::send_server_admin_conf_page("Saved.");
                }
                elsif ($lweb::cgi->param('phrase_context') eq 'list') {
                    &lweb::send_list_admin_conf_page("Saved.");
                }
                else {
                    &lweb::send_site_admin_conf_page("Saved.");
                }
            }
            else {
                if ($lweb::cgi->param('phrase_context') eq 'all') {
                    &lweb::send_server_admin_conf_page('Save failed!', &lweb::html_bug_report);
                }
                elsif ($lweb::cgi->param('phrase_context') eq 'list') {
                    &lweb::send_list_admin_conf_page('Save failed!', &lweb::html_bug_report);
                }
                else {
                    &lweb::send_site_admin_conf_page('Save failed!', &lweb::html_bug_report);
                }
            }
            return;
        }
        elsif ($lweb::cgi->param('phrase_state') eq 'edit') {
            my $delete_result;
            my $save_result;
            $save_result = &lyris::PhraseUpdate(%ThisAttribs);

            if ($save_result eq '1') {
                if ($lweb::cgi->param('phrase_context') eq 'all') {
                    &lweb::send_server_admin_conf_page("Saved.");
                }
                elsif ($lweb::cgi->param('phrase_context') eq 'list') {
                    &lweb::send_list_admin_conf_page("Saved.");
                }
                else {
                    &lweb::send_site_admin_conf_page("Saved.");
                }
            }
            else {
                if ($lweb::cgi->param('phrase_context') eq 'all') {
                    &lweb::send_server_admin_conf_page('Save failed!', &lweb::html_bug_report);
                }
                elsif ($lweb::cgi->param('phrase_context') eq 'list') {
                    &lweb::send_list_admin_conf_page('Save failed!', &lweb::html_bug_report);
                }
                else {
                    &lweb::send_site_admin_conf_page('Save failed!', &lweb::html_bug_report);
                }
            }
            return;
        }
        else {
            if ($lweb::cgi->param('phrase_context') eq 'all') {
                &lweb::send_server_admin_conf_page('Unknown command!', &lweb::html_bug_report);
            }
            elsif ($lweb::cgi->param('phrase_context') eq 'list') {
                &lweb::send_list_admin_conf_page('Unknown command!', &lweb::html_bug_report);
            }
            else {
                &lweb::send_site_admin_conf_page('Unknown command!', &lweb::html_bug_report);
            }
        }

    }
}


sub site_peo1 {
    &lweb::RetrieveSiteLogo;

    # if people_context is 'all' then user came here from server menu, so show server global refused phrases
    my @peoples;
    if ($lweb::cgi->param('people_context') eq 'all') {
        @peoples = &lyris::PeopleAll("");
    }
    else {
        @peoples = &lyris::PeopleAll($lweb::cgi->param('site'));
    }

    &Out::new_page('Edit, create or delete a person');
    &Out::add(&lweb::html_top_site_admin('Edit, Create or Delete a Person'));

    &Out::add(&lweb::href_this_bookmark);
    &Out::add(&lweb::html_save_common_fields);
    $lweb::cgi->param('page', 'site_peo2');
    &Out::add($lweb::cgi->hidden(-name => 'page'));
    &Out::add($lweb::cgi->hidden(-name => 'people_context'));
    &Out::add('<table border="0"><tr><td>');

    if (@peoples > 0) {
        #&Out::add('<h3>Choose a command:</h3>');
        #&Out::add('<ul><b>Edit or delete an existing person:</b><br>');
        my $Size = 5;
        if (@peoples < 5) { $Size = @peoples };
        &Out::add($lweb::cgi->scrolling_list(-name => 'person', '-values' => \@peoples, '-size' => $Size));
        &Out::add('<p>');
        &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Edit Person'));
        &Out::add(' ');
        &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Create Person'));
        &Out::add(' ');
        &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Clone Person'));
        &Out::add('<p>');
        &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Delete Person'));
        &Out::add('<br><font size=-1>');
        &Out::add($lweb::cgi->checkbox(-name => 'confirmed', -label => '')."Are you sure? ");
        &Out::add('</font>');
        #&Out::add('</ul></td></tr><tr><td valign=top>');
        #&Out::add('<hr size=1>');
        #&Out::add('</td></tr><tr><td valign=top>');
    }
    else {
        &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Create Person'));
    }

    #&Out::add('<br><ul>');
    #&Out::add('</ul></td></tr><tr><td valign=top>');
    &Out::add('</td></tr>');
    &Out::add('</table>');
    &Out::add('</form>');
    #&Out::add($lweb::cgi->endform);
    if ($lweb::cgi->param('people_context') eq 'all') {
        &Out::add(&lweb::html_bottom_site_admin("ServerPeople"));
    }
    else {
        &Out::add(&lweb::html_bottom_site_admin("SitePeople"));
    }
    &Out::send;
}

sub site_peo2 {

    &lweb::RetrieveSiteLogo;

    if ((length($lweb::cgi->param('person')) < 1) && (($lweb::cgi->param('button') eq 'Delete Person') || ($lweb::cgi->param('button') eq 'Edit Person'))) {
        &lweb::send_site_admin_conf_page('You must first choose a person to act upon');
        return;
    }

    if ($lweb::cgi->param('button') eq 'Delete Person') {
        if (uc($lweb::cgi->param('person')) eq uc($lweb::cgi->param('login_name'))) {
            if ($lweb::cgi->param('people_context') eq 'all') {
                &lweb::send_server_admin_conf_page('Sorry, but you are not allowed to delete yourself.', 'You can only delete other people.  <p>This is to prevent administrators from accidentally<br>locking themselves out of their Lyris Server.<p>To delete "'.$lweb::cgi->param('person').'", you will need to log into the Server<br>Administrator menu with a different user name.');
            }
            else {
                &lweb::send_site_admin_conf_page('Sorry, but you are not allowed to delete yourself.', 'You can only delete other people.  <p>This is to prevent administrators from accidentally<br>locking themselves out of their Lyris Server.<p>To delete "'.$lweb::cgi->param('person').'", you will need to log into the Server<br>Administrator menu with a different user name.');
            }
            return;
        }

        if ($lweb::cgi->param('confirmed') ne 'on') {
            if ($lweb::cgi->param('people_context') eq 'all') {
                &lweb::send_server_admin_conf_page('Sorry, but you did not click the<br>"Are your sure?" check box.', "In order to delete a person, you must check the<br>\"Are your sure\" check box before pressing Delete.<p>This is a safety precaution to ensure that you<br>do not accidentally delete something important.<p>Please go back to the previous page and click the<br>\"Are you sure?\" check box if you are certain you<br>want to do delete this person.  Or, you can:");
            }
            else {
                &lweb::send_site_admin_conf_page('Sorry, but you did not click the<br>"Are your sure?" check box.', "In order to delete a person, you must check the<br>\"Are your sure\" check box before pressing Delete.<p>This is a safety precaution to ensure that you<br>do not accidentally delete something important.<p>Please go back to the previous page and click the<br>\"Are you sure?\" check box if you are certain you<br>want to do delete this person.  Or, you can:");
            }
            return;
        }


        my $delete_result;
        $delete_result = &lyris::PeopleDelete($lweb::cgi->param('person'));

        if ($delete_result eq '1') {
            if ($lweb::cgi->param('people_context') eq 'all') {
                &lweb::send_server_admin_conf_page('Deleted Person.');
            }
            else {
                &lweb::send_site_admin_conf_page('Deleted Person.');
            }
        }
        else {
            if ($lweb::cgi->param('people_context') eq 'all') {
                &lweb::send_server_admin_conf_page('Failed to delete Person.', &lweb::html_bug_report);
            }
            else {
                &lweb::send_site_admin_conf_page('Failed to delete Person.', &lweb::html_bug_report);
            }
        }
        return;
    }

    if ($lweb::cgi->param('button') eq 'Create Person') {
        $lweb::cgi->param('Name', '');
        &Out::new_page('Create New Person');
        &Out::add(&lweb::html_top_site_admin('Create a New Person'));
    }
    elsif (($lweb::cgi->param('button') eq 'Edit Person') || ($lweb::cgi->param('button') eq 'Clone Person')) {
        my %ThisAttribs = &lyris::PeopleAttribs($lweb::cgi->param('person'));
        $lweb::cgi->param('Name', $ThisAttribs{'Name'});
        $lweb::cgi->param('EmailAddr', $ThisAttribs{'EmailAddr'});
        $lweb::cgi->param('TelNum', $ThisAttribs{'TelNum'});
        $lweb::cgi->param('FaxNum', $ThisAttribs{'FaxNum'});
        $lweb::cgi->param('PostAddr', $ThisAttribs{'PostAddr'});
        #$lweb::cgi->param('Language', split(/\|/, $ThisAttribs{'Language'}));
        $lweb::cgi->param('Comment', $ThisAttribs{'Comment'});
        $lweb::cgi->param('WhatSites', split(/\|/, $ThisAttribs{'WhatSites'}));
        $lweb::cgi->param('SiteAdmin', $ThisAttribs{'SiteAdmin'});
        $lweb::cgi->param('ServerAdm', $ThisAttribs{'ServerAdm'});
        $lweb::cgi->param('Password', $ThisAttribs{'Password'});

        if ($lweb::cgi->param('button') eq 'Clone Person') {
            &Out::new_page('Clone Person - '.$lweb::cgi->param('Person'));
            &Out::add(&lweb::html_top_site_admin('Clone Person: "'.$lweb::cgi->param('person').'"'));
        }
        else {
            &Out::new_page('Edit Person - '.$lweb::cgi->param('Person'));
            &Out::add(&lweb::html_top_site_admin('Edit Person: "'.$lweb::cgi->param('person').'"'));
        }
    }
    else {
        if ($lweb::cgi->param('people_context') eq 'all') {
            &lweb::send_server_admin_conf_page('Unknown context!', &lweb::html_bug_report);
        }
        else {
            &lweb::send_site_admin_conf_page('Unknown context!', &lweb::html_bug_report);
        }
        return;
    }

    &Out::add(&lweb::href_this_bookmark);
    &Out::add(&lweb::TopOfGenericForm);

    my @yes_no = ('F', 'T');
    my %yes_no_index = ('F' => 'No', 'T' => 'Yes');
    my @sites=&lyris::SiteAll;
    #my %LanguageLabels = &lyris::CountryLangListEngNat;
    #my @Languages = &lweb::ConvertAssoc2VSortArray(%LanguageLabels);

    &Out::add(&lweb::FormGroup('Basic Settings'));
    if ($lweb::cgi->param('button') eq 'Create Person') {
        $lweb::cgi->param('person_state', 'create');
        &Out::add(&lweb::FormItem('Name', 'Unique name of the person', $lweb::cgi->textfield(-name => 'Name', -size => 40, -maxlength => 250), 1));
    }
    elsif ($lweb::cgi->param('button') eq 'Clone Person') {
        $lweb::cgi->param('person_state', 'create');
        $lweb::cgi->param('Name', "Clone of ".$lweb::cgi->param('Name'));
        &Out::add(&lweb::FormItem('Name', 'Unique name of the person', $lweb::cgi->textfield(-name => 'Name', -size => 40, -maxlength => 250), 1));
    }
    else {
        $lweb::cgi->param('person_state', 'edit');
        &Out::add($lweb::cgi->hidden(-name => 'Name'));
    }


    &Out::add(&lweb::FormItem('Site Admin', 'Is this person a site administrator?', $lweb::cgi->popup_menu(-name => 'SiteAdmin', -default => 'F', '-values' => \@yes_no, -labels => \%yes_no_index)));
    if ($lweb::cgi->param('people_context') eq 'all') {
        &Out::add(&lweb::FormItem('What Sites', 'Name of site(s) this person belongs to (for site admin only)', $lweb::cgi->scrolling_list(-name => 'WhatSites', '-values' => \@sites, -default => $lweb::cgi->param('site'), '-size' => 5, , 'multiple' => 'true')));
        &Out::add(&lweb::FormItem('Server Admin', 'Is this person a server admin?', $lweb::cgi->popup_menu(-name => 'ServerAdm', -default => 'F', '-values' => \@yes_no, -labels => \%yes_no_index)));
    }
    else {
        $lweb::cgi->param('WhatSites', $lweb::cgi->param('site'));
        &Out::add($lweb::cgi->hidden(-name => 'WhatSites'));
    }
    &Out::add(&lweb::FormItem('Password', 'Password for this person (only needed if admin)', $lweb::cgi->password_field(-name => 'Password', -size => 40, -maxlength => 80)));
    &Out::add(&lweb::FormItem('Email', 'Person\'s email address', $lweb::cgi->textfield(-name => 'EmailAddr', -size => 40, -maxlength => 250)));

    &Out::add(&lweb::FormGroup('Informational'));
    &Out::add(&lweb::FormItem('Telephone', 'Person\'s telephone number', $lweb::cgi->textfield(-name => 'TelNum', -size => 40, -maxlength => 250)));
    &Out::add(&lweb::FormItem('Fax', 'Person\'s fax number', $lweb::cgi->textfield(-name => 'FaxNum', -size => 40, -maxlength => 250)));
    &Out::add(&lweb::FormItem('Address', 'Person\'s postal address', $lweb::cgi->textarea(-name => 'PostAddr', -columns => 60, -rows => 3)));
    &Out::add(&lweb::FormItem('Comment', 'Comments about this person', $lweb::cgi->textarea(-name => 'Comment', -columns => 60, -rows => 3)));
    #&Out::add(&lweb::FormItem('Languages', 'Languages this person can communicate in', $lweb::cgi->scrolling_list(-name => 'Language', -default => 'English', '-values' => \@Languages, -labels => \%LanguageLabels, 'multiple' => 'true')));
    #&Out::add(&lweb::FormItem('Address', 'Person\'s postal address', $lweb::cgi->textarea(-name => 'PostAddr', -columns => 60, -rows => 5, 'wrap' => 'VIRTUAL')));
    #&Out::add(&lweb::FormItem('Comment', 'Comments about this person', $lweb::cgi->textarea(-name => 'Comment', -columns => 60, -rows => 5, 'wrap' => 'VIRTUAL')));

    &Out::add('<tr><td colspan=2><br>');
    $lweb::cgi->param('page', 'site_peo3');
    &Out::add(&lweb::html_save_common_fields);
    &Out::add($lweb::cgi->hidden(-name => 'page'));
    &Out::add($lweb::cgi->hidden(-name => 'person_state'));
    &Out::add($lweb::cgi->hidden(-name => 'people_context'));
    &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Save').' '.$lweb::cgi->reset.' '.$lweb::cgi->submit(-name => 'button', -value => 'Do not save'));
    &Out::add('</td></tr>');
    &Out::add('</table>');
    &Out::add('</form>');
    #&Out::add($lweb::cgi->endform);

    &Out::add(&lweb::html_bottom_site_admin("CreatePerson"));
    &Out::send;
}


sub site_log1 {

    if ($lweb::cgi->param('button') eq 'Go to list admin menu') {
        &list_admin2;
        return;
    }

    if ($lweb::cgi->param('button') eq 'Delete') {
        my $del_min = $lweb::cgi->param('del_min') + 0;
        my $del_max = $lweb::cgi->param('del_max') + 0;
        if (($del_min == 0) || ($del_max == 0)) {
            &lweb::send_server_admin_conf_page("Sorry, you must specify a start and<br>an end log ID to delete from.", "Please go back to the previous page and correct this<br>or press the button below to return to server admin.");
        }
        else {
            $result=&lyris::LogDeleteRange($del_min, $del_max);
            &lweb::send_server_admin_conf_page("Selected log items were deleted.");
        }
        return;
    }

    &lweb::RetrieveSiteLogo;


    if ($lweb::cgi->param('DisplayAtOnce') < 1) {
        $lweb::cgi->param('DisplayAtOnce', 10);
    }

    my $log_min;
    my $log_max;

    ($absolute_log_min, $absolute_log_max) = &lyris::LogMinMax;
    if (($lweb::cgi->param('log_min') < 1) || ($lweb::cgi->param('log_max') < 1)) {
        # if this is the first time going to the log page, show the most recent 50 log entries
        $log_min = $absolute_log_min;
        $log_max = $absolute_log_max;

        if (($log_max - $log_min) > $lweb::cgi->param('DisplayAtOnce')) {
            $log_min = $log_max - $lweb::cgi->param('DisplayAtOnce');
        }
    }
    else {
        if ($lweb::cgi->param('button') eq 'Previous Page') {
            $log_max = $lweb::cgi->param('log_max') - $lweb::cgi->param('DisplayAtOnce');
            $log_min = $log_max - $lweb::cgi->param('DisplayAtOnce');
        }
        elsif ($lweb::cgi->param('button') eq 'Next Page') {
            $log_max = $lweb::cgi->param('log_max') + $lweb::cgi->param('DisplayAtOnce');
            $log_min = $log_max - $lweb::cgi->param('DisplayAtOnce');
        }
        else {
            $log_max = $lweb::cgi->param('log_max');
            $log_min = $log_max - $lweb::cgi->param('DisplayAtOnce');
        }
    }

    if ($log_min < $absolute_log_min) {
        $log_min = $absolute_log_min;
        $log_max = $log_min + $lweb::cgi->param('DisplayAtOnce');
    }

    if ($log_max > $absolute_log_max) {
        $log_max = $absolute_log_max;
        $log_min = $log_max - $lweb::cgi->param('DisplayAtOnce');
    }

    if ($log_min < $absolute_log_min) {
        $log_min = $absolute_log_min;
    }

    %logs=&lyris::LogAllRangeText($log_min, $log_max);

    foreach $key(keys %logs) {
        $logs{$key} = "$key - $logs{$key}";
    }
    @log_keys = reverse sort numerically keys(%logs);

    &Out::new_page('View log');
    &Out::add(&lweb::html_top_site_admin('View Log'));

    &Out::add(&lweb::href_this_bookmark);
    &Out::add(&lweb::html_save_common_fields);
    $lweb::cgi->param('page', 'Log');
    &Out::add($lweb::cgi->hidden(-name => 'page'));
    &Out::add('<table border="0"><tr><td>');

    &Out::add('<h3>Log Entries:</h3>');
    &Out::add($lweb::cgi->scrolling_list(-name => 'LogID', '-values' => \@log_keys, -labels => \%logs, '-size' => (10)));
    &Out::add('<p>');
    &Out::add($lweb::cgi->submit(-name => 'button', -value => 'View Log Entry'));
    &Out::add('<p>');
    &Out::add('<hr size=1>');
    &Out::add('</td></tr><tr><td valign=top>');
    &Out::add('<b>Currently displaying log entries ' . $log_min . " - " . $log_max . "</b><br>");
    &Out::add('Log entries are available from ' . $absolute_log_min . " - " . $absolute_log_max . "<p>");

    $lweb::cgi->param('log_min', $log_min);
    $lweb::cgi->param('log_max', $log_max);
    &Out::add($lweb::cgi->hidden('log_min'));
    &Out::add($lweb::cgi->hidden('log_max'));
    &Out::add($lweb::cgi->hidden('log_context'));
    &Out::add($lweb::cgi->hidden('list_context'));
    &Out::add($lweb::cgi->hidden('list'));

    if ($log_min > $absolute_log_min) {
        &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Previous Page'));
        &Out::add('<br>');
    }
    if ($log_max < $absolute_log_max) {
        &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Next Page'));
        &Out::add('<br>');
    }

    &Out::add('<hr size=1>');
    @display_keys = (5, 10, 20, 30, 40, 50, 75, 100, 200, 300, 400, 500, 700, 1000, 2000);
    &Out::add(" # of log entries to display at once: ");
    &Out::add($lweb::cgi->popup_menu(-name => 'DisplayAtOnce', '-values' => \@display_keys));
    &Out::add("<br>");
    &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Show'));
    &Out::add('</form>');

    &Out::add('<hr size=1>');
    &Out::add(&lweb::href_this_bookmark);
    &Out::add(&lweb::html_save_common_fields);
    $lweb::cgi->param('del_min', $log_min);
    $lweb::cgi->param('del_max', $log_max);
    $lweb::cgi->param('page', 'Log');
    &Out::add($lweb::cgi->hidden('page'));
    &Out::add("Delete log entries from: ".$lweb::cgi->textfield(-name => 'del_min', -size => 5, -maxlength => 15));
    &Out::add(" to: ".$lweb::cgi->textfield(-name => 'del_max', -size => 5, -maxlength => 15));
    &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Delete'));
    &Out::add('</form>');

    &Out::add('</td></tr><tr><td valign=top>');

    &Out::add('</td></tr>');
    &Out::add('</table>');
    #&Out::add($lweb::cgi->endform);
    # Jan: should listadmin help page be different than server admin log help page
    &Out::add(&lweb::html_bottom_site_admin("ServerAdminLog"));
    #&Out::add(&lweb::html_bottom_site_admin("SiteAdminLog"));
    &Out::send;
}

sub site_log2 {

    &lweb::RetrieveSiteLogo;

    if (length($lweb::cgi->param('LogID')) < 1) {
        if ($lweb::cgi->param('list_context') eq 'list_admin') {
            &lweb::send_list_admin_conf_page('You must first choose a log entry to view');
        }
        else {
            &lweb::send_site_admin_conf_page('You must first choose a log entry to view');
        }
        return;
    }

    my %ThisAttribs = &lyris::LogAttribs($lweb::cgi->param('LogID'));
    $lweb::cgi->param('Created', $ThisAttribs{'Created'});
    $lweb::cgi->param('Source', $ThisAttribs{'Source'});
    $lweb::cgi->param('UserName', $ThisAttribs{'UserName'});
    $lweb::cgi->param('Referer', $ThisAttribs{'Referer'});
    $lweb::cgi->param('Title', $ThisAttribs{'Title'});
    $lweb::cgi->param('Site', $ThisAttribs{'Site'});
    $lweb::cgi->param('List', $ThisAttribs{'List'});
    $lweb::cgi->param('Body', $ThisAttribs{'Body'});

    &Out::new_page('View Log Entry '.$lweb::cgi->param('LogID'));
    &Out::add(&lweb::html_top_site_admin('View Log Entry "'.$lweb::cgi->param('LogID').'"'));

    &Out::add(&lweb::href_this_bookmark);
    &Out::add(&lweb::TopOfGenericForm);

    &Out::add(&lweb::FormItem('Created', 'Date log entry was created', $lweb::cgi->param('Created')));
    &Out::add(&lweb::FormItem('Source', 'Source module that is logging this', $lweb::cgi->param('Source')));
    &Out::add(&lweb::FormItem('User Name', 'Person who caused this log entry', $lweb::cgi->param('UserName')));
    &Out::add(&lweb::FormItem('Referer', 'Name of the object this log entry is referring to', $lweb::cgi->param('Referer')));
    &Out::add(&lweb::FormItem('Title', 'English title of this log entry description (refers to documents table)', $lweb::cgi->param('Title')));
    &Out::add(&lweb::FormItem('Site', 'Name of site this log entry is for', $lweb::cgi->param('Site')));
    &Out::add(&lweb::FormItem('List', 'Name of list this log entry is for', $lweb::cgi->param('List')));
    &Out::add(&lweb::FormItem('Body', 'Body text of this log entry', "<pre>".$lweb::cgi->param('Body')."</pre>"));
    &Out::add('<tr><td colspan=2><br>');

    $lweb::cgi->param('page', 'Log');
    &Out::add($lweb::cgi->hidden('page'));
    &Out::add(&lweb::html_save_common_fields);
    &Out::add($lweb::cgi->hidden('log_min'));
    &Out::add($lweb::cgi->hidden('log_max'));
    &Out::add($lweb::cgi->hidden('log_context'));
    &Out::add($lweb::cgi->hidden('DisplayAtOnce'));
    &Out::add($lweb::cgi->hidden('LogID'));
    &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Go Back to View Log'));
    &Out::add('');
    &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Go to list admin menu'));
    &Out::add('</td></tr>');
    &Out::add('</table>');
    &Out::add('</form>');
    #&Out::add($lweb::cgi->endform);

    &Out::add(&lweb::html_bottom_site_admin(""));
    &Out::send;
}

sub site_memcount_by_date() {
    &site_memcount(1);
}
       
sub site_memcount {
    my $by_date = $_[0];
    &lweb::RetrieveSiteLogo;
    my $count, $data, $members, $date;

    my $this_list = $lweb::cgi->param('list');
    my $data;
    if ($by_date == 1) {
        $data .= "<b>Summary of the number of new subscribers to '$this_list' per day:</b><br>$data<br>";
        my %count_by_date = &lyris::MemberCountBySubDate($this_list);
        for $each_date(reverse sort keys(%count_by_date)) {
            $date = &lweb::ReformatDate2000($each_date);
            $members = $count_by_date{$each_date};
            $count += $members;
            $data .= "$date: $members<br>\n";
        }
    }
    else {
        $count = &lyris::MemberCount($this_list);
    }
    
    &Out::new_page("Member Count: ".$this_list);
    &Out::add(&lweb::html_top_list_admin("Member Count: ".$this_list));
    
    &Out::add('<table border="0"><tr><td>');
    &Out::add("<h3><b>".($count+0)."</b> members are currently subscribed to '$this_list'.</h3>");
    &Out::add("$data");
    &Out::add(&lweb::FormToGoSomeplace("Go back to Members page", 'Members', ''));
    &Out::add(&lweb::FormToGoSomeplace("Go to list admin menu", 'list_admin2', ''));
    
    &Out::add('</td></tr></table>');
    
    &Out::add(&lweb::html_bottom_list_admin(""));
    &Out::send;

}

sub site_mem1 {
    &lweb::RetrieveSiteLogo;

    # if people_context is 'all' then user came here from server menu, so show server global refused phrases
    my %members_index;
    my @members;
    my %Members;
    my @member_values;
    my $display_at_once = $lweb::cgi->param('DisplayAtOnce');
    my $current_starting_point = $lweb::cgi->param('CurrentStartingPoint');
    #if (length($current_starting_point) < 1) {
    #    $current_starting_point = "0";
    #}

    my $this_list = $lweb::cgi->param('list');
    if ($lweb::cgi->param('button') eq 'Jump backward') {
        $current_starting_point = $current_starting_point - $lweb::cgi->param('jump_number');
    }
    elsif ($lweb::cgi->param('button') eq 'Jump forward') {
        $current_starting_point = $current_starting_point + $lweb::cgi->param('jump_number');
    }
    elsif ($lweb::cgi->param('button') eq 'Go to') {
        $jump_mail_address = $lweb::cgi->param('email_jump');
        $jump_mail_letter = $lweb::cgi->param('alpha_jump');
        if (length($jump_mail_address) > 0) {
            $jump_to = $jump_mail_address;
        }
        else {
            $jump_to = $jump_mail_letter;
        }

        $current_starting_point = &lyris::MemberGetNumber($this_list, $jump_to);
    }

    if ($current_starting_point < 1) {
        $current_starting_point = 0;
    }

    $lweb::cgi->param('CurrentStartingPoint', $current_starting_point);

    if ($display_at_once < 1) {
        $display_at_once = 200;
        $lweb::cgi->param('DisplayAtOnce', $display_at_once)
    }

    my $member_select = $lweb::cgi->param('member_select');
    
    if ((length($member_select) == 0) || ($member_select eq 'all')) {
        %members_index = &lyris::MemberSomeFromListText($this_list, $display_at_once, $current_starting_point);
    }
    else {
        if ( ($member_select eq 'normal') || ($member_select eq 'held') || ($member_select eq 'confirm') || ($member_select eq 'private') || ($member_select eq 'expired')) {
            %members_index = &lyris::MemberSomeFromListStat($this_list, $member_select, $display_at_once, $current_starting_point);
        }
        elsif ( ($member_select eq 'mail') || ($member_select eq 'digest') || ($member_select eq 'index') || ($member_select eq 'nomail') ) {
            %members_index = &lyris::MemberSomeFromListSubtype($this_list, $member_select, $display_at_once, $current_starting_point);
        }
        elsif ($member_select eq 'admins') {
            %members_index = &lyris::MemberWhoAdminText($this_list);
        }
        else {
            &lweb::send_list_admin_conf_page('Unknown member selection type.');
            return;
        }
        
    }
    
    foreach $EachID (keys(%members_index)) {
        $This_line = $members_index{$EachID};
        $This_line =~ /e\[(.*)\]e n\[(.*)\]n d\[(.*)\]d/;

        $Email = $1;
        $Name = $2;
        $Date = $3;
        push(@member_values, lc($Email));

        @domain_parts = split(/\@/, $Email);
        $domain_parts_number = @domain_parts;
        @root_parts = split(/\./, $domain_parts[$domain_parts_number-1]);
        @name_parts = split(/ /, $Name);

        if ($EachID > 0) {
            if (($lweb::cgi->param('sort_select') eq 'by_email') || ($lweb::cgi->param('sort_select') eq '')) {
                $Members{$EachID} = "<$Email> $Name";
            }
            elsif ($lweb::cgi->param('sort_select') eq 'by_date') {
                $Members{$EachID} = "[".&lweb::ReformatEuroDate($Date)."] <$Email> $Name";
            }
            elsif ($lweb::cgi->param('sort_select') eq 'by_first_name') {
                if (length($name_parts[0]) == 0) {
                    $Members{$EachID} = "(no name) <$Email> $Name";
                }
                else {
                    $Members{$EachID} = "(".lc($name_parts[0]).") <$Email> $Name";
                }
            }
            elsif ($lweb::cgi->param('sort_select') eq 'by_last_name') {
                $length_parts = @name_parts;
                if (length($name_parts[$length_parts - 1]) == 0) {
                    $Members{$EachID} = "(no name) <$Email> $Name";
                }
                else {
                    $Members{$EachID} = "(".lc($name_parts[$length_parts - 1]).") <$Email> $Name";
                }
            }
            elsif ($lweb::cgi->param('sort_select') eq 'by_hostname') {
                $length_parts = @domain_parts;
                $Members{$EachID} = "(".lc($domain_parts[$length_parts - 1]).") <$Email> $Name";
            }
            elsif ($lweb::cgi->param('sort_select') eq 'by_domain') {
                $length_parts = @root_parts;
                $Members{$EachID} = "(".lc($root_parts[$length_parts - 2]).".".lc($root_parts[$length_parts - 1]).") <$Email> $Name";
            }
            elsif ($lweb::cgi->param('sort_select') eq 'by_root') {
                $length_parts = @root_parts;
                $Members{$EachID} = "(".lc($root_parts[$length_parts - 1]).") <$Email> $Name";
            }

            # if the line is too long, chop it off
            if (length($Members{$EachID}) > 70) {
                $Members{$EachID} = substr($Members{$EachID},0,67)."...";
            }
    
        }
    }

    @member_values = sort(@member_values);
    #&lyris::DisplayArray(@member_values);
    $number_of_member_values = @member_values;
    $First_member = $member_values[0];
    $Last_member = $member_values[$number_of_member_values - 1];


    if ($lweb::cgi->param('sort_select') eq 'by_date') {
        @members = reverse &lweb::ConvertAssoc2VSortArray(%Members);
        #@members = reverse sort numerically keys (%Members);
    }
    else {
        @members = &lweb::ConvertAssoc2VSortArray(%Members);
    }
    
    %members_index = %Members;

    $member_count = @members;
    &Out::new_page('Edit, create or delete members');
    &Out::add(&lweb::html_top_list_admin('Members: '.$lweb::cgi->param('list')));

    #&Out::add(&lweb::html_top_list_admin('List Admin: '.$lweb::cgi->param('list')));

    &Out::add('<table border="0"><tr><td>');

    &Out::add(&lweb::href_this_bookmark);
    &Out::add(&lweb::html_save_common_fields);

    my @subtype = ('mail', 'digest', 'index', 'nomail');

    my @member_select = ('all', 'normal', 'held', 'confirm', 'private', 'expired', 'mail', 'digest', 'index', 'nomail', 'admins');
    my %member_select_index = ('all' => 'all members', 'normal' => 'normal (active) members only', 'confirm' => 'confirm: awaiting user confirmation', 'private' => 'private: awaiting admin approval', 'expired' => 'expired: subscription expired', 'held' => 'held: bad email address', 'digest' => 'digest: receives daily "digest"', 'index' => 'index: receives daily "index"', 'nomail' => 'nomail: receives no mail', 'mail' => 'mail: receives messages immediately', 'admins' => 'List administrators');

    my @sort_select = ('by_email', 'by_domain', 'by_hostname', 'by_root', 'by_date', 'by_first_name', 'by_last_name');
    my %sort_select_index = ('by_email' => 'by email', 'by_hostname' => 'by host name', 'by_domain' => 'by domain', 'by_root' => 'by root name', 'by_date' => 'by join date', 'by_first_name' => 'by first name', 'by_last_name' => 'by last name');

    &Out::add($lweb::cgi->popup_menu(-name => 'member_select', '-values' => \@member_select, '-labels' => \%member_select_index));

    #&Out::add('<hr size=1>');
    @display_keys = (10, 20, 30, 50, 100, 200, 300, 400, 500, 700, 1000, 2000, 3000, 4000, 5000);
    #foreach $item (@display_keys) {
    #   $display_key_labels{$item} = "Display $item members at once";
    #}
    
    &Out::add($lweb::cgi->popup_menu(-name => 'sort_select', '-values' => \@sort_select, '-labels' => \%sort_select_index));
    &Out::add($lweb::cgi->popup_menu(-name => 'DisplayAtOnce', '-values' => \@display_keys, '-labels' => \%display_key_labels));
    &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Show'));
    #&Out::add("Display ");
    #&Out::add('<br>');
    #&Out::add(" members at once. ");
    $lweb::cgi->param('list_context', 'list_admin');
    &Out::add($lweb::cgi->hidden(-name => 'list_context'));
    &Out::add($lweb::cgi->hidden(-name => 'CurrentStartingPoint'));
    $lweb::cgi->param('page', 'Members');
    &Out::add($lweb::cgi->hidden(-name => 'page'));
    

    &Out::add('<br>');
    @jump_keys = (10, 20, 30, 50, 100, 200, 300, 400, 500, 700, 1000, 2000, 3000, 4000, 5000, 10000, 20000, 50000, 100000, 200000, 300000, 500000);

    $display_jump_buttons = 0;
    if (($member_count >= $display_at_once) || ($current_starting_point > 0)) {
        $display_jump_buttons = 1;
    }

    if ($display_jump_buttons == 1) {
        #&Out::add("<BR>\n");
        @alpha_jump_keys = ('', 'A', 'B', 'C', 'D', 'E', 'F', 'G', 'H', 'I', 'J', 'K', 'L', 'M', 'N', 'O', 'P', 'Q', 'R', 'S', 'T', 'U', 'V', 'W', 'X', 'Y', 'Z');
        &Out::add("Email address: ");
        $lweb::cgi->param('email_jump', '');
        &Out::add($lweb::cgi->textfield(-name => 'email_jump', -size => 24, -maxlength => 200));
        &Out::add(" or alphabetical: ");
        &Out::add($lweb::cgi->popup_menu(-name => 'alpha_jump', '-values' => \@alpha_jump_keys));
        &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Go to'));
        &Out::add('<br>');
    }

    if ($current_starting_point > 0) {
        &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Jump backward'));
    }

    if (($member_count >= $display_at_once) || ($current_starting_point > 0)) {
        $lweb::cgi->param('jump_number', $lweb::cgi->param('DisplayAtOnce'));
        &Out::add($lweb::cgi->popup_menu(-name => 'jump_number', '-values' => \@jump_keys));
        #$display_jump_buttons = 1;
    }

    if ($member_count >= $display_at_once) {
        &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Jump forward'));
    }

    &Out::add('</form>');


    &Out::add(&lweb::href_this_bookmark);
    &Out::add(&lweb::html_save_common_fields);
    $lweb::cgi->param('page', 'site_mem2');
    &Out::add($lweb::cgi->hidden(-name => 'page'));

    if ($member_count > 0) {
        my $Size = 15;
        if (@members < 15) { $Size = @members };
        &Out::add($lweb::cgi->scrolling_list(-name => 'member', '-values' => \@members, -labels => \%members_index, '-size' => $Size, 'multiple' => 'true'));
        &Out::add('</td></tr><p><tr><td>');
        &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Edit Member'));
        &Out::add('</td></tr><p><tr><td>');
        #&Out::add('<p>');
        &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Create One Member'));
        &Out::add(' ');
        &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Create Many Members'));
        &Out::add('</td></tr><p><tr><td>');

        &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Clone Member'));
        &Out::add(' ');
        &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Clone Member to Many'));
        &Out::add('</td></tr><p><tr><td>');
        #&Out::add('<br>');
        #&Out::add('<p>');
        &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Delete Member'));
        &Out::add('<br><font size=-1>');
        &Out::add($lweb::cgi->checkbox(-name => 'confirmed', -label => '')."Are you sure? ");
        &Out::add('</font>');
        &Out::add('<p>');


    }
    else {
        &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Create One Member'));
        &Out::add(' ');
        &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Create Many Members'));
    }


    if ($member_count > 0) {
        if (($member_count < $display_at_once) && ($current_starting_point == 0)) {
            if (($member_select eq 'all') || ($member_select eq '')) {
                &Out::add('<p>This mailing list currently has '.$member_count.' members.');
            }
            else {
                &Out::add('<p>This mailing list currently has '.$member_count.' members of type "'.$member_select.'"');
            }
        }
        else {
            &Out::add('<p>Currently displaying members '.($current_starting_point+1)." (<i>$First_member</i>)<br>\nto ".($current_starting_point + $member_count)." (<i>$Last_member</i>).");
            #&Out::add("<br>Displaying from \"$First_member\" to \"$Last_member\"");
        }

        &Out::add('<p>');
        &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Delete All Members'));
        &Out::add('<br><font size=-1>');
        &Out::add($lweb::cgi->checkbox(-name => 'confirmed_all', -label => '')."This will delete ALL members! Are you sure? ");
        &Out::add('</font>');

    }
    &Out::add('</form>');

    &Out::add(&lweb::FormToGoSomeplace("Obtain Member Count", 'site_memcount', ''));
    &Out::add(&lweb::FormToGoSomeplace("Obtain Member Count by Date", 'site_memcountd', ''));
    &Out::add(&lweb::FormToGoSomeplace("Go to list admin menu", 'list_admin2', ''));

    &Out::add('</td></tr>');
    &Out::add('</table>');
    &Out::add(&lweb::html_bottom_site_admin("Members"));
    &Out::send;
}

sub site_mem2 {

    &lweb::RetrieveSiteLogo;

    if ((length($lweb::cgi->param('member')) < 1) && (($lweb::cgi->param('button') eq 'Clone Member') || ($lweb::cgi->param('button') eq 'Clone Member to Many') || ($lweb::cgi->param('button') eq 'Delete Member') || ($lweb::cgi->param('button') eq 'Edit Member'))) {
        &lweb::send_list_admin_conf_page('You must first choose a member to act upon');
        return;
    }

    if ($lweb::cgi->param('button') eq 'Delete Member') {

        if ($lweb::cgi->param('confirmed') ne 'on') {
            &lweb::send_list_admin_conf_page('Sorry, but you did not click the<br>"Are your sure?" check box.', "In order to delete a member, you must check the<br>\"Are your sure\" check box before pressing Delete.<p>This is a safety precaution to ensure that you<br>do not accidentally delete something important.<p>Please go back to the previous page and click the<br>\"Are you sure?\" check box if you are certain you<br>want to do delete this member.  Or, you can:");
            return;
        }

        my $delete_result;

        my $TotalDeleted = "";
        my $TotalFailed = "";
        my $MemberID;
        my @MemberIDs = $lweb::cgi->param('member');
        foreach $MemberID(@MemberIDs) {
            $delete_result = &lyris::MemberDelete($MemberID);
            if ($delete_result eq '1') {
                $TotalDeleted++;
            }
            else {
                $TotalFailed++;
            }
        }

        if ($TotalFailed> 0) {
            &lweb::send_list_admin_conf_page('Deleted '.$TotalDeleted.'<br>Failed to delete '.$TotalFailed, &lweb::html_bug_report);
        }
        else {
            &lweb::send_list_admin_conf_page('Deleted '.$TotalDeleted.' member(s).', &lweb::FormToGoSomeplace("Back to Members page", 'Members', ''));
        } 
        return;
    }

    if ($lweb::cgi->param('button') eq 'Delete All Members') {

        if ($lweb::cgi->param('confirmed_all') ne 'on') {
            &lweb::send_list_admin_conf_page('Sorry, but you did not click the<br>"Are your sure?" check box.', "In order to <b>delete all members</b>, you must check the<br>\"Are your sure\" check box before pressing Delete.<p>This is a safety precaution to ensure that you<br>do not accidentally delete something important.<p>Please go back to the previous page and click the<br>\"Are you sure?\" check box if you are certain you<br>want to do delete this member.  Or, you can:");
            return;
        }

        my $TotalDeleted;
        my $delete_list_name = $lweb::cgi->param('list');

        $TotalDeleted = &lyris::MemberDelAllList($delete_list_name);

        &lweb::send_list_admin_conf_page('Deleted '.$TotalDeleted.' members.', &lweb::FormToGoSomeplace("Back to Members page", 'Members', ''));
        return;
    }

    my $EditMultiple = 0;
    my $MemberCount = 0;
    my $DefaultApprovals = 3;

    my %LAttribs;
    if ($lweb::cgi->param('button') eq 'Create One Member') {
        $lweb::cgi->param('Name', '');
        &Out::new_page('Create New Member');
        &Out::add(&lweb::html_top_site_admin('Create New Member'));
        $lweb::cgi->param('List', $lweb::cgi->param('list'));

        %LAttribs = &lyris::ListAttribs ( $lweb::cgi->param('list') );
        $DefaultApprovals = $LAttribs{"ApproveNum"};

    }
    elsif ($lweb::cgi->param('button') eq 'Create Many Members') {
        $lweb::cgi->param('Name', '');
        &Out::new_page('Create Many New Members');
        &Out::add(&lweb::html_top_site_admin('Create Many New Members'));
        &Out::add("<b>A separate member will be created for each email address,<br>and each member will have the settings you specify here.</b><br>");
        $lweb::cgi->param('List', $lweb::cgi->param('list'));

        %LAttribs = &lyris::ListAttribs ( $lweb::cgi->param('list') );
        $DefaultApprovals = $LAttribs{"ApproveNum"};

    }
    elsif (($lweb::cgi->param('button') eq 'Edit Member') || ($lweb::cgi->param('button') eq 'Clone Member') || ($lweb::cgi->param('button') eq 'Clone Member to Many')) {
        my @MemberIDs = $lweb::cgi->param('member');
        $MemberCount = @MemberIDs;
        if (($lweb::cgi->param('button') eq 'Edit Member') && ($MemberCount > 1)) {
            &Out::new_page('Edit Multiple Members - '.$MemberCount.' members selected');
            &Out::add(&lweb::html_top_site_admin('Edit Multiple Members - '.$MemberCount.' members selected'));
            &Out::add('<b>Any changes you make will be applied to the '.$MemberCount.' selected members.</b>');
            $EditMultiple = 1;

            $lweb::cgi->param('MemberIDs', join(",",@MemberIDs));
            $lweb::cgi->param('multiedit', '1');
        }
        else {
            my $MemberID = $lweb::cgi->param('member');
            $lweb::cgi->param('member', $MemberID);
            my %ThisAttribs = &lyris::MemberAttribs($lweb::cgi->param('member'));
            $lweb::cgi->param('MemberID', $ThisAttribs{'MemberID'});
            $lweb::cgi->param('FullName', $ThisAttribs{'FullName'});
            $lweb::cgi->param('EmailAddr', $ThisAttribs{'EmailAddr'});
            $lweb::cgi->param('Password', $ThisAttribs{'Password'});
            $lweb::cgi->param('List', $ThisAttribs{'List'});
            $lweb::cgi->param('MemberType', $ThisAttribs{'MemberType'});
            $lweb::cgi->param('SubType', $ThisAttribs{'SubType'});
            $lweb::cgi->param('DateJoined', $ThisAttribs{'DateJoined'});
            $lweb::cgi->param('ExpireDate', &lweb::ReformatDate($ThisAttribs{'ExpireDate'}));
            $lweb::cgi->param('NumAppNeed', $ThisAttribs{'NumAppNeed'});
            $lweb::cgi->param('MessInterv', $ThisAttribs{'MessInterv'});
            $lweb::cgi->param('NotifyDetl', $ThisAttribs{'NotifyDetl'});
            $lweb::cgi->param('NotifyDely', $ThisAttribs{'NotifyDely'});
            $lweb::cgi->param('NotifyAdd', $ThisAttribs{'NotifyAdd'});
            $lweb::cgi->param('NotifyDel', $ThisAttribs{'NotifyDel'});
            $lweb::cgi->param('NotifyChan', $ThisAttribs{'NotifyChan'});
            $lweb::cgi->param('NotifyErr', $ThisAttribs{'NotifyErr'});
            $lweb::cgi->param('NotifySubm', $ThisAttribs{'NotifySubm'});
            $lweb::cgi->param('ChangeSets', $ThisAttribs{'ChangeSets'});
            $lweb::cgi->param('CanDelUser', $ThisAttribs{'CanDelUser'});
            $lweb::cgi->param('CanAppPend', $ThisAttribs{'CanAppPend'});
            $lweb::cgi->param('RcvAdmMail', $ThisAttribs{'RcvAdmMail'});
            $lweb::cgi->param('NoRepro', $ThisAttribs{'NoRepro'});
            $lweb::cgi->param('ReceiveAck', $ThisAttribs{'ReceiveAck'});
            $lweb::cgi->param('AppNeeded', $ThisAttribs{'AppNeeded'});
            $lweb::cgi->param('IsListAdm', $ThisAttribs{'IsListAdm'});
            $lweb::cgi->param('CleanAuto', $ThisAttribs{'CleanAuto'});
            $lweb::cgi->param('SubTopics', $ThisAttribs{'SubTopics'});
            $lweb::cgi->param('UserID', $ThisAttribs{'UserID'});
            $lweb::cgi->param('Comment', $ThisAttribs{'Comment'});
            $lweb::cgi->param('Additional', $ThisAttribs{'Additional'});


            if ($lweb::cgi->param('button') eq 'Clone Member') {
                &Out::new_page('Clone Member - '.$lweb::cgi->param('EmailAddr'));
                &Out::add(&lweb::html_top_site_admin('Clone Member: "'.$lweb::cgi->param('EmailAddr').'"'));
            }
            elsif ($lweb::cgi->param('button') eq 'Clone Member to Many') {
                &Out::new_page('Clone Member to Many - '.$lweb::cgi->param('EmailAddr'));
                &Out::add(&lweb::html_top_site_admin('Clone Member to Many: "'.$lweb::cgi->param('EmailAddr').'"'));
            }
            elsif ($lweb::cgi->param('button') eq 'Edit Member') {
                &Out::new_page('Edit Member - '.$lweb::cgi->param('EmailAddr'));
                &Out::add(&lweb::html_top_site_admin('Edit Member: "'.$lweb::cgi->param('EmailAddr').'"'));
            }
            else {
                &lweb::send_list_admin_conf_page('Unknown context!', &lweb::html_bug_report);
                return;
            }
        }
    }
    else {
        &lweb::send_list_admin_conf_page('Unknown context!', &lweb::html_bug_report);
        return;
    }

    &Out::add(&lweb::href_this_bookmark);
    &Out::add(&lweb::TopOfGenericForm);

    if ($lweb::cgi->param('button') eq 'Create One Member') {
        $lweb::cgi->param('member_state', 'create');
    }
    elsif ($lweb::cgi->param('button') eq 'Create Many Members') {
        $lweb::cgi->param('member_state', 'create-many');
    }
    elsif ($lweb::cgi->param('button') eq 'Clone Member') {
        $lweb::cgi->param('member_state', 'create');
        $lweb::cgi->param('FullName', '');
        $lweb::cgi->param('EmailAddr', '');
        $lweb::cgi->param('Password', '');
    }
    elsif ($lweb::cgi->param('button') eq 'Clone Member to Many') {
        $lweb::cgi->param('member_state', 'create-many');
        $lweb::cgi->param('FullName', '');
        $lweb::cgi->param('EmailAddr', '');
        $lweb::cgi->param('Password', '');
    }
    else {
        $lweb::cgi->param('member_state', 'edit');
        &Out::add($lweb::cgi->hidden(-name => 'MemberID'));
    }

    my @yes_no = ('F', 'T');
    my %yes_no_index = ('F' => 'No', 'T' => 'Yes');

    my %yes_no_index_invert = ('F' => 'Yes', 'T' => 'No');

    #my %subtype_index = ('digest' => 'daily digest of all messages (digest)', 'index' => 'daily index of just the subjects (index)', 'nomail' => 'receive no mail (nomail)', 'mail' => 'receive mail as it is contributed (mail)');
    my @subtype = ('mail', 'digest', 'index', 'nomail');
    my %subtype_index = ('digest' => 'digest: one daily message with all the contributions for that day', 'index' => 'index: one daily message with only the subject lines for that day', 'nomail' => 'nomail: receive no mail from this mailing list', 'mail' => 'mail: receive messages as they are contributed');

    my @member_type = ('normal', 'confirm', 'private', 'expired', 'held');
    my %member_type_index = ('normal' => 'normal member', 'confirm' => 'confirm - awaiting confirmation from user', 'private' => 'private - awaiting admin approval', 'expired' => 'expired - subscription has expired', 'held' => 'held - on hold due to bad email address');

    my @app_need = (0, -1, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 20, 50, 100);
    my %app_need_index = (0 => "no approval needed", 1 => '1', 2 => '2', 3 => '3', 4 => '4', 5 => '5', 6 => '6', 7 => '7', 8 => '8', 9 => '9', 10 => '10', 20 => '20', 50 => '50', 100 => '100', -1 => 'always needs approval');

    my @detail = (0, 1, 2, 3, 4, 5, 6, 7, 8, 9);
    my %detail_index = (0 => '0', 1 => '1', 2 => '2', 3 => '3', 4 => '4', 5 => '5', 6 => '6', 7 => '7', 8 => '8', 9 => '9');

    my %no_hold_index = ('F' => 'Yes, put this member on hold if they bounce too much mail', 'T' => 'No, never put this member on hold, even if they bounce too much mail');
    #&Out::add($lweb::cgi->hidden(-name => 'List'));

    if ($EditMultiple == 0) {
        &Out::add(&lweb::FormGroup('Basic Information'));
        if (($lweb::cgi->param('button') eq 'Create Many Members') || ($lweb::cgi->param('button') eq 'Clone Member to Many')) {
            &Out::add(&lweb::FormItem('Email', 'Full internet email address of each new member. Each address should be on a separate<br>line. Examples: <b>bob@somewhere.com (Bob Somebody)</b> or <b>bob@somebody.com</b><br>or <b>Bob Somebody &lt;bob@somebody.com&gt;</b> or <b>bob@somebody.com Bob Somebody</b>', $lweb::cgi->textarea(-name => 'EmailAddrs', -columns => 55, -rows => 5), 1));
        }
        else {
            &Out::add(&lweb::FormItem('Email', 'Full internet email address, example: <b>bob@somebody.com</b>', $lweb::cgi->textfield(-name => 'EmailAddr', -size => 40, -maxlength => 250), 1, 0, "MemberEmail"));
            &Out::add(&lweb::FormItem('Full Name', 'Full name', $lweb::cgi->textfield(-name => 'FullName', -size => 40, -maxlength => 250), 0, 0, "FullName"));
        }

        &Out::add(&lweb::FormItem('Password', 'Identifying password (or type "random" to assign a random password)', $lweb::cgi->textfield(-name => 'Password', -size => 40, -maxlength => 250), 0, 0, "MemberPassword"));

        &Out::add(&lweb::FormGroup('Security'));
        &Out::add(&lweb::FormItem('Status', 'What status is this member? ', $lweb::cgi->popup_menu(-name => 'MemberType', '-values' => \@member_type, -labels => \%member_type_index), 0, 0,  "Status"));
        &Out::add(&lweb::FormItem('# approvals', 'How many more approvals before can send messages unapproved?<br>Note: this setting only applies if the list is "number moderated"', $lweb::cgi->popup_menu(-name => 'NumAppNeed', '-values' => \@app_need, -labels => \%app_need_index, -default => $DefaultApprovals), 0, 0, "NumberofApprovals"));

        &Out::add(&lweb::FormGroup('Subscriber Settings'));
        &Out::add(&lweb::FormItem('Kind', 'What kind of subscription', $lweb::cgi->popup_menu(-name => 'SubType', '-values' => \@subtype, -labels => \%subtype_index, -default => 'normal'), 0, 0, "Kind"));
        &Out::add(&lweb::FormItem('Acknowledge', 'Receive an acknowledgement when contributing?', $lweb::cgi->popup_menu(-name => 'ReceiveAck', -default => 'F', '-values' => \@yes_no, -labels => \%yes_no_index), 0, 0, "Acknowledge"));
        &Out::add(&lweb::FormItem('Repro', 'Does member receive a copy of their own postings', $lweb::cgi->popup_menu(-name => 'NoRepro', -default => 'F', '-values' => \@yes_no, -labels => \%yes_no_index_invert), 0, 0, "Repro"));
        &Out::add(&lweb::FormItem('Expire', 'Membership expires on this date (MM/DD/YY format)', $lweb::cgi->textfield(-name => 'ExpireDate', -size => 10, -maxlength => 10), 0, 0, "Expire"));

        &Out::add(&lweb::FormGroup('List Administrator Settings'));
        &Out::add(&lweb::FormItem('List Admin?', 'Is this member a list administrator of this list?', $lweb::cgi->popup_menu(-name => 'IsListAdm', -default => 'F', '-values' => \@yes_no, -labels => \%yes_no_index), 0, 0, "ListAdmin"));
        &Out::add(&lweb::FormItem('Admin Mail', 'List admin: receive as email messages destined for list admin', $lweb::cgi->popup_menu(-name => 'RcvAdmMail', -default => 'F', '-values' => \@yes_no, -labels => \%yes_no_index), 0, 0, "AdminMail"));
        &Out::add(&lweb::FormItem('Moderation', 'List admin: receive email notification of messages to moderate?', $lweb::cgi->popup_menu(-name => 'NotifySubm', -default => 'F', '-values' => \@yes_no, -labels => \%yes_no_index), 0, 0, 'Moderate2'));
        &Out::add(&lweb::FormItem('Bypass', 'Person can bypass list moderation', $lweb::cgi->popup_menu(-name => 'AppNeeded', -default => 'F', '-values' => \@yes_no, -labels => \%yes_no_index), 0, 0, "Approval"));
        &Out::add(&lweb::FormItem('Error mail', 'List admin: receive email notification of bounces? (this can be a lot of email)', $lweb::cgi->popup_menu(-name => 'NotifyErr', -default => 'F', '-values' => \@yes_no, -labels => \%yes_no_index), 0, 0, "ErrorMail"));

        &Out::add(&lweb::FormGroup('Error Mail Handling'));
        &Out::add(&lweb::FormItem('Hold user', 'Should we mark this member as "held" if they bounce too much email, or<br>should we let them bounce all they want, and never mark them as "held" ?', $lweb::cgi->popup_menu(-name => 'CleanAuto', -default => 'F', '-values' => \@yes_no, -labels => \%no_hold_index), 0, 0, "HoldUser"));
        #&Out::add(&lweb::FormItem('SubTopics', 'The subtopics this member belongs to', $lweb::cgi->textfield(-name => 'SubTopics', -size => 40, -maxlength => 250), 0, 0, ""));

        &Out::add(&lweb::FormGroup('Informational'));
        &Out::add(&lweb::FormItem('User ID', 'Optional user identification string', $lweb::cgi->textfield(-name => 'UserID', -size => 18, -maxlength => 18), 0, 0, "UserID2"));
        &Out::add(&lweb::FormItem('Comment', 'Optional comments about this member', $lweb::cgi->textarea(-name => 'Comment', -columns => 55, -rows => 3), 0, 0, "Comments2"));

        if ($ThisAttribs{'NumBounces'} > 0) {&Out::add(&lweb::FormItem('NumBounces', 'Number of recent bounces this person has produced', 0 + $ThisAttribs{'NumBounces'}));}
        if ($ThisAttribs{'DateBounce'} > 0) {&Out::add(&lweb::FormItem('DateBounce', 'Date of the most recent bounce', &ReformatDate($ThisAttribs{'DateBounce'})))};
        if ($ThisAttribs{'ConfirmDat'} > 0) {&Out::add(&lweb::FormItem('ConfirmDat', 'Date the user last sent a "confirm" message.', &ReformatDate($ThisAttribs{'ConfirmDat'})))};
        if (length($ThisAttribs{'DateHeld'}) > 0) {&Out::add(&lweb::FormItem('DateHeld', 'Date the user was held', &ReformatDate($ThisAttribs{'DateHeld'})))};

        if (($lweb::cgi->param('member_state') ne 'create') && ($lweb::cgi->param('member_state') ne 'create-many')) {
            &Out::add(&lweb::FormItem('Date Joined', 'Date when person became a member', ReformatDate($lweb::cgi->param('DateJoined'))));
        }
        else {
            &Out::add($lweb::cgi->hidden(-name => 'DateJoined'));
        }

        @hellos = sort lowercasesort ('', &lweb::ArraySortAndUnDup(&lyris::DocTitleType("HELLO", "all"), &lyris::DocTitleType("HELLO", $lweb::cgi->param('site')), &lyris::DocTitleType("HELLO", "list: ".$lweb::cgi->param('list'))));
        foreach $hello (@hellos) {
            $hello_index{$hello} = $hello;
        }
        $hello_index{''} = 'do not send hello document';
        @hellos = sort keys(%hello_index);
        $num_hellos = @hellos;
        if ($num_hellos > 1) {
            if (($lweb::cgi->param('button') eq 'Create Many Members') || ($lweb::cgi->param('button') eq 'Clone Member to Many')) {
                &Out::add(&lweb::FormItem('Send Hello<br>Message', 'Send this "Hello" welcome document after creating these new members?', $lweb::cgi->popup_menu(-name => 'SendHello', -default => '', -labels => \%hello_index, '-values' => \@hellos), 0, 0, ""));
            }
            elsif ($lweb::cgi->param('button') eq 'Create One Member') {
                &Out::add(&lweb::FormItem('Send Hello<br>Message', 'Send this "Hello" welcome document after creating this member?', $lweb::cgi->popup_menu(-name => 'SendHello', -default => '', -labels => \%hello_index, '-values' => \@hellos), 0, 0, ""));
            }
        }
    }
    else {
        # add a blank entry to each of the choices, so that the person can leave these untouched
        @subtype = ('',@subtype);
        @member_type = ('',@member_type);
        @yes_no = ('',@yes_no);
        @app_need = ('',@app_need);
        @app_need = ('',@app_need);

        &Out::add(&lweb::FormGroup('Basic Information'));
        &Out::add(&lweb::FormItem('Password', 'Identifying password  (or type "random" to assign a random password)', $lweb::cgi->textfield(-name => 'Password', -size => 40, -maxlength => 250)));

        &Out::add(&lweb::FormGroup('Security'));
        &Out::add(&lweb::FormItem('Status', 'What status is this member? ', $lweb::cgi->popup_menu(-name => 'MemberType', '-values' => \@member_type, -labels => \%member_type_index, -default => '')));
        &Out::add(&lweb::FormItem('# approvals', 'How many more approvals before can send messages unapproved?<br>Note: this setting only applies if the list is "number moderated"', $lweb::cgi->popup_menu(-name => 'NumAppNeed', '-values' => \@app_need, -labels => \%app_need_index, -default => '')));

        &Out::add(&lweb::FormGroup('Subscriber Settings'));
        &Out::add(&lweb::FormItem('Kind', 'What kind of subscription', $lweb::cgi->popup_menu(-name => 'SubType', '-values' => \@subtype, -labels => \%subtype_index, -default => '')));
        &Out::add(&lweb::FormItem('Acknowledge', 'Receive an acknowledgement when contributing?', $lweb::cgi->popup_menu(-name => 'ReceiveAck', -default => '', '-values' => \@yes_no, -labels => \%yes_no_index)));
        &Out::add(&lweb::FormItem('Repro', 'Does member receive a copy of their own postings', $lweb::cgi->popup_menu(-name => 'NoRepro', -default => '', '-values' => \@yes_no, -labels => \%yes_no_index_invert)));
        &Out::add(&lweb::FormItem('Expire', 'Membership expires on this date (MM/DD/YY format)', $lweb::cgi->textfield(-name => 'ExpireDate', -size => 10, -maxlength => 10)));

        &Out::add(&lweb::FormGroup('List Administrator Settings'));
        &Out::add(&lweb::FormItem('List Admin?', 'Is this member a list administrator of this list?', $lweb::cgi->popup_menu(-name => 'IsListAdm', -default => '', '-values' => \@yes_no, -labels => \%yes_no_index)));
        &Out::add(&lweb::FormItem('Admin Mail', 'List admin: receive as email messages destined for list admin', $lweb::cgi->popup_menu(-name => 'RcvAdmMail', -default => '', '-values' => \@yes_no, -labels => \%yes_no_index)));
        &Out::add(&lweb::FormItem('Moderate', 'List admin: receive email notification of messages to moderate?', $lweb::cgi->popup_menu(-name => 'NotifySubm', -default => '', '-values' => \@yes_no, -labels => \%yes_no_index)));
        &Out::add(&lweb::FormItem('Bypass', 'Person can bypass list moderation', $lweb::cgi->popup_menu(-name => 'AppNeeded', -default => '', '-values' => \@yes_no, -labels => \%yes_no_index)));
        &Out::add(&lweb::FormItem('Error mail', 'List admin: receive email notification of error mail?', $lweb::cgi->popup_menu(-name => 'NotifyErr', -default => '', '-values' => \@yes_no, -labels => \%yes_no_index)));

        &Out::add(&lweb::FormGroup('Error Mail Handling'));
        &Out::add(&lweb::FormItem('Hold users', 'Should we mark these members as "held" if they bounce too much email, or<br>should we let them bounce all they want, and never mark them as "held" ?', $lweb::cgi->popup_menu(-name => 'CleanAuto', -default => '', '-values' => \@yes_no, -labels => \%no_hold_index), 0, 0, "HoldUsers"));

        &Out::add(&lweb::FormGroup('Informational'));
        &Out::add(&lweb::FormItem('User ID', 'Optional user identification string', $lweb::cgi->textfield(-name => 'UserID', -size => 18, -maxlength => 18), 0, 0, ""));
        &Out::add(&lweb::FormItem('Comment', 'Optional comments about these members', $lweb::cgi->textarea(-name => 'Comment', -columns => 55, -rows => 3), 0, 0, ""));

        &Out::add($lweb::cgi->hidden(-name => 'MemberIDs'));
        &Out::add($lweb::cgi->hidden(-name => 'multiedit'));
    }

    #&Out::add(&lweb::FormItem('MessInterv', 'How many days betwen messages receives (digest/index only)', $lweb::cgi->textfield(-name => 'MessInterv', -size => 3, -maxlength => 3)));
    #&Out::add(&lweb::FormItem('NotifyDetl', 'List admin: how much detail to provide in mailed activity log', $lweb::cgi->popup_menu(-name => 'NotifyDetl', '-values' => \@detail, -labels => \%detail_index, -default => 'normal')));
    #&Out::add(&lweb::FormItem('NotifyDely', 'List admin: how often to receive mailed activity log', $lweb::cgi->textfield(-name => 'NotifyDely', -size => 3, -maxlength => 3)));
    #&Out::add(&lweb::FormItem('NotifyAdd', 'List admin: receive notification of new members', $lweb::cgi->popup_menu(-name => 'NotifyAdd', -default => 'F', '-values' => \@yes_no, -labels => \%yes_no_index)));
    #&Out::add(&lweb::FormItem('NotifyDel', 'List admin: receive notification of deletes/removals', $lweb::cgi->popup_menu(-name => 'NotifyDel', -default => 'F', '-values' => \@yes_no, -labels => \%yes_no_index)));
    #&Out::add(&lweb::FormItem('NotifyChan', 'List admin: receive notification of membership data change', $lweb::cgi->popup_menu(-name => 'NotifyChan', -default => 'F', '-values' => \@yes_no, -labels => \%yes_no_index)));
    #&Out::add(&lweb::FormItem('ChangeSets', 'List admin: can change other member\'s settings', $lweb::cgi->popup_menu(-name => 'ChangeSets', -default => 'T', '-values' => \@yes_no, -labels => \%yes_no_index)));
    #&Out::add(&lweb::FormItem('CanDelUser', 'List admin: can delete other members', $lweb::cgi->popup_menu(-name => 'CanDelUser', -default => 'T', '-values' => \@yes_no, -labels => \%yes_no_index)));
    #&Out::add(&lweb::FormItem('CanAppPend', 'List admin: can approve pending (moderated) messages', $lweb::cgi->popup_menu(-name => 'CanAppPend', -default => 'T', '-values' => \@yes_no, -labels => \%yes_no_index)));

    &Out::add('<tr><td colspan=2><br>');
    $lweb::cgi->param('page', 'site_mem3');
    &Out::add(&lweb::html_save_common_fields);
    #&Out::add($lweb::cgi->hidden(-name => 'list'));
    &Out::add($lweb::cgi->hidden(-name => 'page'));
    &Out::add($lweb::cgi->hidden(-name => 'member_state'));
    &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Save').' '.$lweb::cgi->reset.' '.$lweb::cgi->submit(-name => 'button', -value => 'Do not save'));

    if ($MemberCount > 60) {
        &Out::add("<p><b>This change will take approximately ".int(($MemberCount*2)/60)." minutes to save.</b>");
    }
    elsif ($MemberCount > 1) {
        &Out::add("<p><b>This change will take approximately ".int(($MemberCount*2))." seconds to save.</b>");
    }
    elsif (($lweb::cgi->param('button') eq 'Create Many Members') || ($lweb::cgi->param('button') eq 'Clone Member to Many')) {
        &Out::add("<p><b>This Save will take approximately 1 second to create each member.</b>");
    }

    &Out::add('</td></tr>');
    &Out::add('</table>');
    &Out::add('</form>');
    &Out::add('</center><center>');
    #&Out::add('</form>');
    #&Out::add($lweb::cgi->endform);

    &Out::add(&lweb::html_bottom_site_admin("Members"));
    &Out::send;
}

sub site_mem3 {

    &lweb::RetrieveSiteLogo;
    my %ThisAttribs;

    $ThisAttribs{'MemberID'} = $lweb::cgi->param('MemberID');
    $ThisAttribs{'FullName'} = $lweb::cgi->param('FullName');
    $ThisAttribs{'EmailAddr'} = $lweb::cgi->param('EmailAddr');
    $ThisAttribs{'Password'} = $lweb::cgi->param('Password');
    $ThisAttribs{'List'} = $lweb::cgi->param('list');
    $ThisAttribs{'MemberType'} = $lweb::cgi->param('MemberType');
    $ThisAttribs{'SubType'} = $lweb::cgi->param('SubType');
    #$ThisAttribs{'DateJoined'} = $lweb::cgi->param('DateJoined');
    $ThisAttribs{'ExpireDate'} = &lweb::UnformatDate($lweb::cgi->param('ExpireDate'));
    $ThisAttribs{'NumAppNeed'} = $lweb::cgi->param('NumAppNeed');
    $ThisAttribs{'MessInterv'} = $lweb::cgi->param('MessInterv');
    $ThisAttribs{'NotifyDetl'} = $lweb::cgi->param('NotifyDetl');
    $ThisAttribs{'NotifyDely'} = $lweb::cgi->param('NotifyDely');
    $ThisAttribs{'NotifyAdd'} = $lweb::cgi->param('NotifyAdd');
    $ThisAttribs{'NotifyDel'} = $lweb::cgi->param('NotifyDel');
    $ThisAttribs{'NotifyChan'} = $lweb::cgi->param('NotifyChan');
    $ThisAttribs{'NotifyErr'} = $lweb::cgi->param('NotifyErr');
    $ThisAttribs{'NotifySubm'} = $lweb::cgi->param('NotifySubm');
    $ThisAttribs{'ChangeSets'} = $lweb::cgi->param('ChangeSets');
    $ThisAttribs{'CanDelUser'} = $lweb::cgi->param('CanDelUser');
    $ThisAttribs{'CanAppPend'} = $lweb::cgi->param('CanAppPend');
    $ThisAttribs{'RcvAdmMail'} = $lweb::cgi->param('RcvAdmMail');
    $ThisAttribs{'ReceiveAck'} = $lweb::cgi->param('ReceiveAck');
    $ThisAttribs{'NoRepro'} = $lweb::cgi->param('NoRepro');
    $ThisAttribs{'AppNeeded'} = $lweb::cgi->param('AppNeeded');
    $ThisAttribs{'IsListAdm'} = $lweb::cgi->param('IsListAdm');
    $ThisAttribs{'CleanAuto'} = $lweb::cgi->param('CleanAuto');
    $ThisAttribs{'SubTopics'} = $lweb::cgi->param('SubTopics');
    $ThisAttribs{'UserID'} = $lweb::cgi->param('UserID');
    $ThisAttribs{'Comment'} = $lweb::cgi->param('Comment');
    $ThisAttribs{'Additional'} = $lweb::cgi->param('Additional');
    $orig_subtype = $ThisAttribs{'SubType'};

    if ($ThisAttribs{'Password'} eq 'random') {
        $RandomPass = 1;
        $ThisAttribs{'Password'} = &lweb::RandomPassword();
    }



    if ($lweb::cgi->param('button') ne 'Save') {
        &lweb::list_admin2;
    }
    else {
        #if (length($ThisAttribs{'FullName'}) < 1) {
        #    &lweb::send_list_admin_conf_page('The "Full Name" field must be filled in.', "Please go back to the previous page and enter these fields.<p>Or, press button to:");
        #    return;
        #}

        if ($lweb::cgi->param('member_state') eq 'create') {


            # do no do name checking
            #my $check_result;
            #%check_result = &lyris::MemberAttNameList ( $ThisAttribs{'FullName'}, $ThisAttribs{'List'} );
            #if (keys(%check_result) > 0) {
            #    &lweb::send_list_admin_conf_page('Sorry, someone named '.$ThisAttribs{'FullName'}.' is <br>already on this mailing list.', "The already existing '".$ThisAttribs{'FullName'}."' is subscribed<br>with the email address: <b>".$check_result{'EmailAddr'}."</b><p>You tried to create another '".$ThisAttribs{'FullName'}."'<br>with the email address: <b>".$ThisAttribs{'EmailAddr'}."</b><p>Please go back to the previous page and change the name.<p>Or, press button to:");
            #    return;
            #}

            if ($RandomPass == 1) {
                $ThisAttribs{'Password'} = &lweb::RandomPassword();
            }

            my $tmpEmail;
            $tmpEmail = &lweb::CheckEmailAddress($ThisAttribs{'EmailAddr'});
            if (length($tmpEmail) == 0) {
                &lweb::send_list_admin_conf_page('Sorry, but "'.$ThisAttribs{'EmailAddr'}.'" is not a valid email address.', 'Please go back to the previous page and change the email address.<p>Or, press the button to:');
                return;
            }
            $ThisAttribs{'EmailAddr'} = $tmpEmail;

            my $check_result2;
            %check_result = &lyris::MemberAttEmailList ( $ThisAttribs{'EmailAddr'}, $ThisAttribs{'List'} );
            if (keys(%check_result) > 0) {
                &lweb::send_list_admin_conf_page("Member already exists.", 'The email address <b>'.$ThisAttribs{'EmailAddr'}."</b>\n<br> is already a member of this list.<p>Please go back to the previous page<br>and change the email address.<p>Or, press button to:");
                return;
            }

            my $delete_result;
            my $save_result;
            $member_id = &lyris::MemberCreate(%ThisAttribs);

            if ($member_id > 0) {
                &lweb::send_list_admin_conf_page("Member Successfully Created.", &lweb::FormToGoSomeplace("Back to Members page", 'Members', ''));

                # if there is a hello document, then mail it to them
                if (length($lweb::cgi->param('SendHello')) > 0) {
                    @hello = split(/ /,$lweb::cgi->param('SendHello'));
                    $OutAttribs{'To'} = "lyris";
                    $OutAttribs{'HdrTo'} = "lyris";
                    #$OutAttribs{'Type'} = "o";
                    $OutAttribs{'List'} = $lweb::cgi->param('list');
                    $OutAttribs{'Body'} = "";
                    $OutAttribs{'HdrSubject'} = "get ".$lweb::cgi->param('list')." ".$lweb::cgi->param('SendHello');
                    $OutAttribs{'HdrAll'} = "From: ".$ThisAttribs{'EmailAddr'}."\nTo: lyris\nSubject: get ".$lweb::cgi->param('list')." ".$hello[0];
                    $OutAttribs{'Status'} = 'new';
                    $OutAttribs{'HdrFrom'} = $ThisAttribs{'EmailAddr'};
                    $OutAttribs{'HdrFromSpc'} = $ThisAttribs{'EmailAddr'};
                    $message_id = &lyris::InMailCreate(%OutAttribs);
                }
            }
            else {
                &lweb::send_list_admin_conf_page('Save failed!', &lweb::html_bug_report);
            }
            return;
        }
        elsif ($lweb::cgi->param('member_state') eq 'create-many') {
            my $check_result;

            my $EmailAddresses = $lweb::cgi->param('EmailAddrs');
            my @AllAddresses = split(/[\r\n]/,$EmailAddresses);
            my $Results;

            if (length($EmailAddresses) < 1) {
                &lweb::send_list_admin_conf_page("You must specify the email addresses<br>of the members you want to create.", "<p>Please go back to the previous page and enter the email addresses.<p>Or, press button to:");
                return;
            }

            my $tmpEmail;
            my $member_counter = 0;
            my $sub_type;
            my $string_to_send;
            undef @members_created;
            foreach $ThisEmail(@AllAddresses) {
                if (length($ThisEmail) == 0) {
                    next;
                }

                # accept any RFC 822 email address type
                undef $sub_type;
                ($Email, $this_name, $sub_type) = &SplitRfcEmailAddress($ThisEmail);

                #$Email = &lweb::Trim($ThisEmail);

                $tmpEmail = &lweb::CheckEmailAddress($Email);
                if (length($tmpEmail) == 0) {
                    $Results .= "Invalid address: '".$ThisEmail."'<br>\n";
                }
                $Email = $tmpEmail;
                $ThisAttribs{'EmailAddr'} = $Email;
                $ThisAttribs{'FullName'} = $this_name;

                undef $this_subtype;
                if (length($sub_type) > 0) {
                    $ThisAttribs{'SubType'} = $sub_type;
                    $this_subtype = ", <i>$sub_type</i>";
                }
                else {
                    # if no subtype is defined, then use default 
                    $ThisAttribs{'SubType'} = $orig_subtype;
                }
    
                if ($RandomPass == 1) {
                    $ThisAttribs{'Password'} = &lweb::RandomPassword();
                }

                foreach $key(keys(%ThisAttribs)) {
                    $value = $ThisAttribs{$key};
                    if (length($value) > 0) {
                        $string_to_send .= $key.":".$value."\n";
                    };
                }
                $string_to_send .= "---\n";
                
                $since_last_save++;
                if ($since_last_save >= 50) {
                    $Results .= &lyris::MemberBatchCreate($string_to_send, "");
                    undef $string_to_send;
                    $since_last_save = 0;
                };
            }
            $Results .= &lyris::MemberBatchCreate($string_to_send, "");

            # if there is a hello document, then mail it to them
            if (length($lweb::cgi->param('SendHello')) > 0) {
                foreach $member_created(@members_created) {
                    $OutAttribs{'To'} = "lyris";
                    $OutAttribs{'HdrTo'} = "lyris";
                    $OutAttribs{'List'} = $lweb::cgi->param('list');
                    $OutAttribs{'Body'} = "";
                    $OutAttribs{'HdrSubject'} = "get ".$lweb::cgi->param('list')." ".$lweb::cgi->param('SendHello');
                    $OutAttribs{'HdrAll'} = "From: ".$member_created."\nTo: lyris\nSubject: get ".$lweb::cgi->param('list')." ".$lweb::cgi->param('SendHello');
                    $OutAttribs{'Status'} = 'new';
                    $OutAttribs{'HdrFrom'} = $member_created;
                    $OutAttribs{'HdrFromSpc'} = $member_created;
                    $message_id = &lyris::InMailCreate(%OutAttribs);
                }
            }

            &lweb::send_list_admin_conf_page("Done creating members.", &lweb::FormToGoSomeplace("Back to Members page", 'Members', '')."<p>"."Here are the save results. A '0' indicates a save failure, while any<br>\nother number indicates success (the number is the Member ID).<br><pre>".$Results."</pre>");
            return;
        }
        elsif ($lweb::cgi->param('member_state') eq 'edit') {
            if ($lweb::cgi->param('multiedit') ne '1') {
                #edit one member
                my $delete_result;
                my $save_result;
    
                if ($RandomPass == 1) {
                    $ThisAttribs{'Password'} = &lweb::RandomPassword();
                }

                $save_result = &lyris::MemberUpdate(%ThisAttribs);

                &lweb::message("fullname: '$ThisAttribs{'FullName'}'");

                if ($save_result eq '1') {
                    &lweb::send_list_admin_conf_page("Updated.", &lweb::FormToGoSomeplace("Back to Members page", 'Members', '')."<p>");
                }
                else {
                    &lweb::send_list_admin_conf_page('Update failed!', &lweb::html_bug_report);
                }
                return;
            }
            else {
                #edit multiple members

                # gather just the changed fields
                my @MemberIDs = split(/,/, $lweb::cgi->param('MemberIDs'));
                my $MemberCount = @MemberIDs;
                my $text;
                my %ChangedAttribs;
                undef $ThisAttribs{'List'};
                foreach $key(keys(%ThisAttribs)) {
                    if (length($ThisAttribs{$key}) > 0) {
                        $ChangedAttribs{$key} = $ThisAttribs{$key};
                        &lweb::message("changed: $key = ".$ChangedAttribs{$key});
                        $text .= "<li>".$key ." = ".$ChangedAttribs{$key}."\n";
                    }
                }

                my $update_result;
                my $success_totals;
                my $failure_totals;
                my %member_attribs;
                foreach $member(@MemberIDs) {
                    &lweb::message("Changed member: $member");

                    # first, retrieve all the info about the member
                    undef %member_attribs;
                    %member_attribs = &lyris::MemberAttribs($member);

                    # then, change just the fields which changed
                    foreach $key(keys(%ChangedAttribs)) {
                        $member_attribs{$key} = $ChangedAttribs{$key};
                    }
    
                    if ($RandomPass == 1) {
                        $member_attribs{'Password'} = &lweb::RandomPassword();
                    }

                    # save the changes
                    $update_result = &lyris::MemberUpdate(%member_attribs);
                    if ($update_result eq '1') {
                        $success_totals++;
                    }
                    else {
                        $failure_totals++;
                    }
                }

                if ($failure_totals < 1) {
                    &lweb::send_list_admin_conf_page("The settings of ".$success_totals." members were updated.<br>", &lweb::FormToGoSomeplace("Back to Members page", 'Members', '')."<p>"."<ul>The following fields were changed:<ul>".$text."</ul></ul>");
                }
                else {
                    &lweb::send_list_admin_conf_page("The settings of ".$success_totals." members were successfully updated.<br>The settings of ".$failure_totals." members could not be updated.", &lweb::FormToGoSomeplace("Back to Members page", 'Members', '')."<p>"."<ul>The following fields were changed:<ul>".$text."</ul></ul>");
                }
                return;
            }
        }
        else {
            &lweb::send_list_admin_conf_page('Unknown command!', &lweb::html_bug_report);
        }
    }
}

sub user_info {

    &lweb::RetrieveSiteLogo;

    my %ThisAttribs = &lyris::ListAttribs($lweb::cgi->param('list'));
    $lweb::cgi->param('Name', $ThisAttribs{'Name'});
    $lweb::cgi->param('Topic', $ThisAttribs{'Topic'});
    $lweb::cgi->param('DescShort', $ThisAttribs{'DescShort'});
    $lweb::cgi->param('DescLong', $ThisAttribs{'DescLong'});
    $lweb::cgi->param('Comments', $ThisAttribs{'Comments'});
    $lweb::cgi->param('PrimLang', $ThisAttribs{'PrimLang'});
    $lweb::cgi->param('SecLang', $ThisAttribs{'SecLang'});
    $lweb::cgi->param('Admin', $ThisAttribs{'Admin'});
    $lweb::cgi->param('SponsOrg', $ThisAttribs{'SponsOrg'});
    $lweb::cgi->param('URLList', $ThisAttribs{'URLList'});
    $lweb::cgi->param('URLLogo', $ThisAttribs{'URLLogo'});
    $lweb::cgi->param('Keywords', $ThisAttribs{'Keywords'});
    $lweb::cgi->param('MessageHdr', $ThisAttribs{'MessageHdr'});
    $lweb::cgi->param('MessageFtr', $ThisAttribs{'MessageFtr'});
    $lweb::cgi->param('SMTPHdrs', $ThisAttribs{'SMTPHdrs'});
    $lweb::cgi->param('ArchivKeep', $ThisAttribs{'ArchivKeep'});
    $lweb::cgi->param('VisibGlobl', $ThisAttribs{'VisibGlobl'});
    $lweb::cgi->param('RelPending', $ThisAttribs{'RelPending'});
    $lweb::cgi->param('PrsrvXTags', $ThisAttribs{'PrsrvXTags'});
    $lweb::cgi->param('MaxMessNum', $ThisAttribs{'MaxMessNum'});
    $lweb::cgi->param('MaxMessSiz', $ThisAttribs{'MaxMessSiz'});
    $lweb::cgi->param('ConfInterv', $ThisAttribs{'ConfInterv'});
    $lweb::cgi->param('ActSuspect', $ThisAttribs{'ActSuspect'});
    $lweb::cgi->param('ActBouncng', $ThisAttribs{'ActBouncng'});
    $lweb::cgi->param('BouncngNum', $ThisAttribs{'BouncngNum'});
    $lweb::cgi->param('BouncngTim', $ThisAttribs{'BouncngTim'});
    $lweb::cgi->param('SndActMess', $ThisAttribs{'SndActMess'});

    &Out::new_page('Info About: '.$lweb::cgi->param('list'));
    &Out::add('<center>');
    &Out::add(&lweb::html_list_logo);
    &Out::add(&lweb::html_top_user('Information about: "'.$lweb::cgi->param('list').'"'));

    &Out::add(&lweb::href_this_bookmark_member);

    &Out::add(&lweb::TopOfGenericForm);
    &Out::add('<tr><td valign=top>');

    &Out::add(&lweb::FormItem('Topic', 'The topic this list belongs to', $lweb::cgi->param('Topic')));
    &Out::add(&lweb::FormItem('Description', 'Short description of this topic (from document table)', $lweb::cgi->param('DescShort')));
    &Out::add(&lweb::FormItem('Long description', 'Long description of this topic (from document table)', $lweb::cgi->param('DescLong')));
    &Out::add(&lweb::FormItem('Comments', 'Comments about this topic (from document table)', $lweb::cgi->param('Comment')));
    &Out::add(&lweb::FormItem('#1 language', 'Primary language used for this list', $lweb::cgi->param('PrimLang')));
    &Out::add(&lweb::FormItem('#2 language', 'Secondary language used for this list', $lweb::cgi->param('SecLang')));
    &Out::add(&lweb::FormItem('Contact', 'Person reponsible for this list', $lweb::cgi->param('Admin')));
    &Out::add(&lweb::FormItem('Sponsor', 'Organization that is sponsoring this mailing list', $lweb::cgi->param('SponsOrg')));
    &Out::add(&lweb::FormItem('Keywords', 'Keywords that describe this topic', $lweb::cgi->param('Keywords')));
    &Out::add(&lweb::FormItem('Global', 'Should this list be globally visible for others to join?', $lweb::cgi->param('VisibGlobal')));

    &Out::add('</td></tr>');
    &Out::add('<tr><td colspan=2><br>');
    &Out::add(&lweb::html_save_common_fields);

    if ($lweb::cgi->param('info_context') eq 'subscriber') {
        $lweb::cgi->param('page', 'user1');
    }
    elsif ($lweb::cgi->param('info_context') eq 'visitor') {
        $lweb::cgi->param('page', 'list');
    }
    else {
        &lweb::send_user_conf_page('Unknown context!', &lweb::html_bug_report);
    }
    &Out::add($lweb::cgi->hidden(-name => 'page'));
    &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Go Back'));
    &Out::add('</td></tr></table>');
    &Out::add('</form>');
    #&Out::add($lweb::cgi->endform);

    &Out::add(&lweb::html_bottom_user_page(""));
    &Out::send;
}

sub user_join {

    # support for join=listname URL type (for bookmarks)
    if (length($lweb::cgi->param('join')) > 0)          {
        my $list = $lweb::cgi->param('join');
        $lweb::cgi->param('list', $list);

        my %ListAttrib = &lyris::ListAttribs ( $lweb::cgi->param('list') );

        if (length($ListAttrib{'Name'}) < 1) {
            &lweb::send_generic_conf_page('No mailing list exists with the name "'.$lweb::cgi->param('list').'"');
            return;
        }

        my $site = &lweb::ListSiteLookup($list);
        $lweb::cgi->param('site', $site);

        my $list_gif = $ListAttrib{'URLLogo'};
        $lweb::cgi->param('list_gif', $list_gif);
        my $list_url = $ListAttrib{'URLList'};
        $lweb::cgi->param('list_url', $list_url);

        $lweb::cgi->param('user_context','create');
    }

    # if this is a resubmission, first delete the original memberID
    if ($lweb::cgi->param('user_context') eq 'resub') {
        $old_member_id = $lweb::cgi->param('login_id');

        my %TempThisAttribs = &lyris::MemberAttribs($old_member_id);
        $lweb::cgi->param('FullName', $TempThisAttribs{'FullName'});
        $lweb::cgi->param('EmailAddr', $TempThisAttribs{'EmailAddr'});
        $lweb::cgi->param('Password', $TempThisAttribs{'Password'});
        $lweb::cgi->param('Password2', $TempThisAttribs{'Password'});
        $lweb::cgi->param('SubType', $TempThisAttribs{'SubType'});
        $lweb::cgi->param('ReceiveAck', $TempThisAttribs{'ReceiveAck'});
        $lweb::cgi->param('NoRepro', $TempThisAttribs{'NoRepro'});
        $lweb::cgi->param('CleanAuto', $TempThisAttribs{'CleanAuto'});
        $lweb::cgi->param('SubTopics', $TempThisAttribs{'SubTopics'});

        $delete_result = &lyris::MemberDelete($old_member_id);
        if ($delete_result ne '1') {
            #print "<h1>failed</h1>";
        }
        $lweb::cgi->delete('login_id');
        $lweb::cgi->param('user_context', 'create');

    }

    &lweb::RetrieveSiteLogo;
    my %ThisAttribs = &lyris::ListAttribs($lweb::cgi->param('list'));
    if ($ThisAttribs{'SimpleSub'} eq 'T') {
        $SimpleSub = 1;
    }
    $NameReqd = $ThisAttribs{'NameReqd'};
    $PasswdReqd = $ThisAttribs{'PasswdReqd'};
    #&lyris::DisplayAssoc(%ThisAttribs);

    if ($lweb::cgi->param('user_context') eq 'create') {
        $lweb::cgi->param('Name', '');
        &Out::new_page('Join');
        &Out::add(&lweb::html_header);

        &Out::add('<center>');
        &Out::add(&lweb::html_list_logo);
        if ($ThisAttribs{"Security"} eq 'private') {
            &Out::add(&lweb::html_top_user('Request to Join Private Group: "'.$lweb::cgi->param('list').'"'));
        }
        elsif ($ThisAttribs{"Security"} eq 'closed') {
            &lweb::send_generic_conf_page('You are not allowed to join<br>the closed list: "'.$lweb::cgi->param('list').'"');
            return;
        }
        else {
            &Out::add(&lweb::html_top_user('Join "'.$lweb::cgi->param('list').'"'));
        }
    }
    elsif ($lweb::cgi->param('user_context') eq 'edit') {
        my %ThisAttribs = &lyris::MemberAttribs($lweb::cgi->param('login_id'));
        $lweb::cgi->param('MemberID', $lweb::cgi->param('login_id'));
        $lweb::cgi->param('FullName', $ThisAttribs{'FullName'});
        $lweb::cgi->param('EmailAddr', $ThisAttribs{'EmailAddr'});
        $lweb::cgi->param('Password', $ThisAttribs{'Password'});
        $lweb::cgi->param('Password2', $ThisAttribs{'Password'});
        $lweb::cgi->param('SubType', $ThisAttribs{'SubType'});
        $lweb::cgi->param('ReceiveAck', $ThisAttribs{'ReceiveAck'});
        $lweb::cgi->param('NoRepro', $ThisAttribs{'NoRepro'});
        $lweb::cgi->param('CleanAuto', $ThisAttribs{'CleanAuto'});
        $lweb::cgi->param('SubTopics', $ThisAttribs{'SubTopics'});
        &Out::new_page('Edit Your Member Settings on '.$lweb::cgi->param('list'));
        &Out::add(&lweb::html_header);
        &Out::add('<center>');
        &Out::add(&lweb::html_list_logo);
        &Out::add(&lweb::html_top_user('Edit Your Member Settings on '.$lweb::cgi->param('list')));
    }
    else {
        &lweb::send_user_conf_page('Unknown context!', &lweb::html_bug_report);
        return;
    }


    my @yes_no = ('F', 'T');
    my %yes_no_index = ('F' => 'No', 'T' => 'Yes');
    my %repro_index = ('F' => 'Yes, I want to see my own messages', 'T' => 'No, I do not want to see my own messages');

    my @subtype = ('mail', 'digest', 'index', 'nomail');
    #my %subtype_index = ('digest' => 'digest: one daily message with all the contributions for that day', 'index' => 'index: one daily message with only the subject lines for that day', 'nomail' => 'nomail: receive no mail from this mailing list', 'mail' => 'normal: receive messages as they are contributed');
    my %subtype_index = ('digest' => 'digest: one daily message with all the contributions for that day', 'index' => 'index: one daily message with only the subject lines for that day', 'nomail' => 'nomail: receive no mail from this mailing list', 'mail' => 'mail: receive messages as they are contributed');

    &Out::add(&lweb::href_this_bookmark);
    &Out::add(&lweb::TopOfGenericForm);
    &Out::add('<tr><td valign=top>');

    if ($lweb::cgi->param('user_context') eq 'create') {
        if ($ThisAttribs{"Security"} eq 'password') {
            &Out::add(&lweb::FormItem('List Password', 'You must know the new member password to join', $lweb::cgi->password_field(-name => 'SubPasswd', -size => 40, -maxlength => 250), 1));
        }
    }

    &Out::add(&lweb::FormItem('Email Address', 'Your complete internet email address. Example: bob@somewhere.com', $lweb::cgi->textfield(-name => 'EmailAddr', -size => 50, -maxlength => 250), 1));

    if ($NameReqd == 0) {
        &Out::add(&lweb::FormItem('Name', '(optional) Your full name', $lweb::cgi->textfield(-name => 'FullName', -size => 50, -maxlength => 250), 0));
    }
    elsif ($NameReqd == 2) {
        &Out::add(&lweb::FormItem('Name', 'Your full name', $lweb::cgi->textfield(-name => 'FullName', -size => 50, -maxlength => 250), 1));
    }

    if ($PasswdReqd == 0) {
        &Out::add(&lweb::FormItem('Password', '(optional) Choose a password that will identify you', $lweb::cgi->password_field(-name => 'Password', -size => 40, -maxlength => 250), 0));
        &Out::add(&lweb::FormItem('Re-type<br>password', '(optional) Enter your password again (to confirm)', $lweb::cgi->password_field(-name => 'Password2', -size => 40, -maxlength => 250)));
    }
    elsif ($PasswdReqd == 2) {
        &Out::add(&lweb::FormItem('Password', 'Choose a password that will identify you', $lweb::cgi->password_field(-name => 'Password', -size => 40, -maxlength => 250), 1));
        &Out::add(&lweb::FormItem('Re-type<br>password', '(optional) Enter your password again (to confirm)', $lweb::cgi->password_field(-name => 'Password2', -size => 40, -maxlength => 250), 1));
    }

    if ($SimpleSub != 1) {
        &Out::add(&lweb::FormItem('Status', '(optional) Receive mail how frequently?', $lweb::cgi->popup_menu(-name => 'SubType', '-values' => \@subtype, -labels => \%subtype_index )));
        &Out::add(&lweb::FormItem('See Your<br>Messages', '(optional) Do you want to see your own messages when they are distributed?', $lweb::cgi->popup_menu(-name => 'NoRepro', '-values' => \@yes_no, -labels => \%repro_index )));
        &Out::add(&lweb::FormItem('Acknowledgement', '(optional) Receive a confirmation message after each of your contributions?', $lweb::cgi->popup_menu(-name => 'ReceiveAck', '-values' => \@yes_no, -labels => \%yes_no_index )));
    }
    &Out::add('</td></tr>');

    &Out::add('<tr><td colspan=2><br>');
    $lweb::cgi->param('page', 'user_join2');

    if (length($lweb::cgi->param('return')) > 0) {
        &Out::add($lweb::cgi->hidden(-name => 'return'));
    }

    $lweb::cgi->param('name_reqd', $NameReqd);
    $lweb::cgi->param('pass_reqd', $PasswdReqd);
    &Out::add($lweb::cgi->hidden(-name => 'name_reqd'));
    &Out::add($lweb::cgi->hidden(-name => 'pass_reqd'));
    &Out::add($lweb::cgi->hidden(-name => 'page'));
    &Out::add(&lweb::html_save_common_fields);
    &Out::add($lweb::cgi->hidden(-name => 'user_context'));
    &Out::add($lweb::cgi->hidden(-name => 'MemberID'));
    &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Save').' '.$lweb::cgi->reset.' '.$lweb::cgi->submit(-name => 'button', -value => 'Do not save'));
    #&Out::add('<hr size=1>');
    &Out::add('</td></tr></table>');
    &Out::add('</form>');
    #&Out::add($lweb::cgi->endform);

    &Out::add(&lweb::html_bottom_user_page(""));
    &Out::send;
}


sub user_join2 {

    &lweb::RetrieveListLogo;
    my %ThisAttribs;

    $ThisAttribs{'MemberID'} = $lweb::cgi->param('MemberID');
    $ThisAttribs{'FullName'} = $lweb::cgi->param('FullName');
    $ThisAttribs{'EmailAddr'} = $lweb::cgi->param('EmailAddr');
    $ThisAttribs{'Password'} = $lweb::cgi->param('Password');

    my $this_list_name = $lweb::cgi->param('list');
    $ThisAttribs{'List'} = $this_list_name;
    $NameReqd = $lweb::cgi->param('name_reqd');
    $PasswdReqd = $lweb::cgi->param('pass_reqd');

    $ThisAttribs{'MemberType'} = 'normal';
    $ThisAttribs{'SubType'} = $lweb::cgi->param('SubType');
    if (length($ThisAttribs{'SubType'}) == 0) {
        $ThisAttribs{'SubType'} = 'mail';
    }

    $ThisAttribs{'ReceiveAck'} = $lweb::cgi->param('ReceiveAck');
    $ThisAttribs{'NoRepro'} = $lweb::cgi->param('NoRepro');

    if ($lweb::cgi->param('button') ne 'Save') {
        if ($lweb::cgi->param('user_context') eq 'create') {
            if (length($lweb::cgi->param('return')) > 0) {
                &lweb::send_user1_conf_page("Ok, your membership was not saved.", " ", $lweb::cgi->param('return'));
            }
            else {
                &lweb::list;
            }
            return;
        }
        elsif ($lweb::cgi->param('user_context') eq 'edit') {
            &lweb::user1;
            return;
        }
        else {
            &lweb::send_user_conf_page('Unknown context!');
            return;
        }
    }
    else {

        my $join_page = &lweb::HrefThisScript.'?join='.$lweb::cgi->param('list');
        #if ((length($ThisAttribs{'FullName'}) < 1) || (length($ThisAttribs{'EmailAddr'}) < 1)) {
        if (length($ThisAttribs{'EmailAddr'}) < 1) {
            &lweb::send_user_conf_page('Sorry, but you did not provide an email address.<p>The "Email Address" field must be filled in.', "Please go back to the previous page and enter this information.", $join_page);
            return;
        }

        if (($NameReqd == 2) && (length($ThisAttribs{'FullName'}) < 1)) {
            &lweb::send_user_conf_page('Sorry, but you did not provide your full name.<p>The "Name" field must be filled in.', "Please go back to the previous page and enter this information.", $join_page);
            return;
        }

        if (($PasswdReqd == 2) && (length($ThisAttribs{'Password'}) < 1)) {
            &lweb::send_user_conf_page('Sorry, but you did not pick a password.<p>The "Password" field must be filled in.', "Please go back to the previous page and enter this information.", $join_page);
            return;
        }

        if ($ThisAttribs{'Password'} ne $lweb::cgi->param('Password2')) {
            &lweb::send_user_conf_page('Your "password" and "confirm password"<br>entries do not match.', "Please go back to the previous page and enter these fields.", $join_page);
            return;
        }

        # check the email address to make sure that it appears valid
        &lweb::message($ThisAttribs{'EmailAddr'});
        my $tmpEmail = &lweb::CheckEmailAddress($ThisAttribs{'EmailAddr'});
        if (length($tmpEmail) < 1) {
            # check to see if they put a valid email address in the name field
            my $tmpEmail2 = &lweb::CheckEmailAddress($ThisAttribs{'FullName'});
            if (length($tmpEmail2) < 1) {
                &lweb::send_user_conf_page('The email address you entered: <i>'.$ThisAttribs{'EmailAddr'}.'</i><br>does not appear to be a valid email address.', "Please go back to the previous page and enter a valid email address.", $join_page);
                return;
            }
            else {
                # they reversed the name/email fields, so reverse them back for them
                $tmp1 = $ThisAttribs{'EmailAddr'};
                $tmp2 = $ThisAttribs{'FullName'};
                $ThisAttribs{'FullName'} = $tmp1;
                $ThisAttribs{'EmailAddr'} = $tmp2;
            }
        }
        else {
            $ThisAttribs{'EmailAddr'} = $tmpEmail;
        }
        &lweb::message($ThisAttribs{'EmailAddr'});
        

        if ($lweb::cgi->param('user_context') eq 'create') {

            %ListAttribs = &lyris::ListAttribs ( $lweb::cgi->param('list') );
            if (($ListAttribs{"Security"} eq 'password') && (uc($ListAttribs{"SubPasswd"}) ne uc($lweb::cgi->param('SubPasswd')))) {
                &lweb::send_user_conf_page('Sorry, you must know the new member <br>password in order to join.', "Please go back to the previous page and enter the list password.", $join_page);
                return;
            }

            if ($ListAttribs{"Security"} eq 'private') {
                $ThisAttribs{'MemberType'} = 'private';
            }

            # do not do any name checking
            #my $check_result;
            #%check_result = &lyris::MemberAttNameList ( $ThisAttribs{'FullName'}, $ThisAttribs{'List'} );
            #if (keys(%check_result) > 0) {
            #    &lweb::send_user_conf_page('Sorry, someone named '.$ThisAttribs{'FullName'}.' is <br>already on this mailing list.', "Please go back to the previous page and change your name.<p>Or, press button to:");
            #    return;
            #}

            $ThisAttribs{'NumAppNeed'} = $ListAttribs{'ApproveNum'};

            my $check_result2;
            %check_result = &lyris::MemberAttEmailList ( $ThisAttribs{'EmailAddr'}, $ThisAttribs{'List'} );
            if (keys(%check_result) > 0) {
                &lweb::send_user_conf_page('Sorry, but "'.$check_result{'EmailAddr'}.'"<br>is already on this mailing list.', "Please go back to the previous page and change your email address.", $join_page);
                return;
            }

            # check to make sure that they aren't a banned user
            $banned_string = $ListAttribs{'Banned'};
            if (length($banned_string) > 0) {
                @banned = split(/[\n\r]/, $banned_string);
                $name_and_email = $ThisAttribs{'FullName'} . " " . $ThisAttribs{'EmailAddr'};
                &lyris::DisplayArray(@banned);
                foreach $banned_check(@banned) {
                    if (substr($banned_check, 0, 1) eq '~') {
                        if (index($name_and_email, substr($banned_check, 1)) == -1) {
                            &lweb::send_user_conf_page("Sorry, but you are not allowed to join ".$lweb::cgi->param('list'), " ", $lweb::cgi->param('return'));
                            return;
                        }
                    }
                    else {
                        if (index($name_and_email, $banned_check) > -1) {
                            &lweb::send_user_conf_page("Sorry, but you are not allowed to join ".$lweb::cgi->param('list'), " ", $lweb::cgi->param('return'));
                            return;
                        }
                    }
                }
            }

            # if the list is private then confirmation is not used
            #if (($ListAttribs{'NoConfirm'} eq 'T') || ($ListAttribs{"Security"} eq 'private')) {
            if (($ListAttribs{'NoConfirm'} eq 'T') && ($ListAttribs{"Security"} ne 'private')) {

                my $delete_result;
                my $save_result;
                $member_id = &lyris::MemberCreate(%ThisAttribs);

                if ($member_id > 0) {
                    $lweb::cgi->param('login_name', $lweb::cgi->param('EmailAddr'));
                    $lweb::cgi->param('login_password', $lweb::cgi->param('Password'));

                    # if there is a hello document, then mail it to them
                    if (length($ListAttribs{"Hello"}) > 0) {
                        $OutAttribs{'To'} = "lyris";
                        $OutAttribs{'HdrTo'} = "lyris";
                        #$OutAttribs{'Type'} = "o";
                        $OutAttribs{'List'} = $lweb::cgi->param('list');
                        $OutAttribs{'Body'} = "";
                        $OutAttribs{'HdrSubject'} = "get ".$lweb::cgi->param('list')." hello";
                        $OutAttribs{'HdrAll'} = "From: ".$ThisAttribs{'EmailAddr'}."\nTo: lyris\nSubject: get ".$lweb::cgi->param('list')." hello";
                        $OutAttribs{'Status'} = 'new';
                        $OutAttribs{'HdrFrom'} = $ThisAttribs{'EmailAddr'};
                        $OutAttribs{'HdrFromSpc'} = $ThisAttribs{'EmailAddr'};

                        $message_id = &lyris::InMailCreate(%OutAttribs);
                    }
                    &lweb::send_user1_conf_page("You are now a member of ".$lweb::cgi->param('list'), " ", $lweb::cgi->param('return'));
                }
                else {
                    &lweb::send_user_conf_page('Save failed!', "It is likely that this Lyris Server has reached the maximum<br>number of members allowed for its price category.<p>The owner of this Lyris Server will need to purchase<br>a larger serial number in order for you to join.");
                }
                return;
            }
            else {
            # confirm is on, so we send a subscribe request on behalf of this person and tell them that they will need to confirm their membership
                $OutAttribs{'To'} = "lyris";
                $OutAttribs{'HdrTo'} = "lyris";
                $OutAttribs{'Type'} = "unknown";

                my @passwords = split(/ /,$ThisAttribs{'Password'});

                if ($ListAttribs{"Security"} eq 'password') {
                    $pass_phrase = " ".$ListAttribs{"SubPasswd"};
                }

                $OutAttribs{'Body'} = "subscribe ".$lweb::cgi->param('list')."$pass_phrase\nset ".$lweb::cgi->param('list')." quiet ".$ThisAttribs{'SubType'};

                if (length($passwords[0]) > 0) {
                    $OutAttribs{'Body'} .= " pw=".$passwords[0];
                }

                if ($ThisAttribs{'ReceiveAck'} eq 'T') {
                    $OutAttribs{'Body'} .= " ack";
                }
                else {
                    $OutAttribs{'Body'} .= " noack";
                }

                if ($ThisAttribs{'NoRepro'} eq 'T') {
                    $OutAttribs{'Body'} .= " norepro";
                }
                else {
                    $OutAttribs{'Body'} .= " repro";
                }

                $OutAttribs{'Body'} .= "\n";

                $OutAttribs{'HdrSubject'} = "";
                $OutAttribs{'HdrAll'} = "To: lyris\nSubject: ";

                if (length($ThisAttribs{'FullName'})> 0) {
                    $OutAttribs{'HdrAll'} .= "\nFrom: ".$ThisAttribs{'EmailAddr'}." (".$ThisAttribs{'FullName'}.")";
                }
                else {
                    $OutAttribs{'HdrAll'} .= "\nFrom: ".$ThisAttribs{'EmailAddr'};
                }

                $OutAttribs{'Status'} = 'new';
                $OutAttribs{'HdrFrom'} = $ThisAttribs{'EmailAddr'};
                $OutAttribs{'HdrFromSpc'} = $ThisAttribs{'EmailAddr'};

                $message_id = &lyris::InMailCreate(%OutAttribs);
                if ($ListAttribs{"Security"} eq 'private') {
                    &lweb::send_user_conf_page('Your join request has been saved.', "An administrator will now need to approve you.", $lweb::cgi->param('return'));
                }
                else {
                    &lweb::send_user_conf_page('Membership information saved.<br>Confirmation message sent.', "This mailing list is set up to confirm that new members can<br>be reached at their email address.<p>A confirmation message has been sent by email to the<br>email address you gave: ".$ThisAttribs{'EmailAddr'}.".<p>\nWhen you reply to this message and confirm your membership<br>you will become a full member of this mailing list.<p>Until you confirm, you will not have access to this mailing list.", $lweb::cgi->param('return'));
                }
            }
        }
        elsif ($lweb::cgi->param('user_context') eq 'edit') {
            $lweb::cgi->param('login_name', $lweb::cgi->param('FullName'));
            $lweb::cgi->param('login_password', $lweb::cgi->param('Password'));
            my $delete_result;
            my $save_result;

            undef %member_attribs;
            # first load all the member settings
            %member_attribs = &lyris::MemberAttribs($ThisAttribs{'MemberID'});

            # then, change just the fields which changed
            foreach $key(keys(%ThisAttribs)) {
                $member_attribs{$key} = $ThisAttribs{$key};
            }

            $save_result = &lyris::MemberUpdate(%member_attribs);

            if ($save_result eq '1') {
                &lweb::send_user1_conf_page("Updated.");
            }
            else {
                &lweb::send_user_conf_page('Update failed!', &lweb::html_bug_report);
            }
            return;
        }
        else {
            &lweb::send_user_conf_page('Unknown command!', &lweb::html_bug_report);
        }

    }
}

sub user1 {

    if (length($lweb::cgi->param('visit')) > 0) {
        my $list = $lweb::cgi->param('visit');
        $lweb::cgi->param('list', $list);

        my %ListAttrib = &lyris::ListAttribs ( $lweb::cgi->param('list') );

        if (length($ListAttrib{'Name'}) < 1) {
            &lweb::send_generic_conf_page('No mailing list exists with the name "'.$lweb::cgi->param('list').'"');
            return;
        }

        if ($ListAttrib{'Visitors'} ne 'T') {
            &lweb::send_generic_conf_page('Sorry, but visitors are not allowed on "'.$lweb::cgi->param('list').'"');
            return;
        }

        my $site = &lweb::ListSiteLookup($list);
        $lweb::cgi->param('site', $site);

        my $list_gif = $ListAttrib{'URLLogo'};
        $lweb::cgi->param('list_gif', $list_gif);
        my $list_url = $ListAttrib{'URLList'};
        $lweb::cgi->param('list_url', $list_url);

        $lweb::cgi->param('login_id', '-1');
    }

    $lweb::cgi->param('list_gif', '');
    &lweb::RetrieveListLogo;

    if (length($lweb::cgi->param('login_id')) < 1) {
        my $login_name = $lweb::cgi->param('login_name');
        $lweb::cgi->param('login_name', $login_name);
        my $login_password = $lweb::cgi->param('login_password');
        $lweb::cgi->param('login_password', $login_password);

        my $MemberID;
        $MemberID = &lyris::MemberLogin ( $lweb::cgi->param('list'), $lweb::cgi->param('login_name'), $lweb::cgi->param('login_password') );
        if ($MemberID < 1) {

            my %ThisPerson = &lyris::PeopleAttribs ( $lweb::cgi->param('login_name'));

            if (length($ThisPerson{'Name'}) > 0) {
                if (&lweb::Trim($ThisPerson{'Password'}) eq &lweb::Trim($lweb::cgi->param('login_password'))) {
                    my $ok = 0;

                    # if server admin, then can visit all lists
                    if ($ThisPerson{'ServerAdm'} eq 'T') {
                        $ok = 1;
                    }
                    # if site admin, then can visit all lists in their site
                    if ($ThisPerson{'SiteAdmin'} eq 'T') {
                        if (index($ThisPerson{'WhatSites'},  $lweb::cgi->param('site')) > -1) {
                            $ok = 1;
                        }
                    }

                    if ($ok == 1) {
                        &Out::new_page('Administrator Visit');
                        &Out::add('<center>');
                        &Out::add(&lweb::html_list_logo);
                        &Out::add('<p>');
                        &Out::add(&lweb::html_top_user('Administrator Visit'));

                        &Out::add(&lweb::href_this_bookmark);
                        &Out::add('<table border="0"><tr><td>');
                        &Out::add('You are not a member of this mailing list. However, because<br>you are an administrator, you are allowed to <i>visit</i> this mailing list.<p>In order receive full rights to this mailing list, you will need to<br>join the mailing list, just as other people have to.<p>');

                        &Out::add(&lweb::html_save_common_fields);
                        $lweb::cgi->param('login_id', '-1');
                        &Out::add($lweb::cgi->hidden(-name => 'login_id'));
                        $lweb::cgi->param('page', 'user1');
                        &Out::add($lweb::cgi->hidden(-name => 'page'));
                        &Out::add('<dd>');
                        &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Visit '.$lweb::cgi->param('list')));

                        &Out::add('</td></tr><tr><td>');
                        &Out::add('</td></tr>');
                        &Out::add('</table>');
                        &Out::add('</form>');
                        &Out::add(&lweb::html_bottom_user_page(""));
                        &Out::send;
                        return;


                    }
                }
            }


            &lweb::send_user_conf_page('Sorry, but your name or password was not valid.');
            return;
        }
        else {
            $lweb::cgi->param('login_id', $MemberID);
        }

        # clear the posting security setting so that it is looked up
        #$lweb::cgi->param('posting', '');
    }

    my %UserAttribs;
    if (length($lweb::cgi->param('member_type')) < 1) {
        my $ThisType;
        if ($UserAttribs{"MemberID"} < 1) {
            %UserAttribs = &lyris::MemberAttribs ( $lweb::cgi->param('login_id') );
            $ThisType = $UserAttribs{"MemberType"};
        }
        else {
            $ThisType = $lweb::cgi->param('member_type');
        }

        if ($ThisType eq 'private') {
            &lweb::send_user_conf_page('Your membership to this mailing list<br>has not yet been approved.');
            return;
        }

        if ($ThisType eq 'held') {
            $UserAttribs{'MemberType'} = "normal";
            $save_result = &lyris::MemberUpdate(%UserAttribs);

            &Out::new_page('Information');
            &Out::add('<center>');
            &Out::add(&lweb::html_list_logo);
            &Out::add('</center>');
            &Out::add(&lweb::html_top_server_admin('Information'));
            &Out::add('<table border="0"><tr><td>');
            &Out::add(&lweb::FormToGoSomeplace(" Ok ", 'user1', '<b>Your membership to this mailing list was "on hold".</b><p> This means that you were not receiving any mail from the list.<br>You were on hold because your email address was rejecting<br>mail that was sent to it.<p>Your membership has now been returned to "normal".  You may<br>want to check your settings to make sure that a correct<br>email address is listed.<p>'));
            &Out::add('</td></tr><tr><td></td></tr>');
            &Out::add('</table>');
            &Out::add(&lweb::html_bottom_server_admin(""));
            &Out::send;
            return;
        }

        if ($ThisType eq 'expired') {
            &lweb::send_user_conf_page('Sorry, but your membership to this<br>mailing list has expired.');
            return;
        }

        if ($ThisType eq 'confirm') {
                my $title;
                my $subtitle;
                my $subtitle2;
            
                $title = "You have not yet confirmed your membership.";
                $subtitle = 'Until you confirm, you will not have access to this mailing list.<p>';
                $subtitle .= 'A confirmation message was previously sent to the email address<br>you gave: ';
                $subtitle .= $UserAttribs{'EmailAddr'}.'.<p>When you reply to that message and confirm your membership<br>';
                $subtitle .= 'you will become a full member of this mailing list.<p>';


                &Out::new_page('Sorry');
                &Out::add('<!-- start of generic user message page --><center>');
                &Out::add(&lweb::html_list_logo);
            
                &Out::add(&lweb::html_top_user('Sorry'));
            
                &Out::add('<table border="0"><tr><td>');
                &Out::add('<h3>'.$title.'</h3>');
                &Out::add($subtitle.'<p>');

                &Out::add(&lweb::href_this_bookmark_member);
                &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Go to the home page'));
                &Out::add(&lweb::html_save_common_fields);
                $lweb::cgi->param('page', 'home');
                &Out::add($lweb::cgi->hidden(-name => 'page'));
                &Out::add('</form>');

                $subtitle2 = '<hr>You also have the option of joining again, so that you<br>';
                $subtitle2 .= 'receive a new confirmation message that you can reply to.<p>';
                &Out::add($subtitle2.'<p>');

                &Out::add(&lweb::href_this_bookmark_member);
                &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Join Again'));
                #$lweb::cgi->param('page', 'home');
                $lweb::cgi->param('page', 'user_join');
                $lweb::cgi->param('user_context', 'resub');
                &Out::add(&lweb::html_save_common_fields);
                #&Out::add($lweb::cgi->hidden(-name => 'page'));
                &Out::add($lweb::cgi->hidden(-name => 'page'));
                &Out::add($lweb::cgi->hidden(-name => 'user_context'));
                &Out::add('</form>');

                &Out::add('</td></tr><tr><td></td></tr>');
                &Out::add('</table>');
                #&Out::add($lweb::cgi->endform);
                &Out::add(&lweb::html_bottom_user_page(""));
                &Out::add('<!-- end of generic user message page -->');
                &Out::add('</center>');
                &Out::send;
            
            #&lweb::send_user_conf_page('You have not yet confirmed your membership.');
            return;
        }

        $lweb::cgi->param('member_type', $ThisType);
    }


    if (length($lweb::cgi->param('posting')) < 1) {
        if ($UserAttribs{"MemberID"} < 1) {
            %UserAttribs = &lyris::MemberAttribs ( $lweb::cgi->param('login_id') );
        }

        # if they're a visitor, don't show posting buttons
        if ($UserAttribs{"MemberID"} < 1) {
            $lweb::cgi->param('posting', 'F');
        }
        else {
            $lweb::cgi->param('posting', 'T');
        }

        # if this list is posting by admins only, then don't show posting buttons unless they're an admin
        my %ListAttribs = &lyris::ListAttribs ( $lweb::cgi->param('list') );
        if (($ListAttribs{"AdminSend"} eq 'T') && ($UserAttribs{"IsListAdm"} ne 'T')) {
            $lweb::cgi->param('posting', 'F');
        }

        # save whether they are an admin or not
        if ($UserAttribs{"IsListAdm"} eq 'T') {
            $lweb::cgi->param('list_admin', 'T');
        }
        else {
            $lweb::cgi->param('list_admin', 'F');
        }
    }


    &Out::new_page($lweb::cgi->param('list').' menu');
    &Out::add(&lweb::html_top_list_admin($lweb::cgi->param('list').' menu'));
    #&Out::add(&lweb::html_top_user($lweb::cgi->param('list').' menu'));

    &Out::add('<table border="0"><tr><td>');
    #&Out::add('<h3>These commands are available:</h3>');

    if ($lweb::cgi->param('list_no_archive') ne 'T') {
        #&Out::add('<dl><dd>');
        &Out::add(&lweb::href_this_bookmark_member);
        &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Read Messages'));
        &Out::add(&lweb::html_save_common_fields);
        $lweb::cgi->param('page', 'user_read1');
        &Out::add($lweb::cgi->hidden(-name => 'page'));
        &Out::add('</form>');
        #&Out::add('</dl></td></tr>');
        #&Out::add('</tr>');
    }

    if ($lweb::cgi->param('login_id') > 0) {

        if ($lweb::cgi->param('posting') eq 'T') {
            #&Out::add('<tr><td>');
            &Out::add(&lweb::href_this_bookmark_member);
            &Out::add(&lweb::html_save_common_fields);
            $lweb::cgi->param('contrib_context', 'new');
            &Out::add($lweb::cgi->hidden(-name => 'contrib_context'));
            $lweb::cgi->param('page', 'user_contrib');
            &Out::add($lweb::cgi->hidden(-name => 'page'));
            &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Create a New Message'));
            &Out::add('</form>');
            #&Out::add($lweb::cgi->endform);
            #&Out::add('</td></tr>');
        }

        #&Out::add('<tr><td>');
        &Out::add(&lweb::href_this_bookmark_member);
        &Out::add(&lweb::html_save_common_fields);
        $lweb::cgi->param('user_context', 'edit');
        &Out::add($lweb::cgi->hidden(-name => 'user_context'));
        $lweb::cgi->param('page', 'user_join');
        &Out::add($lweb::cgi->hidden(-name => 'page'));
        &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Your Settings'));
        &Out::add('</form>');
        #&Out::add($lweb::cgi->endform);
        #&Out::add('</td></tr>');

        #&Out::add('<tr><td>');
        &Out::add(&lweb::href_this_bookmark_member);
        &Out::add(&lweb::html_save_common_fields);
        $lweb::cgi->param('page', 'user_leave1');
        &Out::add($lweb::cgi->hidden(-name => 'page'));
        &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Leave (unsubscribe)'));
        &Out::add('</form>');
        #&Out::add($lweb::cgi->endform);
        #&Out::add('</td></tr>');
    }

    if ($lweb::cgi->param('list_admin') eq 'T') {
        #&Out::add('<tr><td>');
        &Out::add(&lweb::href_this_bookmark_member);
        &Out::add(&lweb::html_save_common_fields);
        $lweb::cgi->param('page', 'list_admin2');
        &Out::add($lweb::cgi->hidden(-name => 'page'));
        &Out::add($lweb::cgi->submit(-name => 'button', -value => 'List Admin'));
        &Out::add('</form>');
        #&Out::add($lweb::cgi->endform);
        #&Out::add('</td></tr>');
    }

    #disabled until this page does something useful
    #&Out::add('<tr><td><dl><dd>');
    #&Out::add(&lweb::href_this_bookmark_member);
    #&Out::add(&lweb::html_save_common_fields);
    #$lweb::cgi->param('info_context', 'subscriber');
    #&Out::add($lweb::cgi->hidden(-name => 'info_context'));
    #$lweb::cgi->param('page', 'user_info');
    #&Out::add($lweb::cgi->hidden(-name => 'page'));
    #&Out::add($lweb::cgi->submit(-name => 'button', -value => 'About This List'));
    #&Out::add('</form>');
    #&Out::add('</dl></td></tr>');

    if (($lweb::cgi->param('list_no_search') ne 'T') && ($lweb::cgi->param('list_no_archive') ne 'T')) {
        #&Out::add('<tr><td>');
        &Out::add(&lweb::href_this_bookmark_member);
        &Out::add(&lweb::html_save_common_fields);
        $lweb::cgi->param('page', 'user_read1');
        &Out::add($lweb::cgi->hidden(-name => 'page'));
        $lweb::cgi->param('search_which', 'any');
        &Out::add($lweb::cgi->hidden(-name => 'search_which'));
        $lweb::cgi->param('search_what', 'all');
        &Out::add($lweb::cgi->hidden(-name => 'search_what'));
        $lweb::cgi->param('button', 'Search');
        &Out::add($lweb::cgi->hidden(-name => 'button'));
        #&Out::add('<dl><dd>');
        &Out::add($lweb::cgi->textfield(-name => 'search_words', -size => 20, -maxlength => 200));
        &Out::add($lweb::cgi->submit(-name => 'button2', -value => 'Search'));
        #&Out::add('</dl>');
        &Out::add('</form>');
        #&Out::add('<br>');
        #&Out::add('</td></tr>');
    }

    &Out::add('</td></tr>');
    &Out::add('</table>');
    &Out::add(&lweb::html_bottom_user_page(""));
    &Out::send;
}


sub user_leave1 {

    &lweb::RetrieveSiteLogo;

    &Out::new_page('Leave');
    &Out::add(&lweb::html_header);
    &Out::add('<center>');
    &Out::add(&lweb::html_list_logo);
    &Out::add(&lweb::html_top_user('Leave'));

    &Out::add(&lweb::href_this_bookmark_member);
    &Out::add('<table border="0"><tr><td>');
    &Out::add('<h3>Are you sure you want to permanently leave?</h3>');
    &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Leave'));
    &Out::add('<p>');
    &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Do Not Leave'));
    &Out::add(&lweb::html_save_common_fields);
    $lweb::cgi->param('page', 'user_leave2');
    &Out::add($lweb::cgi->hidden(-name => 'page'));
    &Out::add('</td></tr>');
    &Out::add('</table>');
    &Out::add('</form>');
    #&Out::add($lweb::cgi->endform);
    &Out::add(&lweb::html_bottom_user_page(""));
    &Out::send;
    return;
}

sub user_leave2 {

    &lweb::RetrieveListLogo;

    if ($lweb::cgi->param('button') ne 'Leave') {
        &lweb::user1;
    }
    else {
        my $check_result;
        $check_result = &lyris::MemberDelete( $lweb::cgi->param('login_id') );
        if ($check_result == 1) {
            &lweb::send_user_conf_page('You have successfully <br>been removed from this list');
        }
        else {
            &lweb::send_user_conf_page('Delete failed!', &lweb::html_bug_report);
        }
    return;
    }
}

       
sub stats_send {
    &lweb::RetrieveSiteLogo;
        
    &Out::new_page("Mail Delivery Statistics");
    &Out::add(&lweb::html_top_list_admin("Mail Delivery Statistics"));
    
    my $previous_elapsed;
    my $previous_sent;
    my $previous_failed;
    my $previous_bytes;

    my $speed = &lyris::StatsMailSend();

    my %elapsed_to_time;
    my %elapsed_to_date;
    my %elapsed_diff_by_elapsed;
    my %sent_by_elapsed;
    my %failed_by_elapsed;
    my %all_by_elapsed;
    my %bytes_by_elapsed;
    my %threads_by_elapsed;
    my @all_elapsed;
    
    &Out::add('<table border="0"><tr><td>');
    my @parts = split(/\n/, $speed);
    
    my $first = 1;
    foreach $part (@parts) {
        $part =~ /(\d\d\/\d\d\/\d\d) (\d\d:\d\d):[^ ]+; (\d+) seconds; (\d+) sent; (\d+) failed; (\d+) kbytes; (\d+) threads;/;
        
        my $thisdate = $1;                          
        my $thistime = $2;                          
        my $elapsed = $3;
        my $sent = $4;                          
        my $failed = $5;                          
        my $bytes = $6;                          
        my $threads = $7; 
        
        my $this_elapsed = $elapsed - $previous_elapsed;
        my $this_sent = $sent - $previous_sent;
        my $this_failed = $failed - $previous_failed;
        my $this_bytes = $bytes - $previous_bytes;
        
        if ($this_elapsed == 0) {
            my $this_elapsed = 1;
        };
        
        if ($first != 1) {
            # store the values into structures
            $elapsed_to_time{$elapsed} = $thistime;
            $elapsed_to_date{$elapsed} = $thisdate;
            $elapsed_diff_by_elapsed{$elapsed} = $this_elapsed;
            $sent_by_elapsed{$elapsed} = $this_sent;
            $failed_by_elapsed{$elapsed} = $this_failed;
            $all_by_elapsed{$elapsed} = ($this_failed + $this_sent);
            $bytes_by_elapsed{$elapsed} = $this_bytes;
            $threads_by_elapsed{$elapsed} = $threads;
            push (@all_elapsed, $elapsed);
        };
        
        if ($first == 1) {
            $first = 0;
        };
        
        $previous_elapsed = $elapsed;
        $previous_sent = $sent;
        $previous_failed = $failed;
        $previous_bytes = $bytes;
    }
    
    my $max_sent = &lweb::max_assoc(%sent_by_elapsed);
    my $max_failed = &lweb::max_assoc(%failed_by_elapsed);
    my $max_bytes = &lweb::max_assoc(%bytes_by_elapsed);
    my $max_threads = &lweb::max_assoc(%threads_by_elapsed);
    my $max_all = &lweb::max_assoc(%all_by_elapsed);
    
    my $sent;
    my $failed;
    my $bytes;
    my $threads;
    my $all_sent;

    undef $sent;
    undef $failed;
    undef $bytes;
    undef $threads;
    undef $all_sent;

    my $perc;
    my $this_diff;
    foreach $elapsed(reverse @all_elapsed) {
        $thistime = $elapsed_to_date{$elapsed}." ".$elapsed_to_time{$elapsed};

        $this_diff = $elapsed_diff_by_elapsed{$elapsed};
        if ($this_diff == 0) {
            $this_diff = 1;
        }
        
        $perc = (&lweb::percentage(($all_by_elapsed{$elapsed}), $max_all));
        $num = int(100*(($all_by_elapsed{$elapsed}*60)/$this_diff))/100;
        $all_sent .= "<tr><td><font size=-1>$thistime</font></td><td bgcolor=blue colspan=".$perc."><FONT SIZE=-1><br></font></td><td colspan=".(100-$perc)."><font size=-1>$num</font></td></tr>\n";
        
        $perc = (&lweb::percentage(($sent_by_elapsed{$elapsed}), $max_sent));
        $num = int(100*(($sent_by_elapsed{$elapsed}*60)/$this_diff))/100;
        $sent .= "<tr><td><font size=-1>$thistime</font></td><td bgcolor=blue colspan=".$perc."><FONT SIZE=-1><br></font></td><td colspan=".(100-$perc)."><font size=-1>$num</font></td></tr>\n";
        
        $perc = (&lweb::percentage(($failed_by_elapsed{$elapsed}), $max_failed));
        $num = int(100*(($failed_by_elapsed{$elapsed}*60)/$this_diff))/100;
        $failed .= "<tr><td><font size=-1>$thistime</font></td><td bgcolor=blue colspan=".$perc."><FONT SIZE=-1><br></font></td><td colspan=".(100-$perc)."><font size=-1>$num</font></td></tr>\n";
        
        $perc = (&lweb::percentage(($bytes_by_elapsed{$elapsed}), $max_bytes));
        $num = int(100*(($bytes_by_elapsed{$elapsed}*60)/$this_diff))/100;
        $bytes .= "<tr><td><font size=-1>$thistime</font></td><td bgcolor=blue colspan=".$perc."><FONT SIZE=-1><br></font></td><td colspan=".(100-$perc)."><font size=-1>".$num."k</font></td></tr>\n";
    
        #$perc = (&lweb::percentage(($threads_by_elapsed{$elapsed}), $max_all));
        #$num = int(($threads_by_elapsed{$elapsed}*60)/$this_diff);
        #$threads .= "<tr><td><font size=-1>$thistime</font></td><td bgcolor=blue colspan=".$perc."><FONT SIZE=-1><br></font></td><td colspan=".(100-$perc)."><font size=-1>$num $perc</font></td></tr>\n";
    }
    
    #$sent =~ s/\n/<br>/g;
    #$failed =~ s/\n/<br>/g;
    #$bytes =~ s/\n/<br>/g;
    #$threads =~ s/\n/<br>/g;
    #$all_sent =~ s/\n/<br>/g;

    
    if (length($all_sent) == 0) {
        &Out::add("<b>No mail statistics have currently been gathered.</b><br>");
    }
    else {
        &Out::add("<b>Messages attempted per minute:</b><br>");
        &Out::add("<TABLE bgcolor=\"#ffffef\" cellspacing=0 BORDER=1>");
        &Out::add("<tr><td><TABLE cellspacing=1 BORDER=0>");
        &Out::add("$all_sent");
        &Out::add("</td></tr></table>");
        &Out::add("</table>");
        
        &Out::add("<p><b>Messages successfully delivered per minute:</b>");
        &Out::add("<TABLE bgcolor=\"#ffffef\" cellspacing=0 BORDER=1>");
        &Out::add("<tr><td><TABLE cellspacing=1 BORDER=0>");
        &Out::add("$sent");
        &Out::add("</td></tr></table>");
        &Out::add("</table>");
        
        &Out::add("<p><b>Messages attempted but failed per minute:</b>");
        &Out::add("<TABLE bgcolor=\"#ffffef\" cellspacing=0 BORDER=1>");
        &Out::add("<tr><td><TABLE cellspacing=1 BORDER=0>");
        &Out::add("$failed");
        &Out::add("</td></tr></table>");
        &Out::add("</table>");
        
        &Out::add("<p><b>Kilobytes sent per minute:</b>");
        &Out::add("<TABLE bgcolor=\"#ffffef\" cellspacing=0 BORDER=1>");
        &Out::add("<tr><td><TABLE cellspacing=1 BORDER=0>");
        &Out::add("$bytes");
        &Out::add("</td></tr></table>");
        &Out::add("</table>");
    }
        
    #&Out::add("<p><b>Number of active SMTP delivery sessions:</b>");
    #&Out::add("$threads");
    #&Out::add("</table>");
    
    #$speed =~ s/\n/<br>/g;
    #&Out::add("<p><b>Detailed log:</b>");
    #&Out::add("<TABLE bgcolor=\"#ffffef\" cellspacing=0 BORDER=1>");
    #&Out::add("<tr><td><TABLE cellspacing=1 BORDER=0>");
    #&Out::add("<font size=-1>$speed</font>");
    #&Out::add("</td></tr></table>");
    #&Out::add("</table>");

    
    &Out::add(&lweb::FormToGoSomeplace("Reload this page", 'stats_send', ''));
    &Out::add(&lweb::FormToGoSomeplace("Statistics", 'Statistics', ''));
    &Out::add(&lweb::FormToGoSomeplace("Server Admin", 'Server Admin', ''));
    
    &Out::add('</td></tr></table>');
    
    &Out::add(&lweb::html_bottom_list_admin(""));
    &Out::send;

}

sub max_assoc() {
    my %assoc = @_;
    my $maximum = 0;
    foreach $value(values %assoc) {
        if ($value > $maximum) {
            $maximum = $value;
        }
    }
    return $maximum;
}

sub percentage() {
#return 50;
    my $this = $_[0];
    my $max = $_[1];
    if ($max == 0) {
        return 0;
    }
    my $percentage = int(($this*100) / $max)/1;
    return $percentage;
}    
    
sub stats1 {

    &lweb::RetrieveSiteLogo;

    &Out::new_page('Statistics');
    &Out::add(&lweb::html_top_server_admin('Statistics'));
    
    $stats = &lyris::StatsAll;
    
    $stats =~ /since Lyris started: (.*)/;
    $secs = $1;
    
    $stats =~ /Mail bytes sent: (.*)/;
    $bytes = $1;
    
    $stats =~ /Mail messages successfully sent: (.*)/;
    $sent = $1;
    
    $stats =~ /not be sent: (.*)/;
    $notsent = $1;

    &Out::add('<table width=75% border="0"><tr><td>');
    &Out::add('<h3>Current Server Statistics:</h3>');
    $stats =~ s/\n/<br>/g;
    &Out::add("$stats");
    &Out::add('<p>');
    &Out::add(&lweb::href_this_bookmark);

    my $mess;
    
    if ($lweb::cgi->param('secs') > 0) {
        &Out::add('<hr><h3>Server Statistics Changes Since Last Reload:</h3>');
        $diff_secs = $secs - $lweb::cgi->param('secs');
        $diff_bytes = $bytes - $lweb::cgi->param('bytes');
        $diff_sent = $sent - $lweb::cgi->param('sent');
        $diff_notsent = $notsent - $lweb::cgi->param('notsent');
        
        $mess .= "Seconds elapsed since last reload: $diff_secs\n";
        $mess .= "Mail messages sent since last reload: $diff_sent\n";
        $mess .= "Mail messages failed attempts since last reload: $diff_notsent\n";
        
        $mess .= "Mail kbytes sent since last reload: ".int($diff_bytes/1024)."k\n";
    
        if ($diff_secs > 0) {
            $diff_bytes_per_sec = 0;
            $diff_sent_per_sec = 0;
            $diff_notsent_per_sec = 0;
            if ($diff_bytes > 0) {
                $diff_bytes_per_sec = ($diff_bytes / $diff_secs)*60;
            }
            if ($diff_sent > 0) {
                $diff_sent_per_sec = ($diff_sent / $diff_secs)*60;
            }
            if ($diff_notsent > 0) {
                $diff_notsent_per_sec = ($diff_notsent / $diff_secs)*60;
            }
            
            $total_diff_tries = $diff_sent_per_sec + $diff_notsent_per_sec;
            if ($diff_sent_per_sec > 0) {
                $perce_succ = int(($diff_sent_per_sec*100)/$total_diff_tries);
                $mess .= "Percentage of sends which are successful: ".$perce_succ."%\n";
            }
            
            if ($diff_notsent_per_sec > 0) {
                $perce_not_succ = int(($diff_notsent_per_sec*100)/$total_diff_tries);
                $mess .= "Percentage of sends which failed: ".$perce_not_succ."%\n";
            }
            
            $mess .= "\n";
            $mess .= "Mail messages sent per minute: ".int($diff_sent_per_sec)."\n";
            $mess .= "Mail messages sent per hour: ".int($diff_sent_per_sec*60)."\n";
            $mess .= "Mail messages failed attempts per minute: ".int($diff_notsent_per_sec)."\n";
            
            $mess .= "Mail kilobytes sent per minute: ".int($diff_bytes_per_sec)." kbytes/minute\n";
            $mess .= "Mail kilobytes sent per second: ".int($diff_bytes_per_sec/60)." kbytes/second\n";
        }
        
        $mess =~ s/\n/<br>/g;
        &Out::add("$mess<p>");
        
    }
    
    $lweb::cgi->param('secs', $secs);
    $lweb::cgi->param('bytes', $bytes);
    $lweb::cgi->param('sent', $sent);
    $lweb::cgi->param('notsent', $notsent);
    &Out::add($lweb::cgi->hidden(-name => 'secs'));
    &Out::add($lweb::cgi->hidden(-name => 'bytes'));
    &Out::add($lweb::cgi->hidden(-name => 'sent'));
    &Out::add($lweb::cgi->hidden(-name => 'notsent'));
   
    &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Reload this page'));
    $lweb::cgi->param('page', 'Statistics');
    &Out::add($lweb::cgi->hidden(-name => 'page'));
    &Out::add(&lweb::html_save_common_fields);
    &Out::add('</form>');
    
    &Out::add(&lweb::FormToGoSomeplace("Statistics about mail delivery speed ", 'stats_send', ''));
    
    &Out::add(&lweb::href_this_bookmark);
    &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Server Admin'));
    $lweb::cgi->param('page', 'Server Admin');
    &Out::add($lweb::cgi->hidden(-name => 'page'));
    &Out::add(&lweb::html_save_common_fields);
    &Out::add('</form>');
    
    &Out::add('</td></tr>');
    &Out::add('</table>');
    #&Out::add($lweb::cgi->endform);
    &Out::add(&lweb::html_bottom_server_admin(""));
    &Out::send;
    return;
}

sub server_shutdown1 {

    &lweb::RetrieveSiteLogo;

    &Out::new_page('Shutdown');
    &Out::add(&lweb::html_top_server_admin('Shutdown'));

    &Out::add(&lweb::href_this_bookmark);
    &Out::add('<table border="0"><tr><td>');
    &Out::add('<h3>Are you sure you want to completely<br>shutdown this Lyris server?</h3>');
    &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Shutdown'));
    &Out::add('<p>');
    &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Cancel'));
    &Out::add(&lweb::html_save_common_fields);
    $lweb::cgi->param('page', 'shutdown2');
    &Out::add($lweb::cgi->hidden(-name => 'page'));
    &Out::add('</td></tr>');
    &Out::add('</table>');
    &Out::add('</form>');
    #&Out::add($lweb::cgi->endform);
    &Out::add(&lweb::html_bottom_server_admin("ShutdownServer"));
    &Out::send;
    return;
}

sub server_shutdown2 {

    &lweb::RetrieveListLogo;

    if ($lweb::cgi->param('button') ne 'Shutdown') {
        &lweb::server_admin;
        return;
    }
    else {
        my $check_result;
        $check_result = &lyris::shutdown;
        if ($check_result == $lyris::error) {
            &Out::new_page('Shutdown');
            &Out::add(&lweb::html_top_generic('Shutdown'));
            &Out::add('<table border="0"><tr><td>');
            &Out::add('<h3>'.$_[0].'</h3>');
            &Out::add('<h3>Shutdown successful.</h3>');
            &Out::add('</td></tr><tr><td>');
            &Out::add('</td></tr>');
            &Out::add('</table>');
            &Out::add(&lweb::html_bottom_user_page(""));
            &Out::send;
            return;
        }
        else {
            &lweb::send_site_admin_conf_page('Server Shutdown did not succeed', &lweb::html_bug_report);
        }
    }
    return;
}


sub user_read1 {
    undef %messages;
    undef @message_keys;
    my $DirectionForward;
    my %messages1;
    my %messages2;
    my $size;
    my $disp_author;

    undef $FirstDate;
    undef $LastDate;


    #$top_message = "";

    $at_first = 0;
    $at_last = 0;

    if ($lweb::cgi->param('button') eq "Main Menu") {
        &lweb::user1;
        return;
    }
    elsif ($lweb::cgi->param('button') eq 'View Message') {
        &lweb::user_read2;
        return;
    }
    elsif ($lweb::cgi->param('button') eq 'Delete Selected Messages') {
        $counter = 0;
        $failed = 0;
        @messages_to_delete = $lweb::cgi->param('MessageID');
        foreach $message_id(@messages_to_delete) {
            $delete_result = &lyris::MessageDelete($message_id);

            if ($delete_result eq '1') {
                $counter++;
            }
            else {
                $failed++;
            }
        }
        #&lyris::DisplayArray(@messages_to_delete);
        $top_message = "<h2>Your $counter messages will be deleted shortly</h2>";
        if ($failed > 0) {
            $top_message = "<h3>Failed to delete $failed messages</h3>";
        }
    }
    elsif ($lweb::cgi->param('button') eq 'Create New Message') {
        $cgi->param('contrib_context', 'new');
        &lweb::user_contrib;
        return;
    }

    $DirectionForward = 1;

    if ((length($lweb::cgi->param('date_start') < 1)) || length($lweb::cgi->param('date_end') < 1)) {
        my ($date_start, $date_end) = &lyris::MessageDates($lweb::cgi->param('list'));
        $lweb::cgi->param('date_start', $date_start);
        $lweb::cgi->param('date_end', $date_end);
    }

    &lweb::RetrieveListLogo;
    my $IsAtExtremity = 0;

    if ($lweb::cgi->param('DisplayAtOnce') < 1) {
        $lweb::cgi->param('DisplayAtOnce', 200);
    }

    my $tmpPos;
    if ($lweb::cgi->param('button') eq 'Jump Backward') {
        #%messages = &lyris::MessageFetchAroundText ( $lweb::cgi->param('list'), $lweb::cgi->param('MessageID'), $lweb::cgi->param('Jump'), $lweb::cgi->param('DisplayAtOnce'), TRUE);
        %messages = &lyris::MessageFetchAroundText ( $lweb::cgi->param('list'), $lweb::cgi->param('end_pos'), $lweb::cgi->param('Jump'), $lweb::cgi->param('DisplayAtOnce'), TRUE);
        #&lyris::DisplayAssoc(%messages);
        #%messages = &lyris::MessageFetchAroundText ( $lweb::cgi->param('list'), $lweb::cgi->param('start_pos'), $lweb::cgi->param('Jump'), $lweb::cgi->param('DisplayAtOnce'), FALSE);
        &lweb::OrganizeMessages();
        $DirectionForward = 0;

    }
    elsif ($lweb::cgi->param('button') eq 'Jump Forward') {
        %messages = &lyris::MessageFetchAroundText ( $lweb::cgi->param('list'), $lweb::cgi->param('start_pos'), $lweb::cgi->param('Jump'), $lweb::cgi->param('DisplayAtOnce'), FALSE);
        #&lyris::DisplayAssoc(%messages);
        #%messages = &lyris::MessageFetchAroundText ( $lweb::cgi->param('list'), $lweb::cgi->param('MessageID'), $lweb::cgi->param('Jump'), $lweb::cgi->param('DisplayAtOnce'), FALSE);
        &lweb::OrganizeMessages();
    }
    elsif ($lweb::cgi->param('button') eq 'Back to the Read Menu') {
        %messages = &lyris::MessageFetchAroundText ( $lweb::cgi->param('list'), $lweb::cgi->param('start_pos'), 0, $lweb::cgi->param('DisplayAtOnce'), FALSE);
        &lweb::OrganizeMessages();
    }
    elsif ($lweb::cgi->param('button') eq 'Show More Mail Near Same Date') {
        %messages1 = &lyris::MessageFetchAroundText ( $lweb::cgi->param('list'), $lweb::cgi->param('MessageID'), 0, ($lweb::cgi->param('DisplayAtOnce')/2), FALSE);
        %messages2 = &lyris::MessageFetchAroundText ( $lweb::cgi->param('list'), $lweb::cgi->param('MessageID'), 0, ($lweb::cgi->param('DisplayAtOnce')/2), TRUE);
        %messages = (%messages1, %messages2);
        &lweb::OrganizeMessages();
    }
    elsif ($lweb::cgi->param('button') eq 'Jump To Date') {
        my $tmpMessageID;
        my $tmpDate = &lweb::UnformatDate($lweb::cgi->param('jump_date'));
        #&lweb::message("formatted date: ".$tmpDate);
        $tmpMessageID = &lyris::MessageFromDate($lweb::cgi->param('list'), $tmpDate);
        if ($tmpMessageID > 0) {
            %messages = &lyris::MessageFetchAroundText ( $lweb::cgi->param('list'), $tmpMessageID, "0", $lweb::cgi->param('DisplayAtOnce'), FALSE);
            &lweb::OrganizeMessages();
        }
        else {
            %messages = &lyris::MessageFetchSomeText( $lweb::cgi->param('list'), "", $lweb::cgi->param('DisplayAtOnce'), TRUE);
            &lweb::OrganizeMessages();
            $at_last = 1;
            #$messages{'0'} = "0";
            #$messages{'999999999'} = "(no more messages)";
            #unshift(@message_keys, '0');
            #push(@message_keys, '999999999');
        }
    }
    elsif ($lweb::cgi->param('button') ne 'Search') {
        my $tmpPos = $lweb::cgi->param('start_pos');
        %messages = &lyris::MessageFetchSomeText( $lweb::cgi->param('list'), $tmpPos, $lweb::cgi->param('DisplayAtOnce'), TRUE );
        &lweb::OrganizeMessages();
        #$messages{'0'} = "0";
 #        $messages{'999999999'} = "(no more messages)";
        $at_last = 1;
        #unshift(@message_keys, '0');
        #push(@message_keys, '999999999');
    }

    $lweb::cgi->param('jump_date', '');

    #@message_keys = sort numerically (keys(%messages));

    #if ($message_keys[0] == 0) {
    #    $IsAtExtremity = 1;
    #    if ($DirectionForward == 0) {
    #        $messages{'0'} = "(no previous messages)";
    #        $lweb::cgi->param('start_pos', $message_keys[1]);
    #        $lweb::cgi->param('end_pos', $message_keys[@message_keys - 1]);
    #    }
    #    else {
    #        $messages{'999999999'} = "(no more messages)";
    #        @message_keys = sort numerically (keys(%messages));
    #        shift(@message_keys);
    #        $lweb::cgi->param('start_pos', $message_keys[0]);
    #        $lweb::cgi->param('end_pos', $message_keys[@message_keys - 2]);
    #     }
    #}
    #else {
        $lweb::cgi->param('start_pos', $message_keys[0]);
        my $number_of_keys = scalar(@message_keys);
        if ($number_of_keys > 0) {
            $lweb::cgi->param('end_pos', $message_keys[$number_of_keys - 1]);
        }

    #}

    if ($lweb::cgi->param('button') eq 'Search') {
        #%messages = &lyris::MessageFetchAroundText ( $lweb::cgi->param('list'), $lweb::cgi->param('end_pos'), $lweb::cgi->param('Jump'), $lweb::cgi->param('DisplayAtOnce'), TRUE);

        my $SearchWhich;
        if ($lweb::cgi->param('search_which') eq 'all') {
            $SearchWhich = FALSE;
        }
        else {
            $SearchWhich = TRUE;
        }

        my $SearchHeader;
        my $SearchBody;
        if ($lweb::cgi->param('search_what') eq 'body') {
            $SearchHeader = FALSE;
            $SearchBody = TRUE;
        }
        elsif ($lweb::cgi->param('search_what') eq 'header') {
            $SearchHeader = TRUE;
            $SearchBody = FALSE;
        }
        else {
            $SearchHeader = TRUE;
            $SearchBody = TRUE;
        }

        my $this_list = $lweb::cgi->param('list');
        my $display_at_once = $lweb::cgi->param('DisplayAtOnce');
        my $search_words = $lweb::cgi->param('search_words');
        %scores = &lyris::MessageSearch( $this_list, $search_words, $display_at_once, $SearchHeader, $SearchBody, $SearchWhich);
        #&lyris::DisplayAssoc(%scores);
        @message_ids = keys(%scores);
        %messages = &lyris::MessageDescripts (@message_ids);

        foreach $EachID (keys(%messages)) {
            $This_line = $messages{$EachID};
            ($Subject, $Author, $Date) = &lweb::ParseMessageLine($This_line);
            #$This_line =~ /s\[(.*)\]s a\[(.*)\]a d\[(.*)\]d/;

            #$Subject = $1;
            #$Author = $2;
            #$Date = $3;

            ($email, $name) = &lweb::SplitRfcEmailAddress($Author);
            if (length($name) > 0) {
                $disp_author = $name;
            }
            elsif (length($email) > 0) {
                $disp_author = $email;
            }
            else {
                $disp_author = "unknown";
            }

            if ($EachID > 0) {
                $Mess{$EachID} = "$Subject ($disp_author) [".&lweb::ReformatDate($Date)."]";
            }
        }
        %messages = %Mess;


        #&lweb::OrganizeMessages();
        #@message_ids = keys(%scores);

        # add hit information if they searched for "any" --
        # no need to do this for "all" since messages need a perfect score anyway to be displayed with "all"
        if ($lweb::cgi->param('search_which') eq 'any') {
            foreach $key(keys(%messages)) {
                if ($scores{$key} > 1) {
                    $messages{$key} = $messages{$key} . ' <'.$scores{$key}.' hits>';
                }
                else {
                    $messages{$key} = $messages{$key} . ' <'.$scores{$key}.' hit>';
                }
            }
        }

        my @tmp_messages_keys;
        #foreach $key(keys(%scores)) {
        foreach $key(keys(%messages)) {
            push (@tmp_messages_keys, $scores{$key}.'00000'.$key);
        }

        undef @message_keys;
        foreach $id(sort numerically (@tmp_messages_keys)) {
            unshift (@message_keys, substr($id, 5 + index($id, '00000')));
        }

        $DirectionForward = 1;
    }
    else {
        $lweb::cgi->param('search_words', '');
    }


    &Out::new_page('Read Messages');
    &Out::add(&lweb::html_header);
    &Out::add('<center>');
    &Out::add(&lweb::html_list_logo);
    &Out::add(&lweb::html_top_user('Read Messages'));

    my $real_number_of_messages = @message_keys;
    #if ((length ($messages{'999999999'}) > 0 )|| (length ($messages{'0'}) > 0)) { $real_number_of_messages--};

    # if a top message was defined (such as when deleting messages) then display it
    if (length($top_message) > 0) {
        &Out::add($top_message);
    }

    &Out::add(&lweb::href_this_bookmark_member);
    #&Out::add('<FORM METHOD="POST" TARGET="OTHER" ACTION="/cgi-bin/lyris.pl?sub=283&id=29626504" ENCTYPE="application/x-www-form-urlencoded">');


    &Out::add(&lweb::html_save_common_fields);
    $lweb::cgi->param('page', 'user_read1');
    &Out::add($lweb::cgi->hidden(-name => 'page'));
    &Out::add('<table border="0"><tr><td>');

    if (($lweb::cgi->param('MessageID') == 999999999) || ($lweb::cgi->param('MessageID') < 1) ) {
        if (@message_keys > 0) {
            my $message_count = @message_keys;
            #$lweb::cgi->param('MessageID', $message_keys[$message_count - 2])
            $lweb::cgi->param('MessageID', $message_keys[0])
        }
    }
    elsif (! exists($messages{$lweb::cgi->param('MessageID')})) {
        if (@message_keys > 0) {
            my $message_count = @message_keys;
            #$lweb::cgi->param('MessageID', $message_keys[$message_count - 1])
            $lweb::cgi->param('MessageID', $message_keys[0])
        }
    }

    foreach $this_key(keys(%messages)) {
        if (length($messages{$this_key}) > 80) {
            $messages{$this_key} = substr($messages{$this_key},0,77)."...";
        }
    }

    $size = @message_keys;
    if ($size > 15) {
        $size = 15;
    }

    if ($size > 0) {

        $multiple = '';
        if ($lweb::cgi->param('list_admin') eq 'T') {
            $multiple = 'true';
        }

        &Out::add('</td></tr><tr><td>');

        if ($lweb::cgi->param('button') eq 'Search') {
            &Out::add('<p>Search found '.$real_number_of_messages.' messages for: <b>'.$lweb::cgi->param('search_words').'</b>');
        }
        else {
            &Out::add('<p>Messages are available from '.&lweb::ReformatDate($lweb::cgi->param('date_start'))." to ".&lweb::ReformatDate($lweb::cgi->param('date_end')));
    
            #my $FirstDate;
            #if ($messages{$lweb::cgi->param('start_pos')} =~ /d\[(.*)\]d/) {
            #    $FirstDate = $1;
            #};
            #
            ##my $LastDate;
            #if ($messages{$lweb::cgi->param('end_pos')} =~ /d\[(.*)\]d/) {
            #    $LastDate = $1;
            #};
    
            &Out::add('<br>These '.$real_number_of_messages.' messages are from '.$FirstDate.' to '.$LastDate);
        }
        &Out::add('</td><td>');
        &Out::add($lweb::cgi->submit(-name => 'button', -value => 'View Message'));

        &Out::add('</td></tr><tr><td colspan=2>');
        &Out::add($lweb::cgi->scrolling_list(-name => 'MessageID', '-values' => \@message_keys, -labels => \%messages, '-size' => $size, 'multiple' => $multiple));

        &Out::add('<hr size=1>');
        if ($lweb::cgi->param('button') eq 'Search') {
            &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Show More Mail Near Same Date'));

        }
        else {
            @jump_keys = (5, 10, 15, 20, 30, 40, 50, 75, 100, 150, 200, 300, 400, 500, 750, 1000, 1500, 2000, 3000, 4000, 5000, 10000);
            foreach $item (@jump_keys) {
                $jump_label{$item} = "$item messages";
            }
            #&Out::add("Messages to jump: ");

            if (($IsAtExtremity == 1) && ($DirectionForward == 0)) {
            }
            else {
                &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Jump Backward'));
                $ButtonsShowing = 1;
            }
            &Out::add($lweb::cgi->popup_menu(-name => 'Jump', '-values' => \@jump_keys, '-labels' => \%jump_label, -default => $lweb::cgi->param('DisplayAtOnce')));

            #if (($IsAtExtremity == 1) && ($DirectionForward == 1)) {
            if ($at_last == 1) {
            }
            else {
                &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Jump Forward'));
                $ButtonsShowing = 1;
            }
        }
    }
    else {
        &Out::add('<b>No messages to display</b>');
    }

    if ($lweb::cgi->param('list_no_search') ne 'T') {
        &Out::add('<hr size=1>');
        &Out::add("Search for: <b>");
        &Out::add('<INPUT TYPE="radio" NAME="search_which" VALUE="any" CHECKED>any ');
        &Out::add('</b> or <b>');
        &Out::add('<INPUT TYPE="radio" NAME="search_which" VALUE="all">all ');
        &Out::add('</b>of these words:');
        &Out::add("<br>");
        &Out::add($lweb::cgi->textfield(-name => 'search_words', -size => 25, -maxlength => 200));
        &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Search'));
        &Out::add("<br>");
        &Out::add('<INPUT TYPE="radio" NAME="search_what" VALUE="both" CHECKED>entire message ');
        &Out::add('<INPUT TYPE="radio" NAME="search_what" VALUE="body">body ');
        &Out::add('<INPUT TYPE="radio" NAME="search_what" VALUE="header">header ');
    }

    &Out::add('<hr size=1>');
    @display_keys = (5, 10, 15, 20, 30, 40, 50, 75, 100, 200, 300, 400, 500);
    &Out::add("Number of messages: ");
    &Out::add($lweb::cgi->popup_menu(-name => 'DisplayAtOnce', '-values' => \@display_keys));
    &Out::add(" ");
    @display_list = ("thread", "by_date", "by_author");
    %display_options = ("thread" => "threaded by subject", "by_date" => "sorted by date", "by_author" => "sorted by author");
    &Out::add($lweb::cgi->popup_menu(-name => 'DisplayOrder', '-values' => \@display_list, '-labels' => \%display_options));
    &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Show'));

    &Out::add('<hr size=1>');
    &Out::add($lweb::cgi->textfield(-name => 'jump_date', -size => 10, -maxlength => 10));
    &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Jump To Date'));
    &Out::add("<font size=-1>(Date in MM/DD/YY format, eg: 4/11/96)</font>");
    $lweb::cgi->param('message_set', join("|", @message_keys));
    &Out::add($lweb::cgi->hidden('message_set'));
    &Out::add($lweb::cgi->hidden('start_pos'));
    &Out::add($lweb::cgi->hidden('end_pos'));
    &Out::add($lweb::cgi->hidden('date_start'));
    &Out::add($lweb::cgi->hidden('date_end'));


    &Out::add('<hr size=1>');
    &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Main Menu'));

    if ($lweb::cgi->param('posting') eq 'T') {
        #&Out::add($lweb::cgi->submit(-name => 'button', -value => 'Reply To This Message'));
        &Out::add(' ');
        &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Create New Message'));
        #&Out::add('<br> ');
        #$lweb::cgi->param('include_body', 'no');
        #&Out::add($lweb::cgi->checkbox(-name => 'include_body', -value => 'yes', -label => 'Quote message in reply'));
        #&Out::add('<p>');
    }

    if ($lweb::cgi->param('list_admin') eq 'T') {
        &Out::add('<hr size=1>');
        &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Delete Selected Messages'));
        &Out::add('<br>As a list admin, you are allowed to delete messages from the archives.');
    }

    &Out::add('</td></tr>');
    &Out::add('</table>');
    &Out::add('</form>');
    &Out::add(&lweb::html_bottom_user_page(""));
    &Out::send;

    undef %messages;
    undef @message_keys;

}

sub user_read2 {

    #$top_message = "";

    if ($lweb::cgi->param('button') eq 'Back to the Read Menu') {
        &lweb::user_read1;
        return;
    }
    elsif ($lweb::cgi->param('button') eq "Delete This Message") {
        $message_to_delete = $lweb::cgi->param('MessageID');
        $delete_result = &lyris::MessageDelete($message_to_delete);

        if ($delete_result eq '1') {
            $top_message = "<h2>Your message will be deleted shortly</h2>";
            $all_messages = $lweb::cgi->param('message_set');
            $all_messages =~ s/$message_to_delete\|//;
            $lweb::cgi->param('message_set', $all_messages);
            if ($lweb::cgi->param('previous_id') > 0) {
                $lweb::cgi->param('MessageID', $lweb::cgi->param('previous_id'))
            }
            elsif ($lweb::cgi->param('next_id') > 0) {
                $lweb::cgi->param('MessageID', $lweb::cgi->param('next_id'))
            }
            else {
                &lweb::user1;
                return;
            }
        }
        else {
            $top_message = "<h3>Failed to delete $failed message</h3>";
        }
    }
    elsif ($lweb::cgi->param('button') eq "Back to the Main Menu") {
        &lweb::user1;
        return;
    }
    elsif ($lweb::cgi->param('button') eq 'Create New Message') {
        $cgi->param('contrib_context', 'new');
        &lweb::user_contrib;
        return;
    }
    elsif ($lweb::cgi->param('button') eq 'Reply To This Message') {
        $cgi->param('contrib_context', 'reply');
        my $current_subject = $cgi->param('HdrSubject');
        my $re_pos = index("\U$current_subject\E", "RE:");

        if (($re_pos > -1) && ($re_pos < 2)) {
        }
        else {
            $current_subject = "Re: ".$current_subject;
        }

        $cgi->param('Subject', $current_subject);
        &lweb::user_contrib;
        return;
    }
    elsif ($lweb::cgi->param('button') eq 'Next Message') {
        $lweb::cgi->param('MessageID', $lweb::cgi->param('next_id'))
    }
    elsif ($lweb::cgi->param('button') eq 'Previous Message') {
        $lweb::cgi->param('MessageID', $lweb::cgi->param('previous_id'))
    }

    &lweb::RetrieveListLogo;

    if (length($lweb::cgi->param('MessageID')) < 1) {
        &lweb::send_user1_conf_page('You must first choose a message to view');
        return;
    }

    if (($lweb::cgi->param('MessageID') == 0) || ($lweb::cgi->param('MessageID') == 999999999)) {
        &lweb::send_user1_conf_page('You did not pick a valid message', "Please pick a different item, or press the button to:");
        return;
    }

    my $NextID = "";
    my $PreviousID = "";
    my $MessageCount = 0;
    my @message_set = split(/\|/, $lweb::cgi->param('message_set'));


    while ($MessageCount < @message_set) {
        $message_id = $message_set[$MessageCount];
        if ($message_id == $lweb::cgi->param('MessageID')) {

            if ($MessageCount < @message_set) {
                $NextID = $message_set[$MessageCount + 1];
            }

            if ($MessageCount > 0) {
                $PreviousID = $message_set[$MessageCount - 1];
            }

            last;
        }
        $MessageCount++;
    }

    my $num_in_set = @message_set;
    if ($message_set[0] == 0) { $num_in_set--; $MessageCount-- };
    if ($message_set[ @message_set - 1] == 999999999 ) { $num_in_set-- };

    if ($NextID eq '999999999') {
        $NextID = "";
    }

    if ($PreviousID eq '0') {
        $PreviousID = "";
    }

    my %ThisAttribs = &lyris::MessageAttribs($lweb::cgi->param('MessageID'));

    # check for an interpret Content-Transfer-Encoding: quoted-printable
    if (index($ThisAttribs{'HdrAll'}, "Content-Transfer-Encoding: quoted-printable") > 0) {
        $ThisAttribs{'Body'} =~ s/=\n=([A-F0-9][A-F0-9])/=$1/g;
        $ThisAttribs{'Body'} =~ s/=\n / /g;
        $ThisAttribs{'Body'} =~ s/=\r\n//g;
        $ThisAttribs{'Body'} =~ s/=\n//g;
        $ThisAttribs{'Body'} =~ s/=([A-F0-9][A-F0-9])/do {
            my $fo = chr(hex($1));
            $fo;
        }/eg;
    }

    $lweb::cgi->param('Created', &lweb::ReformatDate($ThisAttribs{'Created'}));
    $lweb::cgi->param('Body', $ThisAttribs{'Body'});
    $lweb::cgi->param('HdrAll', $ThisAttribs{'HdrAll'});
    $lweb::cgi->param('HdrSubject', $ThisAttribs{'HdrSubject'});
    $lweb::cgi->param('HdrDate', $ThisAttribs{'HdrDate'});
    $lweb::cgi->param('HdrFrom', $ThisAttribs{'HdrFrom'});

    &Out::new_page('View Message');
    &Out::add(&lweb::html_header);
    &Out::add('<center>');
    &Out::add(&lweb::html_list_logo);
    &Out::add(&lweb::html_top_user('View Message'));
    &Out::add('</center>');
    &Out::add('<center>');
    &Out::add('<table border="0">');

    &Out::add('<tr><td></td><td>');

    # if a top message was defined (such as when deleting messages) then display it
    if (length($top_message) > 0) {
        &Out::add($top_message);
    }

    &Out::add('This is message #'.( 1 + $MessageCount).' of a set of '.$num_in_set);
    if (length($lweb::cgi->param('search_words')) > 0) {
        &Out::add('<p>Results of search for: <b>'.$lweb::cgi->param('search_words').'</b>');
    }
    &Out::add(&lweb::href_this_bookmark_member);
    if ($PreviousID > 0) { &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Previous Message')); }
    if ($NextID > 0) { &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Next Message')); }
    if (($PreviousID > 0) || ($NextID > 0)) {
        &Out::add('<p>');
    }
    &Out::add('</tr></td>');

    if (length($lweb::cgi->param('HdrDate')) > 0) {
        &Out::add(&lweb::FormItem('Date', '', $lweb::cgi->param('HdrDate')));
    }
    else {
        &Out::add(&lweb::FormItem('Date', '', $lweb::cgi->param('Created')));
    }

    if (length($lweb::cgi->param('list_from')) > 0) {
        $tmpAuthor = '<a href="mailto:'.$lweb::cgi->escapeHTML($lweb::cgi->param('list_from')).'">'.$lweb::cgi->escapeHTML($lweb::cgi->param('list_from')).'</a>';
    }
    else {
        $tmpAuthor = '<a href="mailto:'.$lweb::cgi->escapeHTML($lweb::cgi->param('HdrFrom')).'">'.$lweb::cgi->escapeHTML($lweb::cgi->param('HdrFrom')).'</a>';
    }

    &Out::add(&lweb::FormItem('Author', '', $tmpAuthor));

    my $tmpSubject = $lweb::cgi->escapeHTML($lweb::cgi->param('HdrSubject'));

    my $long_message = 0;
    foreach $line(split(/\n/, $lweb::cgi->param('Body'))) {
        if (length($line) > 80) {
            $long_message = 1;
            last;
        }
    }

    # escape the text in this message if the text is not using HTML, or Japanese encoding
    my $tmpBody;
    my $do_not_protect_message = 0;
    if ($lweb::cgi->param('HdrAll') =~ 'Content-Type: text/html') {
        $do_not_protect_message = 1;
        $tmpBody = ($lweb::cgi->param('Body'));
    }
    elsif ($lweb::cgi->param('HdrAll') =~ /iso-2022-jp/i) {
        # japanese does not get escapeHTMLed, but still gets the other stuff
        $tmpBody = ($lweb::cgi->param('Body'));
    }
    else {
        $tmpBody = $lweb::cgi->escapeHTML($lweb::cgi->param('Body'));
    }

    if (length($lweb::cgi->param('search_words')) > 0) {
        my $words = $lweb::cgi->param('search_words');
        $words =~ s/,/ /g;
        $words =~ tr/a-z0-9 //cd;
        $words =~ s/  / /g;
        $words =~ s/ /|/g;
        $tmpBody =~ s/([\r\n\t\(\) ]$words[\r\n\t\(\) ])/<b><font color="f71821">$1<\/font><\/b>/mig;
        $tmpSubject =~ s/([\r\n\t\(\) ]$words[\r\n\t\(\) ])/<b><font color="f71821">$1<\/font><\/b>/mig;
    }
    #$tmpSubject =~ s/\b($words)\b/<b>$1<\/b>/mi;

    $tmpBody = Trim($tmpBody);
    #if (($long_message == 0) && ($do_not_protect_message == 0)) {
    #    $tmpBody = '<pre>'.$tmpBody.'<pre>';
    #}
    #else {
    #}

    # if the message was not written in HTML, then we can add some HREFs to spruce
    # it up a bit
    if ($do_not_protect_message == 0) {
        # look for crlf or lfcr and replace it with just cr, so that we don't double-spacing
        $tmpBody =~ s/\r\n/\n/g;
        $tmpBody =~ s/\n\r/\n/g;

        # convert CR to HTML CR
        $tmpBody =~ s/\r/<br>\r/g;
        $tmpBody =~ s/\n/<br>\n/g;
    
        # convert "http://" and "ftp://" format URLs to live URLs
        $tmpBody =~ s/http:\/\/([^\n\r&<>\) ]+)/<a href="http:\/\/$1">http:\/\/$1<\/a>$2/g;
        $tmpBody =~ s/ftp:\/\/([^\n\r&<>\) ]+)/<a href="ftp:\/\/$1">ftp:\/\/$1<\/a>$2/g;

        # convert "www." and "ftp." format URLs to live URLs, prepending http:// to them
        $tmpBody =~ s/([^\/])www\.([^\n\r&<>\) ]+)/$1<a href="http:\/\/www.$2">www.$2<\/a>/g;
        $tmpBody =~ s/([^\/])ftp\.([^\n\r&<>\)) ]+)/$1<a href="ftp:\/\/ftp.$2">ftp.$2<\/a>/g;
    
        # do the same for the subject line
        $tmpSubject =~ s/http:\/\/([^\n\r&<>\) ]+)/<a href="http:\/\/$1">http:\/\/$1<\/a>$2/g;
        $tmpSubject =~ s/([^\/])www\.([^\n\r&<>\) ]+)/$1<a href="http:\/\/www.$2">www.$2<\/a>/g;
        $tmpSubject =~ s/ftp:\/\/([^\n\r&<>\) ]+)/<a href="ftp:\/\/$1">ftp:\/\/$1<\/a>$2/g;
        $tmpSubject =~ s/([^\/])ftp\.([^\n\r&<>\) ]+)/$1<a href="http:\/\/ftp.$2">ftp.$2<\/a>/g;
    
        # look for email addresses in the body, and HREF them
        $tmpBody =~ s/\b([a-zA-Z0-9][^ :;<>]*@[^ <>\t]+\.[a-zA-Z0-9][a-zA-Z0-9]+\b)/<a href="mailto:$1">$1<\/a>/g;
    }   

    &Out::add(&lweb::FormItem('Subject', '', $tmpSubject));
    &Out::add(&lweb::FormItem('Body', '', $tmpBody));

    #&Out::add('<tr><td colspan=2><hr size=1>');
    &Out::add('<tr><td></td><td>');
    $lweb::cgi->param('page', 'user_read2');
    &Out::add($lweb::cgi->hidden('page'));
    &Out::add(&lweb::html_save_common_fields);
    $lweb::cgi->param('next_id', $NextID);
    $lweb::cgi->param('previous_id', $PreviousID);
    &Out::add($lweb::cgi->hidden('next_id'));
    &Out::add($lweb::cgi->hidden('previous_id'));
    &Out::add($lweb::cgi->hidden('date_start'));
    &Out::add($lweb::cgi->hidden('date_end'));
    &Out::add($lweb::cgi->hidden('start_pos'));
    &Out::add($lweb::cgi->hidden('end_pos'));
    &Out::add($lweb::cgi->hidden('DisplayAtOnce'));
    &Out::add($lweb::cgi->hidden('search_words'));
    &Out::add($lweb::cgi->hidden('HdrSubject'));
    &Out::add($lweb::cgi->hidden('ReplyBody'));
    &Out::add($lweb::cgi->hidden('MessageID'));
    &Out::add($lweb::cgi->hidden('message_set'));

    #&Out::add('<p>');
    if ($PreviousID > 0) { &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Previous Message')); }
    if ($NextID > 0) { &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Next Message')); }
    &Out::add('<p>');

    if ($lweb::cgi->param('posting') eq 'T') {
        &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Reply To This Message'));
        &Out::add(' ');
        &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Create New Message'));
        &Out::add('<br> ');
        $lweb::cgi->param('include_body', 'no');
        &Out::add($lweb::cgi->checkbox(-name => 'include_body', -value => 'yes', -label => 'Quote message in reply'));
        &Out::add('<p>');
    }

    &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Back to the Read Menu'));
    &Out::add(" ".$lweb::cgi->submit(-name => 'button', -value => 'Back to the Main Menu'));

    if ($lweb::cgi->param('list_admin') eq 'T') {
        &Out::add('<hr size=1>');
        &Out::add('Because you are a list admin, you are allowed<br>to delete messages from the archives.<br>');
        &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Delete This Message'));
    }

    #&Out::add('<hr size=1>');


    &Out::add('</td></tr>');
    &Out::add('</table>');
    &Out::add('</form>');
    #&Out::add($lweb::cgi->endform);

    &Out::add(&lweb::html_bottom_user_page(""));
    &Out::add('</center>');
    &Out::send;
}

sub Trim {
    local $tmp = $_[0];
    $tmp =~ s/[\s]+$//g;
    $tmp =~ s/^[\s]+//g;
    return($tmp);
}

sub RTrim {
    local $tmp = $_[0];
    $tmp =~ s/[\s]+$//g;
    #$tmp =~ s/^[\s]+//g;
    return($tmp);
}

sub LTrim {
    local $tmp = $_[0];
    #$tmp =~ s/[\s]+$//g;
    $tmp =~ s/^[\s]+//g;
    return($tmp);
}

sub user_contrib {

    &lweb::RetrieveListLogo;

    if ($lweb::cgi->param('contrib_context') eq 'new') {
        &Out::new_page('New Message');
        &Out::add(&lweb::html_header);
        &Out::add('<center>');
        &Out::add(&lweb::html_list_logo);
        &Out::add(&lweb::html_top_user('New Message'));
    }
    elsif ($lweb::cgi->param('contrib_context') eq 'reply') {
        &Out::new_page('Reply');
        &Out::add(&lweb::html_header);
        &Out::add('<center>');
        &Out::add(&lweb::html_list_logo);
        &Out::add(&lweb::html_top_user('Reply'));
    }

    &Out::add(&lweb::href_this_bookmark_member);
    #&Out::add('<table border="0">');
    &Out::add(&lweb::TopOfGenericForm());

    $body_width = 75;
    if ($lweb::cgi->param('contrib_context') eq 'new') {
        &Out::add(&lweb::FormItem('Subject', '', $lweb::cgi->textfield(-name => 'Subject', -size => 60, -maxlength => 250), 1, 1));
    }
    elsif ($lweb::cgi->param('contrib_context') eq 'reply') {
        &Out::add(&lweb::FormItem('Subject', '', $lweb::cgi->param('Subject')));
        &Out::add($lweb::cgi->hidden('Subject'));
        if ($lweb::cgi->param('include_body') eq 'yes') {
            my %ThisAttribs = &lyris::MessageAttribs($lweb::cgi->param('MessageID'));
            $body_width = 80;

            my $long_message = 0;
            # checks if any of the lines are very long
            #foreach $line(split(/\n/, $ThisAttribs{'Body'})) {
            #    if (length($line) > 80) {
            #        $long_message = 1;
            #        last;
            #    }
            #}

            if ($long_message == 0) {
                $tmpBody = "> ".join("\n> ", split(/\n/, &Trim($ThisAttribs{'Body'})));
            }
            else {
                $tmpBody = $ThisAttribs{'Body'};
            }
            $lweb::cgi->param('Body', 'On '.&ReformatDate($ThisAttribs{'Created'}).', "'.$ThisAttribs{'HdrFrom'}."\" wrote:\n".$tmpBody);


        }
    }

    &Out::add(&lweb::FormItem('Body', $lweb::cgi->checkbox(-name => 'wrap', -checked => 'checked', -label => 'Word-wrap on'), $lweb::cgi->textarea(-name => 'Body', -columns => $body_width, -rows => 15, '-wrap' => 'virtual'), 1, 1));
    #&Out::add(&lweb::FormItem('Body', '', $lweb::cgi->textarea(-name => 'Body', -columns => 60, -rows => 15, 'wrap' => 'VIRTUAL')));


    $lweb::cgi->param('page', 'user_contrib2');
    &Out::add($lweb::cgi->hidden('page'));
    &Out::add(&lweb::html_save_common_fields);

    &Out::add('<tr><td></td><td>');
    &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Send Message Now').' '.$lweb::cgi->reset."  ".$lweb::cgi->submit(-name => 'button', -value => 'Main Menu'));
    &Out::add('</td></tr>');
    &Out::add('</table>');
    &Out::add('</form>');
        #&Out::add('<center>');
    #&Out::add($lweb::cgi->endform);

    &Out::add(&lweb::html_bottom_user_page(""));
    &Out::send;
}

sub user_contrib2 {

    if ($lweb::cgi->param('button') eq "Main Menu") {
        &lweb::user1;
        return;
    }


    &lweb::RetrieveListLogo;
    if ($lweb::cgi->param('button') ne 'Send Message Now') {
        if ($lweb::cgi->param('contrib_context') eq 'new') {
            &lweb::user1;
            return;
        }
        elsif ($lweb::cgi->param('contrib_context') eq 'reply') {
            &lweb::read2;
            return;
        }
        #else {
        #    &lweb::send_user_conf_page('Unknown context!');
        #    return;
        #}
    }

    my %ThisAttribs;

    $ThisAttribs{'To'} = $lweb::cgi->param('list');
    $ThisAttribs{'HdrTo'} = $lweb::cgi->param('list');
    $ThisAttribs{'Type'} = "unknown";

    if ($lweb::cgi->param('wrap') eq 'on') {
        $ThisAttribs{'Body'} = &lweb::LineWrap($lweb::cgi->param('Body'));
    }
    else {
        $ThisAttribs{'Body'} = $lweb::cgi->param('Body');
    }

    ($sec, $min, $hour, $mday, $mon, $year, $wday, $yday, $isdst) = localtime(time);
    $day = ('Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat')[$wday];
    $month = ('Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec')[$mon];
    $year += 1900;
    $mon++;

    $ThisAttribs{'HdrDate'} = "$day, $mday $month $year $hour:$min:$sec";
    $ThisAttribs{'HdrSubject'} = $lweb::cgi->param('Subject');
    $ThisAttribs{'Status'} = 'new';

    if ((length($ThisAttribs{'HdrSubject'}) < 1) || (length($ThisAttribs{'Body'}) < 1)) {
        &lweb::send_user1_conf_page('The "Subject" and "Body" fields must be filled in.', "Please go back to the previous page and enter these fields.<p>Or, press button to:");
        return;
    }

    my %MemberAttribs = &lyris::MemberAttribs($lweb::cgi->param('login_id'));


    if (length($MemberAttribs{"FullName"}) > 0) {
        $name = $MemberAttribs{"FullName"};
        $name =~ s/"/'/g;
        $ThisAttribs{'HdrFrom'} = '"'.$name.'" <'.$MemberAttribs{"EmailAddr"}.'>';
    }
    else {
        $ThisAttribs{'HdrFrom'} = $MemberAttribs{"EmailAddr"};
    }

    $ThisAttribs{'HdrFromSpc'} = $MemberAttribs{"EmailAddr"};
    $ThisAttribs{'HdrAll'} = "X-Mailer: Lyris Web Interface\nDate: ".$ThisAttribs{'HdrDate'}."\nSubject: ".$ThisAttribs{'HdrSubject'}."\nTo: ".$lweb::cgi->param('list')."\nFrom: ".$ThisAttribs{'HdrFrom'};

    #my $save_result;
    $message_id = &lyris::InMailCreate(%ThisAttribs);

    if ($message_id > 0) {
        &lweb::send_user1_conf_page("Your message was sucessfully sent.");
    }
    else {
        &lweb::send_user1_conf_page('Your message could not be sent.<p>Please contact a list administrator for help.', &lweb::html_bug_report);
    }
    return;
}



sub get_password {

    &lweb::RetrieveListLogo;

    my $email_address = $lweb::cgi->param('email_addr');
    my $list = $lweb::cgi->param('list');
    my %MemberAttribs = &lyris::MemberAttEmailList($email_address, $list);
    #&lyris::DisplayAssoc(%MemberAttribs);

    my $member_id = $MemberAttribs{'MemberID'};
    if ($member_id > 0) {

        $OutAttribs{'To'} = "lyris";
        $OutAttribs{'HdrTo'} = "lyris";
        $OutAttribs{'List'} = $lweb::cgi->param('list');
        $OutAttribs{'Body'} = "";
        $OutAttribs{'HdrSubject'} = "query ".$lweb::cgi->param('list');
        $OutAttribs{'HdrAll'} = "From: ".$MemberAttribs{'EmailAddr'}."\nTo: lyris\nSubject: query ".$lweb::cgi->param('list');
        $OutAttribs{'Status'} = 'new';
        $OutAttribs{'HdrFrom'} = $MemberAttribs{'EmailAddr'};
        $OutAttribs{'HdrFromSpc'} = $MemberAttribs{'EmailAddr'};
        $message_id = &lyris::InMailCreate(%OutAttribs);

        if ($message_id > 0) {
            &lweb::send_generic_conf_page("Thank you! Your password is now being emailed to you!");
        }
        else {
            &lweb::send_generic_conf_page("Sorry, an error occured, your password could not be mailed.");
        }
    }
    else {
        &lweb::send_generic_conf_page("Sorry, but the email address: '".$lweb::cgi->param('email_addr')."'<br>is not listed as a member of '".$lweb::cgi->param('list')."'", "Please go back to the previous page, or click the button below:");
    }
    return;
}


sub server_config1 {

    my @mail_speed = (1000, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 15, 20, 30, 40, 50, 75, 100, 150, 200, 250, 300, 400, 500);
    my %mail_speed_index = (1 => 'one message send at a time', 2 => '2 sends at a time', 3 => '3 sends at a time', 4 => '4 sends at a time', 5 => '5 sends at a time', 6 => '6 sends at a time', 7 => '7 sends at a time', 8 => '8 sends at a time', 9 => '9 sends at a time', 10 => '10 sends at a time', 15 => '15 sends at a time', 20 => '20 sends at a time', 30 => '30 sends at a time', 40 => '40 sends at a time', 50 => '50 sends at a time', 75 => '75 sends at a time ("plus" version only)', 100 => '100 sends at a time ("plus" version only)', 150 => '150 sends at a time ("plus" version only)', 200 => '200 sends at a time ("plus" version only)', 250 => '250 sends at a time ("plus" version only)', 300 => '300 sends at a time ("plus" version only)', 400 => '400 sends at a time ("plus" version only)', 500 => '500 sends at a time ("plus" version only)', 600 => '600 sends at a time ("plus" version only)', 700 => '700 sends at a time ("plus" version only)', 800 => '800 sends at a time ("plus" version only)', 900 => '900 sends at a time ("plus" version only)', 1000 => '1000 sends at a time ("plus" version only)');

    my @yes_no = ('F', 'T');
    my %no_hold_index = ('F' => 'No, do not disable. Each list can decide what to do with members who bounce mail.', 'T' => 'Yes, disable auto-hold for every list on this server.');
    my %nntp_index = ('T' => 'No, disable all Newsgroup access', 'F' => 'Yes, allow Newsgroup access to lists, unless disallowed on a per-list basis.');
    my %ext_index = ('T' => 'Yes, disable Lyris extensions. Any defined extensions will be ignored.', 'F' => 'No, allow Lyris extensions to be defined and used.');
    my %dns_cache_index = ('T' => 'Yes, enable DNS cache (Lyris "plus" version only)', 'F' => 'No, do not enable DNS caching.');
    my @MaxJobsChoices = (5, 10, 15, 20, 25, 30, 35, 40, 45, 50, 60, 70, 80, 90, 100, 120, 140, 150, 160, 180, 200);
    my %max_jobs_index = (5 => '5 concurrent jobs', 10 => '10 concurrent jobs', 15 => '15 concurrent jobs', 20 => '20 concurrent jobs', 25 => '25 concurrent jobs', 30 => '30 concurrent jobs', 35 => '35 concurrent jobs', 40 => '40 concurrent jobs', 45 => '45 concurrent jobs', 50 => '50 concurrent jobs', 60 => '60 concurrent jobs ("plus" version only)', 70 => '70 concurrent jobs ("plus" version only)', 80 => '80 concurrent jobs ("plus" version only)', 90 => '90 concurrent jobs ("plus" version only)', 100 => '100 concurrent jobs ("plus" version only)', 120 => '120 concurrent jobs ("plus" version only)', 140 => '140 concurrent jobs ("plus" version only)', 150 => '150 concurrent jobs ("plus" version only)', 160 => '160  concurrent jobs ("plus" version only)', 180 => '180 concurrent jobs ("plus" version only)', 200 => '200 concurrent jobs ("plus" version only)');
    my %in_mem_index = ('F' => 'Yes, process and send one-off messages in memory (faster).', 'T' => 'No, send one-off messages using the outgoing mail queue.');
    my %fast_error_index = ('F' => 'Yes, process bounce reports in memory (faster).', 'T' => 'No, save all bounce reports in the incoming mail queue and process them there.');
    my %no_log_index = ('F' => 'Yes, log all messages that Lyris sends to mailing lists.', 'T' => 'No, do not log messages that Lyris sends to mailing lists.');

    
    #@ConfigFields = ("LCPPasswd", "DNSServer", "Serial", "LCPHosts", "Rewrite", "ToRewrite", "Forward", "Url", "Relay", "Bind", "Mailspeed", "SmtpRecvPort", "PgmBefore", "PgmAfter", "CleanAuto", "NoNNTP", "NntpRecvPort", "ToForward", "ExtDir", "NoExt", "BannedFrom", "NoAddress", "LcpRecvPort", "RcvDomains", "AdminEmail", "MaxJobs", "DnsCache", "MessSize", "LogMax", "LogTime");
    #foreach $ConfigField(@ConfigFields) {
    #    %fields = &lyris::ConfigAttribs($ConfigField);
    #    &lyris::DisplayAssoc(%fields);
    #    $lweb::cgi->param($ConfigField, $fields{"Value"});
    #}
    %fields = &lyris::ConfigAllAttribs;
    foreach $field (keys(%fields)) {
        $lweb::cgi->param($field, $fields{$field});
    }
    #&lyris::DisplayAssoc(%fields);
    

    &Out::new_page('Edit Server Configuration');
    &Out::add(&lweb::html_top_server_admin('Edit Server Configuration'));

    &Out::add(&lweb::href_this_bookmark);
    &Out::add(&lweb::TopOfGenericForm);
    &Out::add('<tr><td valign=top>');

    &Out::add(&lweb::FormGroup('Lyris Activation Code and Admin Contact'));
    &Out::add(&lweb::FormItem('Activation<br>Code', 'If you purchased Lyris, your activation code (activates larger capacity)<br>Please visit <a target="reg_window" href="http://www.lyris.com/register.html">http://www.lyris.com/register.html</a> to obtain an activation code.<br>Note: your first TCP/IP address is: '.&lyris::FirstTcpip(), $lweb::cgi->textfield(-name => 'Serial', -size => 40, -maxlength => 250), 0, 0, "Serial"));
    &Out::add(&lweb::FormItem('Administrator<br>Email Address', 'The email address of this Lyris Server administrator (to notify of important Lyris releases)', $lweb::cgi->textfield(-name => 'AdminEmail', -size => 40, -maxlength => 250), 0, 0, ""));

    &Out::add(&lweb::FormGroup('TCP/IP settings'));
    &Out::add(&lweb::FormItem('DNS Servers', 'TCP/IP addresses of your Domain Name Servers. Example: "207.105.6.2"', $lweb::cgi->textarea(-name => 'DNSServer', -columns => 30, -rows => 2), 1, 0, "DNSServer"));
    &Out::add(&lweb::FormItem('Multiple<br>TCP/IP<br>Addresses', 'If this machine has multiple TCP/IP addresses, which TCP/IP addresses should Lyris listen to?<br>If blank, Lyris listens to all the TCP/IP addresses on this machine.  Example: "207.105.6.2"<br>Note: you will need to restart Lyris for a change here to take effect.', $lweb::cgi->textarea(-name => 'Bind', -columns => 20, -rows => 2), 0, 0, "MultipleTCP_IPaddresses"));
    &Out::add(&lweb::FormItem('Lyris URL', 'The Web URL which leads to the Lyris Web Interface home page on this server.<br>Example: http://clio.lyris.net/cgi-bin/lyris.pl', $lweb::cgi->textfield(-name => 'Url', -size => 40, -maxlength => 250), 0, 0, "LyrisURL"));

    &Out::add(&lweb::FormGroup('Mail Receiving Settings'));
    &Out::add(&lweb::FormItem('Incoming<br>From: Mail<br>Rewrites', 'Optionally rewrite incoming From: mail addresses using these rules.', $lweb::cgi->textarea(-name => 'Rewrite', -columns => 60, -rows => 2), 0, 0, "IncomingMailRewrites"));
    &Out::add(&lweb::FormItem('Incoming<br>To: Mail<br>Rewrites', 'Optionally rewrite incoming To: mail addresses using these rules.', $lweb::cgi->textarea(-name => 'ToRewrite', -columns => 60, -rows => 2), 0, 0, "IncomingTo_MailRewrites"));
    &Out::add(&lweb::FormItem('Smtp Port', 'Define the TCP/IP port number to use for receiving incoming SMTP mail. Internet standard default<br>of 25 is used if no value is given.  Change will apply after Lyris is restarted.', $lweb::cgi->textfield(-name => 'SmtpRecvPort', -size => 5, -default => '25', -maxlength => 8), 0, 0, "SMTPPort"));
    &Out::add(&lweb::FormItem('Ban Mail<br>From', 'Email addresses that Lyris should not accept any email from.', $lweb::cgi->textarea(-name => 'BannedFrom', -columns => 30, -rows => 2), 0, 0, "BanMailFrom"));
    &Out::add(&lweb::FormItem('Remove Lyris<br>Email Addresses', 'Remove these email addresses from the addresses which Lyris accepts mail for', $lweb::cgi->textarea(-name => 'NoAddress', -columns => 30, -rows => 2), 0, 0, "RemoveLyrisAddresses"));
    &Out::add(&lweb::FormItem('Mail Receive<br>Rules', 'If defined, Lyris will only accept mail addressed to these rules. Example: "@lyris.company.com"', $lweb::cgi->textarea(-name => 'RcvDomains', -columns => 30, -rows => 3), 0, 0, "MailReceiveRules"));
    &Out::add(&lweb::FormItem('Max Message<br>Size', 'This option limits incoming mail messages to this maximum byte size.', $lweb::cgi->textfield(-name => 'MessSize', -size => 20, -default => '10485760', -maxlength => 20), 0, 0, ""));
    &Out::add(&lweb::FormItem('Fast Bounce<br>Handling', 'Process incoming bounce reports in memory (faster) or process them in the incoming mail queue.', $lweb::cgi->popup_menu(-name => 'NoFastErrorMail', -default => 'F', '-values' => \@yes_no, -labels => \%fast_error_index), 0, 0, ""));
    &Out::add(&lweb::FormItem('Loop<br>Detection', 'Detect mail loops by discarding mail after tracking how many identical From/To combinations in a 24h period?', $lweb::cgi->textfield(-name => 'LoopBreak', -size => 20, -default => '50', -maxlength => 20), 0, 0, ""));
    &Out::add(&lweb::FormItem('Loop<br>Exceptions', 'Email addresses (either From: or To:) that should be excepted from loop detection', $lweb::cgi->textarea(-name => 'LoopExcept', -columns => 40, -rows => 2), 0, 0, ""));

    &Out::add(&lweb::FormGroup('Mail Delivery Settings'));
    &Out::add(&lweb::FormItem('Forward<br>Mail', 'Optionally forward non-Lyris mail to other SMTP servers.  For example: "127.0.0.1 2025".', $lweb::cgi->textfield(-name => 'Forward', -size => 40, -maxlength => 250), 0, 0, "ForwardMail"));
    &Out::add(&lweb::FormItem('Relay Hosts', 'Relay all outbound mail through these mail hosts rather than doing regular direct delivery. Some<br>environments need outbound mail to be relayed through a specific host. Example: "207.105.6.2 25"', $lweb::cgi->textarea(-name => 'Relay', -columns => 30, -rows => 3), 0, 0, "RelayHost"));
    &Out::add(&lweb::FormItem('Forwarding<br>Orders', 'Optionally forward incoming mail for these addresses<br>Example: bob@here.shelby.com bob@elsewhere.shelby.com', $lweb::cgi->textarea(-name => 'ToForward', -columns => 60, -rows => 2), 0, 0, "ForwardingOrders"));
    &Out::add(&lweb::FormItem('Delivery<br>Speed', 'Limit mail delivery speed to this maximum number of concurrent sends.', $lweb::cgi->popup_menu(-name => 'Mailspeed', -default => 50, '-values' => \@mail_speed, -labels => \%mail_speed_index), 0, 0, "DeliverySpeed"));
    &Out::add(&lweb::FormItem('Max Send<br>Jobs', 'Limit concurrent jobs to this number. More jobs mean slightly more concurrency overhead,<br>but may give better mail sending parallelism.', $lweb::cgi->popup_menu(-name => 'MaxJobs', -default => 15, '-values' => \@MaxJobsChoices, -labels => \%max_jobs_index), 0, 0, ""));
    &Out::add(&lweb::FormItem('Enable DNS<br>Caching', 'This option increases mailing speed by 25% to 50%.', $lweb::cgi->popup_menu(-name => 'DnsCache', -default => 'F', '-values' => \@yes_no, -labels => \%dns_cache_index), 0, 0, ""));
    &Out::add(&lweb::FormItem('Mail Delivery<br>Statistics Size', 'Sets the total number of mail delivery statistics lines to be kept in memory.', $lweb::cgi->textfield(-name => 'LogMax', -size => 5, -default => '100', -maxlength => 20), 0, 0, ""));
    &Out::add(&lweb::FormItem('Mail Delivery<br>Statistics Interval', 'Sets how often (in minutes) Lyris saves the current mail delivery status to the mail delivery statistics.', $lweb::cgi->textfield(-name => 'LogTime', -size => 5, -default => '60', -maxlength => 20), 0, 0, ""));
    #&Out::add(&lweb::FormItem('In-Memory<br>Processing', 'Process and send one-off messages in memory (faster), or save and send using the outgoing mail queue.', $lweb::cgi->popup_menu(-name => 'NoFastSendMail', -default => 'F', '-values' => \@yes_no, -labels => \%in_mem_index), 0, 0, ""));
    &Out::add(&lweb::FormItem('Enable<br>Logging', 'Log every mail sent to the Lyris log.', $lweb::cgi->popup_menu(-name => 'NoLog', -default => 'F', '-values' => \@yes_no, -labels => \%no_log_index), 0, 0, ""));
    
    &Out::add(&lweb::FormGroup('Lyris Command Protocol (LCP) Settings'));
    &Out::add(&lweb::FormItem('LCP Hosts', 'TCP/IP addresses of Web interface hosts (return after each).', $lweb::cgi->textarea(-name => 'LCPHosts', -columns => 30, -rows => 2), 1, 0, "LCPHosts"));
    &Out::add(&lweb::FormItem('LCP Passwd', 'Lyris login password that the web interface should use.  Warning! Read help before changing this!', $lweb::cgi->textfield(-name => 'LCPPasswd', -size => 40, -maxlength => 250), 1, 0, "LCPPassword"));
    &Out::add(&lweb::FormItem('LCP Port', 'TCP/IP port the Lyris Server uses to communicate with the Lyris Web Interface', $lweb::cgi->textfield(-name => 'LcpRecvPort', -default => '2020', -size => 6, -maxlength => 12), 0, 0, 'LCPPort'));

    &Out::add(&lweb::FormGroup('Programming Extensions'));
    &Out::add(&lweb::FormItem('Run program<br>before lyris@', 'Run this program before processing a message to lyris@.', $lweb::cgi->textfield(-name => 'PgmBefore', -size => 55, -default => '', -maxlength => 100), 0, 0, "Runprogrambeforelyris_"));
    &Out::add(&lweb::FormItem('Run program<br>after lyris@', 'Run this program after processing a message to lyris@.', $lweb::cgi->textfield(-name => 'PgmAfter', -size => 55, -default => '', -maxlength => 100), 0, 0, "Runprogramafterlyris_"));
    &Out::add(&lweb::FormItem('Extension<br>Directory', 'Directory in which all Lyris extension scripts are to be located (please include ending slash).', $lweb::cgi->textfield(-name => 'ExtDir', -size => 45, -default => '', -maxlength => 200), 0, 0, "ExtensionsDirectory"));
    &Out::add(&lweb::FormItem('Disable<br>Extensions', 'Disable the Lyris extension mechanism?', $lweb::cgi->popup_menu(-name => 'NoExt', -default => 'F', '-values' => \@yes_no, -labels => \%ext_index), 0, 0, "DisableExtensions"));

    &Out::add(&lweb::FormGroup('Newsgroups'));
    &Out::add(&lweb::FormItem('Enable<br>Newsgroups', 'Enable lists to be accessible as Newsgroups at news://server-name/list-name ?', $lweb::cgi->popup_menu(-name => 'NoNNTP', -default => 'F', '-values' => \@yes_no, -labels => \%nntp_index), 0, 0, "EnableNewsgroups"));
    &Out::add(&lweb::FormItem('Newsgroup<br>Port', 'Define the TCP/IP port number to use for Newsgroup support. Internet standard default<br>of 119 is used if no value is given.  Change will apply after Lyris is restarted.', $lweb::cgi->textfield(-name => 'NntpRecvPort', -size => 5, -default => '119', -maxlength => 8), 0, 0, "NewsgroupPort"));

    &Out::add(&lweb::FormGroup('Miscellaneous'));
    &Out::add(&lweb::FormItem('Auto-Hold<br>users', 'Disable all auto-holding of members who bounce mail? By default, members who bounce too much<br>mail have their mail accounts held.  This can be disabled on server-wide, list-wide, or member-specific basis.<br>If you are having serious network problems, you may want to disable auto-hold until your problem is fixed. ', $lweb::cgi->popup_menu(-name => 'CleanAuto', -default => 'F', '-values' => \@yes_no, -labels => \%no_hold_index), 0, 0, "Auto_HoldUsers"));

    &Out::add('</td></tr>');

    &Out::add('<tr><td colspan=2><br>');
    $lweb::cgi->param('page', 'server_config2');
    &Out::add($lweb::cgi->hidden(-name => 'page'));

    &Out::add(&lweb::html_save_common_fields);

    &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Save').' '.$lweb::cgi->reset.' '.$lweb::cgi->submit(-name => 'button', -value => 'Do not save'));
    &Out::add('</td></tr></table>');
    &Out::add('</form>');

    &Out::add(&lweb::html_bottom_server_admin("ServerConfig"));
    &Out::send;
}

sub server_config2 {

    &lweb::RetrieveSiteLogo;
    if ($lweb::cgi->param('button') ne 'Save') {
        &lweb::server_admin;
        return;
    }

    $loop_break = $lweb::cgi->param('LoopBreak');
    if ((length($loop_break) > 0) && ($loop_break < 2)) {
        &lweb::send_server_admin_conf_page("Sorry, but the loop break setting cannot be lower<br>than 2. You tried to set it to: $loop_break", "Please go back to the previous page and try again.");
        return;
    }


    $lweb::cgi->param('Serial', uc($lweb::cgi->param('Serial')));
    if (length($lweb::cgi->param('Serial')) > 0) {
        my $IsValidSerial;
        $IsValidSerial = &lyris::ConfigSerialVerify($lweb::cgi->param('Serial'));
        if ($IsValidSerial != $lyris::success) {
            &lweb::send_server_admin_conf_page('Sorry, but "'.$lweb::cgi->param('Serial').'" is not a valid serial number.');
            return;
        }
        else {
            if (substr($lweb::cgi->param('Serial'), 0, 3) ne "ACT") {
                my $no_active_code;
                $no_active_code .= "The activation code you specified:<ul>".$lweb::cgi->param('Serial')."</ul>is a serial number, and needs to be converted into an activation code.<br>\n";
                $no_active_code .= "Please visit <a href=\"http://www.lyris.com/register.html\">http://www.lyris.com/register.html</a> in order to do this.<p>\n";
                $no_active_code .= "As of Lyris version 2.548, Lyris serial numbers must be converted into a<br>\n";
                $no_active_code .= "single-machine activation code in order to be enabled.  Once you have<br>\n";
                $no_active_code .= "obtained your activation code, it will work for all future versions of<br>\n";
                $no_active_code .= "Lyris, and you will not have to go through the process again.<p>\n";
                $no_active_code .= "Once you have obtained your activation code, you can enter it in<br>\n";
                $no_active_code .= "the previous web page, and your Lyris server will be fully enabled.\n";
                &lweb::send_server_admin_conf_page('Sorry, your settings were not saved because<br>you need to register your Lyris serial number<br>to obtain an activation code.', $no_active_code);
                return;
            }   
        }   
    }

    my $retval;
    my $ResultsMessage;
    
    @ConfigFields = ("LCPPasswd", "DNSServer", "Serial", "LCPHosts", "Rewrite", "ToRewrite", "Forward", "Url", "Relay", "Bind", "Mailspeed", "SmtpRecvPort", "PgmBefore", "PgmAfter", "CleanAuto", "NoNNTP", "NntpRecvPort", "ToForward", "ExtDir", "NoExt", "BannedFrom", "NoAddress", "LcpRecvPort", "RcvDomains", "AdminEmail", "MaxJobs", "DnsCache", "MessSize", "LogMax", "LogTime", "NoFastSendMail", "NoFastErrorMail", "NoLog", "LoopBreak", "LoopExcept");
    foreach $field (@ConfigFields) {
        $this_val = $lweb::cgi->param($field);
        $all_fields{$field} = $this_val;
        &lweb::message("field / $field : $this_val");
    }
    #&lyris::DisplayAssoc(%all_fields);
    
    %rets = &lyris::ConfigMultiUpdate(%all_fields);
    #&lyris::DisplayAssoc(%rets);
    
    foreach $field (keys %rets) {
        $ResultsMessage .= "Unable to save: '$field', message: <i>".$rets{$field}."</i><br>\n";
    }

    #&lyris::DisplayAssoc(%SerialLimits);
    my %SerialLimits;
    %SerialLimits = &lyris::ConfigSerialLimits($lweb::cgi->param('Serial'));
    my $limits;
    if (($SerialLimits{"MaxUsers"} == 0) && ($SerialLimits{"MaxLists"} == 0)) {
        $limits = "Unlimited use serial number.";
    }
    else {
        if ($SerialLimits{"MaxUsers"} == 200) {
            if (length($all_fields{'Serial'}) == 0) {
                $limits = "No Lyris activation code was specified, so Lyris is running<br>in its 'no cost evaluation' mode.<p>";
            }
            else {
                $limits = "The activation code you specified does not appear to be valid,<br>so Lyris is running in its 'no cost evaluation' mode.<p>";
            }
        }
        $limits .= "This copy of Lyris is limited to ".$SerialLimits{"MaxUsers"}." members per mailing list,<br>with no limit on the number of mailing lists.";
    }

    &lyris::ConfigReload;
    &lweb::send_server_admin_conf_page('Saved.', $limits."<p>\n".$ResultsMessage);

    return;
}



sub respond1 {
    &lweb::RetrieveSiteLogo;

    # if doc_context is 'all' then user came here from server menu, so show server global refused responds
    my %Docs;
    if ($lweb::cgi->param('respond_context') eq 'all') {
        %Reponders = &lyris::RespondBySite("all");
    }
    elsif ($lweb::cgi->param('respond_context') eq 'list') {
        %Reponders = &lyris::RespondBySite("list: ".$lweb::cgi->param('list'));
    }
    elsif ($lweb::cgi->param('respond_context') eq 'site') {
        %Reponders = &lyris::RespondBySite($lweb::cgi->param('site'));
    }
    else {
        &lweb::send_generic_conf_page('Unknown context');
        return;
    }
    my @responds = &lweb::ConvertAssoc2VSortArray(%Reponders);

    &Out::new_page('Edit, create or delete an auto-responder');
    &Out::add(&lweb::html_top_site_admin('Edit, Create or Delete an auto-responder'));

    &Out::add(&lweb::href_this_bookmark_member);
    &Out::add(&lweb::html_save_common_fields);
    $lweb::cgi->param('page', 'respond2');
    &Out::add($lweb::cgi->hidden(-name => 'page'));
    &Out::add($lweb::cgi->hidden(-name => 'respond_context'));
    &Out::add('<table border="0"><tr><td>');

    if (@responds > 0) {
        my $Size = 5;
        if (@responds < 5) { $Size = @responds };
        &Out::add($lweb::cgi->scrolling_list(-name => 'respond', '-values' => \@responds, -labels => \%Reponders, '-size' => $Size));
        &Out::add('<p>');
        &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Edit auto-responder'));
        &Out::add(' ');
        &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Clone auto-responder'));
        &Out::add('<p>');
        &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Create auto-responder'));
        &Out::add('<p>');
        &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Delete auto-responder'));
        &Out::add('<br><font size=-1>');
        &Out::add($lweb::cgi->checkbox(-name => 'confirmed', -label => '')."Are you sure? ");
        &Out::add('</font>');
    }
    else {
        &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Create auto-responder'));
    }
    &Out::add('</td></tr>');
    &Out::add('</table>');
    &Out::add('</form>');
    if ($lweb::cgi->param('respond_context') eq 'all') {
        &Out::add(&lweb::html_bottom_site_admin("Auto_Responders"));
    }
    elsif ($lweb::cgi->param('respond_context') eq 'list') {
        &Out::add(&lweb::html_bottom_list_admin("ListAutoResponders"));
    }
    else {
        &Out::add(&lweb::html_bottom_site_admin("Auto_Responder"));
    }
    &Out::send;
}

sub respond2 {

    &lweb::RetrieveSiteLogo;

    if ((length($lweb::cgi->param('respond')) < 1) && (($lweb::cgi->param('button') eq 'Delete auto-responder') || ($lweb::cgi->param('button') eq 'Edit auto-responder'))) {
        &lweb::send_site_admin_conf_page('You must first choose an auto-responder to act upon');
        return;
    }

    if ($lweb::cgi->param('button') eq 'Delete auto-responder') {

        if ($lweb::cgi->param('confirmed') ne 'on') {
            if ($lweb::cgi->param('respond_context') eq 'all') {
                &lweb::send_server_admin_conf_page('Sorry, but you did not click the<br>"Are your sure?" check box.', "In order to delete an auto-responder, you must check the<br>\"Are your sure\" check box before pressing Delete.<p>This is a safety precaution to ensure that you<br>do not accidentally delete something important.<p>Please go back to the previous page and click the<br>\"Are you sure?\" check box if you are certain you<br>want to do delete this auto-responder.  Or, you can:");
            }
            elsif ($lweb::cgi->param('respond_context') eq 'list') {
                &lweb::send_list_admin_conf_page('Sorry, but you did not click the<br>"Are your sure?" check box.', "In order to delete an auto-responder, you must check the<br>\"Are your sure\" check box before pressing Delete.<p>This is a safety precaution to ensure that you<br>do not accidentally delete something important.<p>Please go back to the previous page and click the<br>\"Are you sure?\" check box if you are certain you<br>want to do delete this auto-responder.  Or, you can:");
            }
            else {
                &lweb::send_site_admin_conf_page('Sorry, but you did not click the<br>"Are your sure?" check box.', "In order to delete an auto-responder, you must check the<br>\"Are your sure\" check box before pressing Delete.<p>This is a safety precaution to ensure that you<br>do not accidentally delete something important.<p>Please go back to the previous page and click the<br>\"Are you sure?\" check box if you are certain you<br>want to do delete this auto-responder.  Or, you can:");
            }
            return;
        }

        my $delete_result;
        $delete_result = &lyris::RespondDelete($lweb::cgi->param('respond'));

        if ($delete_result eq '1') {
            if ($lweb::cgi->param('respond_context') eq 'all') {
                &lweb::send_server_admin_conf_page('Deleted auto-responder.');
            }
            elsif ($lweb::cgi->param('respond_context') eq 'list') {
                &lweb::send_list_admin_conf_page('Deleted auto-responder.');
            }
            else {
                &lweb::send_site_admin_conf_page('Deleted auto-responder.');
            }
        }
        else {
            if ($lweb::cgi->param('respond_context') eq 'all') {
                &lweb::send_server_admin_conf_page('Failed to delete auto-responder.', &lweb::html_bug_report);
            }
            elsif ($lweb::cgi->param('respond_context') eq 'list') {
                &lweb::send_list_admin_conf_page('Failed to delete auto-responder.', &lweb::html_bug_report);
            }
            else {
                &lweb::send_site_admin_conf_page('Failed to delete auto-responder.', &lweb::html_bug_report);
            }
        }
        return;
    }
    elsif ($lweb::cgi->param('button') eq 'Create auto-responder') {
        &Out::new_page('Create a new auto-responder');
        &Out::add(&lweb::html_top_site_admin('Create a new auto-responder'));
    }
    elsif (($lweb::cgi->param('button') eq 'Edit auto-responder') || ($lweb::cgi->param('button') eq 'Clone auto-responder')) {
        my %ThisAttribs = &lyris::RespondAttribs($lweb::cgi->param('respond'));
        $lweb::cgi->param('RespondID', $ThisAttribs{'RespondID'});
        $lweb::cgi->param('EmailAddr', $ThisAttribs{'EmailAddr'});
        $lweb::cgi->param('DocTitle', $ThisAttribs{'DocTitle'});
        $lweb::cgi->param('PgmBefore', $ThisAttribs{'PgmBefore'});
        $lweb::cgi->param('PgmAfter', $ThisAttribs{'PgmAfter'});
        $lweb::cgi->param('Notify', $ThisAttribs{'Notify'});
        $lweb::cgi->param('Site', $ThisAttribs{'Site'});
        $lweb::cgi->param('List', $ThisAttribs{'List'});

        if ($lweb::cgi->param('button') eq 'Clone auto-responder') {
            &Out::new_page('Clone auto-responder'.$lweb::cgi->param('EmailAddr'));
            &Out::add(&lweb::html_top_site_admin('Clone auto-responder: "'.$lweb::cgi->param('EmailAddr').'"'));
        }
        else {
            &Out::new_page('Edit auto-responder - '.$lweb::cgi->param('EmailAddr'));
            &Out::add(&lweb::html_top_site_admin('Edit auto-responder: "'.$lweb::cgi->param('EmailAddr').'"'));
        }
    }
    else {
        if ($lweb::cgi->param('respond_context') eq 'all') {
            &lweb::send_server_admin_conf_page('Unknown context!', &lweb::html_bug_report);
            return;
        }
        elsif ($lweb::cgi->param('respond_context') eq 'list') {
            &lweb::send_list_admin_conf_page('Unknown context!', &lweb::html_bug_report);
            return;
        }
        else {
            &lweb::send_site_admin_conf_page('Unknown context!', &lweb::html_bug_report);
            return;
        }
        return;
    }

    if ($lweb::cgi->param('respond_context') eq 'list') {
        @temp_responses=('', &lweb::ArraySortAndUnDup(&lyris::DocTitleType("RESPOND", "all"), &lyris::DocTitleType("RESPOND", $lweb::cgi->param('site')), &lyris::DocTitleType("RESPOND", "list: ".$lweb::cgi->param('list'))));
    }
    else {
        @temp_responses=('', &lweb::ArraySortAndUnDup(&lyris::DocTitleType("RESPOND", "all"), &lyris::DocTitleType("RESPOND", $lweb::cgi->param('site'))));
    }
    
    my @responses;
    foreach $item(@temp_responses) {
        if (length($item) > 0) {
            push (@responses, $item);
        }
    }


    &Out::add(&lweb::href_this_bookmark_member);
    &Out::add(&lweb::TopOfGenericForm);

    if ($lweb::cgi->param('button') eq 'Create auto-responder') {
        $lweb::cgi->param('respond_state', 'create');
    }
    elsif ($lweb::cgi->param('button') eq 'Clone auto-responder') {
        $lweb::cgi->param('respond_state', 'create');
        $lweb::cgi->param('EmailAddr', $lweb::cgi->param('EmailAddr')."-clone");
    }
    elsif ($lweb::cgi->param('button') eq 'Edit auto-responder') {
        $lweb::cgi->param('respond_state', 'edit');
        &Out::add($lweb::cgi->hidden(-name => 'RespondID'));
    }
    else {
        &lweb::send_generic_conf_page('Unknown context!', &lweb::html_bug_report);
        return;
    }

    $ResponseCount = @responses;

    @responses = (@responses, "nothing");

    &Out::add(&lweb::FormItem('Email Address', 'Email address that should reply with a document (eg: "sales")', $lweb::cgi->textfield(-name => 'EmailAddr', -size => 40, -maxlength => 250), 1, 0, 'EmailAddress'));
    &Out::add(&lweb::FormItem('Response', 'Response to mail back (from documents)', $lweb::cgi->popup_menu(-name => 'DocTitle', '-values' => \@responses), 1, 0, 'Response2'));
    &Out::add(&lweb::FormItem('Notify', 'Email addresses of people to notify when auto-responder is used', $lweb::cgi->textarea(-name => 'Notify', -columns => 50, -rows => 2), 0, 0, 'Notify2'));
    &Out::add(&lweb::FormItem('Run a program<br>before', 'Optional: run a program before processing this auto-responder', $lweb::cgi->textfield(-name => 'PgmBefore', -size => 55, -maxlength => 250), 0, 0, 'Runaprogrambefore2'));
    &Out::add(&lweb::FormItem('Run a program<br>after', 'Optional: run a program after processing this auto-responder', $lweb::cgi->textfield(-name => 'PgmAfter', -size => 55, -maxlength => 250), 0, 0, 'Runaprogramafter2'));
    &Out::add('<tr><td colspan=2><br>');
    &Out::add(&lweb::html_save_common_fields);
    $lweb::cgi->param('page', 'respond3');
    &Out::add($lweb::cgi->hidden(-name => 'page'));
    &Out::add($lweb::cgi->hidden(-name => 'respond_state'));
    &Out::add($lweb::cgi->hidden(-name => 'respond_context'));
    &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Save').' '.$lweb::cgi->reset.' '.$lweb::cgi->submit(-name => 'button', -value => 'Do not save'));
    &Out::add('</td></tr>');
    &Out::add('</table>');
    &Out::add('</form>');
    #&Out::add($lweb::cgi->endform);

    &Out::add(&lweb::html_bottom_site_admin("CreateAuto_Responder"));
    &Out::send;
}

sub respond3 {

    &lweb::RetrieveSiteLogo;
    my %ThisAttribs;
    $ThisAttribs{'EmailAddr'} = $lweb::cgi->param('EmailAddr');
    $ThisAttribs{'DocTitle'} = $lweb::cgi->param('DocTitle');
    $ThisAttribs{'RespondID'} = $lweb::cgi->param('RespondID');
    $ThisAttribs{'PgmBefore'} = $lweb::cgi->param('PgmBefore');
    $ThisAttribs{'PgmAfter'} = $lweb::cgi->param('PgmAfter');
    $ThisAttribs{'Notify'} = $lweb::cgi->param('Notify');

    if ($lweb::cgi->param('respond_context') eq 'all') {
        $ThisAttribs{'Site'} = 'all';
    }
    elsif ($lweb::cgi->param('respond_context') eq 'list') {
        $ThisAttribs{'Site'} = 'list: '.$lweb::cgi->param('list');
    }
    else {
        $ThisAttribs{'Site'} = $lweb::cgi->param('site');
    }

    if ($lweb::cgi->param('button') ne 'Save') {
        if ($lweb::cgi->param('respond_context') eq 'all') {
            &lweb::server_admin;
            return;
        }
        elsif ($lweb::cgi->param('respond_context') eq 'list') {
            &lweb::list_admin2;
            return;
        }
        else {
            &lweb::site_admin2;
            return;
        }
    }
    else {
        # check to see if this autoresponder already exists on this server
        %temp_attribs = &lyris::RespondBySite("");
        my $already_exists = 0;
        #foreach $key(keys(%temp_attribs)) {
        #    $first_part = uc(&lweb::Trim($temp_attribs{$key}));
        #    $second_part = uc(&lweb::Trim($ThisAttribs{'EmailAddr'}));
            #if ($first_part eq $second_part) {
            #    if ($lweb::cgi->param('respond_context') eq 'all') {
            #        &lweb::send_server_admin_conf_page('Sorry, but the email address "'.$ThisAttribs{'EmailAddr'}.'"<br>is already being used.', "Please go back to the previous page and<br>choose a different email address.<p>Or, press button to:");
            #    }
            #    elsif ($lweb::cgi->param('respond_context') eq 'list') {
            #        &lweb::send_list_admin_conf_page('Sorry, but the email address "'.$ThisAttribs{'EmailAddr'}.'"<br>is already being used.', "Please go back to the previous page and<br>choose a different email address.<p>Or, press button to:");
            #    }
            #    else {
            #        &lweb::send_site_admin_conf_page('Sorry, but the email address "'.$ThisAttribs{'EmailAddr'}.'"<br>is already being used.', "Please go back to the previous page and<br>choose a different email address.<p>Or, press button to:");
            #    }
            #    return;
            #}

        #}

        if (index($ThisAttribs{'EmailAddr'}, " ") > 0) {
            if ($lweb::cgi->param('respond_context') eq 'all') {
                &lweb::send_server_admin_conf_page('The Email Address field should not have<br>any spaces in it.', "Please go back to the previous page and fix this.<p>Or, press button to:");
            }
            elsif ($lweb::cgi->param('respond_context') eq 'list') {
                &lweb::send_list_admin_conf_page('The Email Address field should not have<br>any spaces in it.', "Please go back to the previous page and fix this.<p>Or, press button to:");
            }
            else {
                &lweb::send_site_admin_conf_page('The Email Address field should not have<br>any spaces in it.', "Please go back to the previous page and fix this.<p>Or, press button to:");
            }
            return;
        }

        if (index($ThisAttribs{'EmailAddr'}, '@') > 0) {
            if ($lweb::cgi->param('respond_context') eq 'all') {
                &lweb::send_server_admin_conf_page('The Email Address field should not have a "@" in it.<br>It should be a single word, such as "brochure" or "prices" ', "Please go back to the previous page and fix this.<p>Or, press button to:");
            }
            elsif ($lweb::cgi->param('respond_context') eq 'list') {
                &lweb::send_list_admin_conf_page('The Email Address field should not have a "@" in it.<br>It should be a single word, such as "brochure" or "prices" ', "Please go back to the previous page and fix this.<p>Or, press button to:");
            }
            else {
                &lweb::send_site_admin_conf_page('The Email Address field should not have a "@" in it.<br>It should be a single word, such as "brochure" or "prices" ', "Please go back to the previous page and fix this.<p>Or, press button to:");
            }
            return;
        }

        if ((length($ThisAttribs{'EmailAddr'}) < 1) || (length($ThisAttribs{'DocTitle'}) < 1)) {
            if ($lweb::cgi->param('respond_context') eq 'all') {
                &lweb::send_server_admin_conf_page('The EmailAddr and Response fields must be filled in.', "Please go back to the previous page and enter these fields.<p>Or, press button to:");
            }
            elsif ($lweb::cgi->param('respond_context') eq 'list') {
                &lweb::send_list_admin_conf_page('The EmailAddr and Response fields must be filled in.', "Please go back to the previous page and enter these fields.<p>Or, press button to:");
            }
            else {
                &lweb::send_site_admin_conf_page('The EmailAddr and Response fields must be filled in.', "Please go back to the previous page and enter these fields.<p>Or, press button to:");
            }
            return;
        }

        if ($lweb::cgi->param('respond_state') eq 'create') {
            my $delete_result;
            my $save_result;
            $respond_id = &lyris::RespondCreate(%ThisAttribs);

            if ($respond_id > 0) {
                if ($lweb::cgi->param('respond_context') eq 'all') {
                    &lweb::send_server_admin_conf_page("Saved.");
                }
                elsif ($lweb::cgi->param('respond_context') eq 'list') {
                    &lweb::send_list_admin_conf_page("Saved.");
                }
                else {
                    &lweb::send_site_admin_conf_page("Saved.");
                }
            }
            else {
                if ($lweb::cgi->param('respond_context') eq 'all') {
                    &lweb::send_server_admin_conf_page('Save failed!', &lweb::html_bug_report);
                }
                elsif ($lweb::cgi->param('respond_context') eq 'list') {
                    &lweb::send_list_admin_conf_page('Save failed!', &lweb::html_bug_report);
                }
                else {
                    &lweb::send_site_admin_conf_page('Save failed!', &lweb::html_bug_report);
                }
            }
            return;
        }
        elsif ($lweb::cgi->param('respond_state') eq 'edit') {
            my $delete_result;
            my $save_result;
            $save_result = &lyris::RespondUpdate(%ThisAttribs);

            if ($save_result eq '1') {
                if ($lweb::cgi->param('respond_context') eq 'all') {
                    &lweb::send_server_admin_conf_page("Saved.");
                }
                elsif ($lweb::cgi->param('respond_context') eq 'list') {
                    &lweb::send_list_admin_conf_page("Saved.");
                }
                else {
                    &lweb::send_site_admin_conf_page("Saved.");
                }
            }
            else {
                if ($lweb::cgi->param('respond_context') eq 'all') {
                    &lweb::send_server_admin_conf_page('Save failed!', &lweb::html_bug_report);
                }
                elsif ($lweb::cgi->param('respond_context') eq 'list') {
                    &lweb::send_list_admin_conf_page('Save failed!', &lweb::html_bug_report);
                }
                else {
                    &lweb::send_site_admin_conf_page('Save failed!', &lweb::html_bug_report);
                }
            }
            return;
        }
        else {
            if ($lweb::cgi->param('respond_context') eq 'all') {
                &lweb::send_server_admin_conf_page('Unknown command!', &lweb::html_bug_report);
                return;
            }
            elsif ($lweb::cgi->param('respond_context') eq 'list') {
                &lweb::send_list_admin_conf_page('Unknown command!', &lweb::html_bug_report);
                return;
            }
            else {
                &lweb::send_site_admin_conf_page('Unknown command!', &lweb::html_bug_report);
                return;
            }
        }

    }
}


sub list_moderate1 {
    my @ids;

    if ($lweb::cgi->param('button') eq 'Go to list admin menu') {
        &list_admin2;
        return;
    }
    elsif ($lweb::cgi->param('button') eq 'View Message') {
        &list_moderate2;
        return;
    }
    elsif ($lweb::cgi->param('button') eq 'Approve') {
        @ids = $lweb::cgi->param('MessageID');
        foreach $id(@ids) {
            &lyris::ModerateApprove($id);
        }
    }
    elsif ($lweb::cgi->param('button') eq 'Reject') {
        @ids = $lweb::cgi->param('MessageID');
        foreach $id(@ids) {
            &lyris::ModerateReject($id);
        }
    }

    &lweb::RetrieveSiteLogo;

    if ($lweb::cgi->param('DisplayAtOnce') < 1) {
        $lweb::cgi->param('DisplayAtOnce', 10);
    }

    my $moderate_min;
    my $moderate_max;

    my %moderates = &lyris::ModerateAllText($lweb::cgi->param('list'));
    my @moderate_keys = keys(%moderates);

    &Out::new_page('Moderated Messages');
    &Out::add(&lweb::html_top_site_admin('Moderated Messages'));

    &Out::add(&lweb::href_this_bookmark);
    &Out::add(&lweb::html_save_common_fields);
    $lweb::cgi->param('page', 'list_moderate1');
    &Out::add($lweb::cgi->hidden(-name => 'page'));
    &Out::add('<table border="0"><tr><td>');

    if (@moderate_keys > 0) {
        &Out::add('<h3>Messages to be Moderated:</h3>');

        my $size = 20;
        if (@moderate_keys < 20) {
            $size = @moderate_keys;
        }

        &Out::add($lweb::cgi->scrolling_list(-name => 'MessageID', '-values' => \@moderate_keys, -labels => \%moderates, -default => $moderate_keys[0], 'multiple' => 'true', '-size' => $size));
        &Out::add('<p>');
        &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Approve'));
        &Out::add(' ');
        &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Reject'));
        &Out::add('<p>');
        &Out::add($lweb::cgi->submit(-name => 'button', -value => 'View Message'));
        &Out::add('<p>');
        &Out::add('</td></tr><tr><td valign=top>');
    }
    else {
        &Out::add('<h3>No Messages are waiting to be moderated.</h3>');
    }

    &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Go to list admin menu'));
    &Out::add('</td></tr><tr><td valign=top>');

    &Out::add('</td></tr>');
    &Out::add('</table>');
    &Out::add('</form>');
    #&Out::add($lweb::cgi->endform);
    &Out::add(&lweb::html_bottom_site_admin("ModeratedMessages"));
    &Out::send;
}

sub list_moderate2 {

    &lweb::RetrieveSiteLogo;
    my $edit_mess = 0;

    if (length($lweb::cgi->param('MessageID')) < 1) {
        &lweb::send_list_admin_conf_page('You must first choose a message to view');
        return;
    }
    elsif ($lweb::cgi->param('button') eq 'Moderated Menu') {
        &list_moderate1;
        return;
    }
    elsif ($lweb::cgi->param('button') eq 'Edit Message') {
        $edit_mess = 1;
    }
    elsif ($lweb::cgi->param('button') eq 'Save changes') {
        my %ThisAttribs = &lyris::ModerateAttribs($lweb::cgi->param('MessageID'));
        my $hdr = $lweb::cgi->param('HdrAll');
        if ($hdr =~ /Subject: (.*?)[\n\r]/i) {
            $ThisAttribs{'HdrSubject'} = $1;
        }
        if ($hdr =~ /From: (.*?)[\n\r]/i) {
            $ThisAttribs{'HdrFrom'} = $1;
        }
        $ThisAttribs{'HdrAll'} = $lweb::cgi->param('HdrAll');
        $ThisAttribs{'Body'} = $lweb::cgi->param('Body');
        &lyris::ModerateUpdate(%ThisAttribs);
    }
    elsif ($lweb::cgi->param('button') eq 'Reschedule') {
        my %AppAttribs = &lyris::ModerateAttribs($lweb::cgi->param('MessageID'));
        my $app_time = $lweb::cgi->param('rel_year').$lweb::cgi->param('rel_month').$lweb::cgi->param('rel_day').$lweb::cgi->param('rel_hour').$lweb::cgi->param('rel_minute');
        $AppAttribs{'AutoApDate'} = $app_time;
        &lyris::ModerateUpdate(%AppAttribs);
    }
    elsif ($lweb::cgi->param('button') eq 'Set Resubmit') {
        my %AppAttribs = &lyris::ModerateAttribs($lweb::cgi->param('MessageID'));
        $AppAttribs{'ReSubmit'} = ($lweb::cgi->param('ReSubmit'));
        &lyris::ModerateUpdate(%AppAttribs);
    }
    elsif ($lweb::cgi->param('button') eq 'Set Date: Rewrite') {
        my %AppAttribs = &lyris::ModerateAttribs($lweb::cgi->param('MessageID'));
        $AppAttribs{'ModHdrDate'} = ($lweb::cgi->param('ModHdrDate'));
        &lyris::ModerateUpdate(%AppAttribs);
    }
    elsif ($lweb::cgi->param('button') eq 'List Admin menu') {
        &list_admin2;
        return;
    }
    elsif ($lweb::cgi->param('button') eq 'Approve') {
        $id = $lweb::cgi->param('MessageID');
        &lyris::ModerateApprove($id);
        @moderates=&lyris::ModerateAll($lweb::cgi->param('list'));
        if (@moderates < 1) {
            &lweb::send_list_admin_conf_page('No more messages to moderate');
            return;
        }
        $lweb::cgi->param('MessageID', $moderates[0] );
    }
    elsif ($lweb::cgi->param('button') eq 'Reject') {
        $id = $lweb::cgi->param('MessageID');
        &lyris::ModerateReject($id);
        @moderates=&lyris::ModerateAll($lweb::cgi->param('list'));
        if (@moderates < 1) {
            &lweb::send_list_admin_conf_page('No more messages to moderate');
            return;
        }
        $lweb::cgi->param('MessageID', $moderates[0] );
    }

    my %ThisAttribs = &lyris::ModerateAttribs($lweb::cgi->param('MessageID'));
    $lweb::cgi->param('HdrAll', $ThisAttribs{'HdrAll'});
    $lweb::cgi->param('Body', $ThisAttribs{'Body'});
    $lweb::cgi->param('HdrFrom', $ThisAttribs{'HdrFrom'});
    $lweb::cgi->param('HdrSubject', $ThisAttribs{'HdrSubject'});
    $lweb::cgi->param('AutoApDate', $ThisAttribs{'AutoApDate'});
    $lweb::cgi->param('ReSubmit', $ThisAttribs{'ReSubmit'});
    $lweb::cgi->param('ModHdrDate', $ThisAttribs{'ModHdrDate'});

    my $tmp_auto_ap_date = $lweb::cgi->param('AutoApDate');
    $tmp_auto_ap_date =~ /(\d\d\d\d)(\d\d)(\d\d)(\d\d)(\d\d)/;
    my $rel_year = $1;
    my $rel_month = $2;
    my $rel_day = $3;
    my $rel_hour = $4;
    my $rel_minute = $5;

    &Out::new_page('View Message to Moderate');

    # find the Date: header
    my $hdr = $lweb::cgi->param('HdrAll');
    if ($hdr =~ /Date: (.*?)[\n\r]/i) {
        $tmpDate = $1;
    }


    my @ids = split(/\|/,$lweb::cgi->param('MessageIDs'));
    #$id_count = @ids;
    &Out::add(&lweb::html_top_site_admin('View Message to Moderate'));

    my $tmpAuthor = '<a href="mailto:'.$lweb::cgi->escapeHTML($lweb::cgi->param('HdrFrom')).'">'.$lweb::cgi->escapeHTML($lweb::cgi->param('HdrFrom')).'</a>';
    &Out::add(&lweb::TopOfGenericForm);

    &Out::add(&lweb::href_this_bookmark);
    &Out::add(&lweb::html_save_common_fields);
    $lweb::cgi->param('page', 'list_moderate2');


    if ($edit_mess == 1) {
        &Out::add(&lweb::FormItem('Header', 'Header of the email message. ',$lweb::cgi->textarea(-name => 'HdrAll', -columns => 75, -rows => 5, '-wrap' => 'virtual'), 0, 1));
        &Out::add(&lweb::FormItem('Body', 'Body text of the email message. ', $lweb::cgi->textarea(-name => 'Body', -columns => 75, -rows => 15, '-wrap' => 'virtual'), 0, 1));
    }
    else {
        #&Out::add(&lweb::FormItem('Automatic<br>Approval Time', 'Date and time this message will be automatically approved.', $tmp_auto_ap_date));
        my $disp_date = ($rel_year+0).'/'.($rel_month+0).'/'.($rel_day+0).' '.($rel_hour+0).':'.$rel_minute;
        &Out::add(&lweb::FormItem('Approval Time', 'Date and time this message will be automatically approved.', $disp_date));
        &Out::add(&lweb::FormItem('From', '', $tmpAuthor));
        if (length($tmpDate) > 0) {
            &Out::add(&lweb::FormItem('Date', '', $tmpDate));
        }

        &Out::add(&lweb::FormItem('Subject', '', $lweb::cgi->escapeHTML($lweb::cgi->param('HdrSubject'))));
        &Out::add(&lweb::FormItem('Body', '', '<pre>'.$lweb::cgi->param('Body').'<pre>'));
    };

    &Out::add('<tr><td colspan=2><br>');


    $lweb::cgi->param('page', 'list_moderate2');
    &Out::add($lweb::cgi->hidden('page'));
    &Out::add(&lweb::html_save_common_fields);
    &Out::add($lweb::cgi->hidden('MessageID'));
    if ($edit_mess == 1) {
        &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Save changes'));
        &Out::add(' ');
        &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Do not save changes'));
        &Out::add($lweb::cgi->reset);
        &Out::add('<p>');

        &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Moderated Menu'));
        &Out::add('<p>');
        &Out::add($lweb::cgi->submit(-name => 'button', -value => 'List Admin menu'));
    }
    else {
        &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Approve'));
        &Out::add(' ');
        &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Reject'));
        &Out::add(' ');
        &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Edit Message'));
        &Out::add(' ');

        &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Moderated Menu'));
        &Out::add(' ');
        &Out::add($lweb::cgi->submit(-name => 'button', -value => 'List Admin menu'));
        &Out::add('<p>');


        # change auto-approval date
        my @rel_hour = ('00', '01', '02', '03', '04', '05', '06', '07', '08', '09', '10', '11', '12', '13', '14', '15', '16', '17', '18', '19', '20', '21', '22', '23', '00');
        my %rel_hour_index = ('00' => 'midnight (0:00)', '01' => '1 AM (1:00)', '02' => '2 AM (2:00)', '03' => '3 AM (3:00)', '04' => '4 AM (4:00)', '05' => '5 AM (5:00)', '06' => '6 AM (6:00)', '07' => '7 AM (7:00)', '08' => '8 AM (8:00)', '09' => '9 AM (9:00)', '10' => '10 AM (10:00)', '11' => '11 AM (11:00)', '12' => 'noon (12:00)', '13' => '1 PM (13:00)', '14' => '2 PM (14:00)', '15' => '3 PM (15:00)', '16' => '4 PM (16:00)', '17' => '5 PM (17:00)', '18' => '6 PM (18:00)', '19' => '7 PM (19:00)', '20' => '8 PM (20:00)', '21' => '9 PM (21:00)', '22' => '10 PM (22:00)', '23' => '11 PM (23:00)' );
        my @rel_year = ('1998', '1999', '2000', '2001', '2002', '2003', '2004', '2005', '2006', '2007', '2008', '2009', '2010', '2011', '2012', '2013', '2014', '2015', '2016', '2017', '2018', '2019', '2020');
        my @rel_minute = ('00', '10', '20', '30', '40', '50');
        my %rel_minute_index = ('00' => '00 minutes', '10' => '10 minutes', '20' => '20 minutes', '30' => '30 minutes', '40' => '40 minutes', '50' => '50 minutes');
        my @rel_day = ('01', '02', '03', '04', '05', '06', '07', '08', '09', '10', '11', '12', '13', '14', '15', '16', '17', '18', '19', '20', '21', '22', '23', '24', '25', '26', '27', '28', '29', '30', '31');
        my @rel_month = ('01', '02', '03', '04', '05', '06', '07', '08', '09', '10', '11', '12');
        my %rel_month_index = ('01' => 'January', '02' => 'February', '03' => 'March', '04' => 'April', '05' => 'May', '06' => 'June', '07' => 'July', '08' => 'August', '09' => 'September', '10' => 'October', '11' => 'November', '12' => 'December');
        #$tmp_auto_ap_date =~ /(.*)\.(.*)\.(.*) (.*):(.*)/;
        $lweb::cgi->param('rel_year', $rel_year);
        $lweb::cgi->param('rel_month', $rel_month);
        $lweb::cgi->param('rel_day', $rel_day);
        $lweb::cgi->param('rel_hour', $rel_hour);
        $lweb::cgi->param('rel_hour', $rel_hour);
        $lweb::cgi->param('rel_minute', $rel_minute);
        $items = '<b>Set automatic approval date and time:</b><br> ';
        $items .= $lweb::cgi->popup_menu(-name => 'rel_month', -default => 0, '-values' => \@rel_month, -labels => \%rel_month_index);
        $items .= $lweb::cgi->popup_menu(-name => 'rel_day', -default => 1, '-values' => \@rel_day);
        $items .= $lweb::cgi->popup_menu(-name => 'rel_year', -default => 1999, '-values' => \@rel_year);
        #$items .= ' - Time: ';
        $items .= $lweb::cgi->popup_menu(-name => 'rel_hour', -default => 0, '-values' => \@rel_hour, -labels => \%rel_hour_index);
        $items .= $lweb::cgi->popup_menu(-name => 'rel_minute', -default => 0, '-values' => \@rel_minute, -labels => \%rel_minute_index);
        $items .= ' ';
        &Out::add($items);
        &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Reschedule'));
        &Out::add('<hr>');

        # Date: header rewrite
        &Out::add("<b>Should Lyris rewrite the message Date: header to match the approval date and time?</b><br>\n");
        my %ModHdrDate_index = ('F' => 'No, do not rewrite; leave the Date: header untouched', 'T' => 'Yes, rewrite the Date: header; have it match the approval date and time');
        my @ModHdrDate_keys = ('F', 'T');
        &Out::add($lweb::cgi->popup_menu(-name => 'ModHdrDate', -default => 'F', '-values' => \@ModHdrDate_keys, -labels => \%ModHdrDate_index));
        &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Set Date: Rewrite'));
        &Out::add('<hr>');


        # resubmission logic
        $submit_day_labels{0} = "do not automatically resubmit this document after it has been approved (default)";
        $submit_day_labels{1} = "after approval, resubmit document and set auto-approval for 1 day from then";
        $submit_day_labels{365} = "after approval, resubmit document and set auto-approval for 1 year from then";
        for ($each_day = 2; $each_day < 365; $each_day++) {
            $submit_day_labels{$each_day} = "after approval, resubmit document and set auto-approval for $each_day days from then";
        }
        @submit_day_keys = sort numerically keys %submit_day_labels;

        &Out::add("<b>(optional) Set automatic resubmission:</b><br>\n");
        &Out::add($lweb::cgi->popup_menu(-name => 'ReSubmit', -default => 0, '-values' => \@submit_day_keys, -labels => \%submit_day_labels));
        &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Set Resubmit'));
        &Out::add('<hr>');

    }

    #&Out::add($lweb::cgi->submit(-name => 'button', -value => 'Moderated Menu'));
    #&Out::add('<p>');
    #&Out::add($lweb::cgi->submit(-name => 'button', -value => 'List Admin menu'));
    &Out::add('</td></tr>');
    &Out::add('</table>');
    &Out::add('</form>');
    #&Out::add($lweb::cgi->endform);

    &Out::add(&lweb::html_bottom_site_admin(""));
    &Out::send;
}


sub outgoing_mail {

    my $ViewButtonText = 'View selected message';

    if ($lweb::cgi->param('button') eq $ViewButtonText) {
        &lweb::outgoing_mail2;
        return;
    }

    &lweb::RetrieveSiteLogo;

    &Out::new_page('Outgoing Email Messages');
    &Out::add(&lweb::html_top_server_admin('Messages Lyris is Sending (Outgoing Email)'));

    &Out::add('<table border="0">');

    &Out::add(&lweb::href_this_bookmark);
    &Out::add(&lweb::html_save_common_fields);

    $lweb::cgi->param('page', 'Outgoing Mail');
    &Out::add($lweb::cgi->hidden(-name => 'page'));

    my %sort_type_keys_labels = ("ID" => "Sort by ID", "Date" => "Sort by Date", "Type" => "Sort by Type:", "To"=>"Sort by To:", "Status"=>"Sort by Status", "List"=>"Sort by List", "Subject"=>"Sort by Subject", "Retries"=>"Sort by Retries");
    my @sort_type_keys = ("ID", "Date", "Type", "To", "Status", "List", "Subject", "Retries");

    my @show_number_keys = (10, 20, 30, 50, 100, 200, 300, 400, 500, 750, 1000, 2000, 3000, 4000, 5000);
    foreach $item(@show_number_keys) {
        $show_number_keys_labels{$item} = "Show up to $item items";
    }

    $show_number = $lweb::cgi->param('show_number');
    if ($show_number == 0) {
        $show_number = 20;
        $lweb::cgi->param('show_number', $show_number);
    }

    &Out::add('<tr><td></td><td colspan=7>');
    
    my $list;
    my @show_type_keys;
    my %show_type_keys_labels;
    my $show_type;
    my $access_mode = $lweb::cgi->param('mail_access_mode');
    if ($access_mode eq 'list') {
        $list = $lweb::cgi->param('list');
        $show_type = $lweb::cgi->param('show_type');
        if ($show_type eq '') {
            $show_type = "Active: $list";
            $lweb::cgi->param('show_type', $show_type);
        }

        push (@show_type_keys, "Unsent: $list");
        $show_type_keys_labels{"Unsent: $list"} = "$list: unsent postings";
        push (@show_type_keys, "Active: $list");
        $show_type_keys_labels{"Active: $list"} = "$list: pending postings";
        push (@show_type_keys, "Sent: $list");
        $show_type_keys_labels{"Sent: $list"} = "$list: sent postings";
        push (@show_type_keys, "Postings: $list");
        $show_type_keys_labels{"Postings: $list"} = "$list: all postings";
        push (@show_type_keys, "List: $list");
        $show_type_keys_labels{"List: $list"} = "$list: all messages";
    }
    elsif ($access_mode eq 'server') {
        $show_type = $lweb::cgi->param('show_type');
        if ($show_type eq '') {
            $show_type = 'postings-active';
            $lweb::cgi->param('show_type', $show_type);
        }
    
        %show_type_keys_labels = ("all" => "Show all messages", "all-active" => "Show all pending messages", "postings" => "Show all postings", "postings-active" => "Show all pending postings", "postings-sent" => "Show all sent postings", "postings-unsent" => "Show all unsent postings", "list" => "Show all list", "not-list" => "Show all not list");
        @show_type_keys = ("postings", "postings-active", "postings-sent", "postings-unsent", "all-active", "all");
    
        my @lists=&lyris::ListAll;
        foreach $list (@lists) {
            push (@show_type_keys, "Unsent: $list");
            $show_type_keys_labels{"Unsent: $list"} = "$list: unsent postings";
            push (@show_type_keys, "Active: $list");
            $show_type_keys_labels{"Active: $list"} = "$list: pending postings";
            push (@show_type_keys, "Sent: $list");
            $show_type_keys_labels{"Sent: $list"} = "$list: sent postings";
            push (@show_type_keys, "Postings: $list");
            $show_type_keys_labels{"Postings: $list"} = "$list: all postings";
            push (@show_type_keys, "List: $list");
            $show_type_keys_labels{"List: $list"} = "$list: all messages";
        }
        #&Out::add($lweb::cgi->popup_menu(-name => 'show_type', '-labels' => \%show_type_keys_labels, '-values' => \@show_type_keys));

    }
    else {
        &lweb::send_generic_conf_page('Unknown access mode: '.$access_mode);
        return;
    }

    &Out::add($lweb::cgi->hidden(-name => 'mail_access_mode'));
    &Out::add($lweb::cgi->popup_menu(-name => 'show_type', '-labels' => \%show_type_keys_labels, '-values' => \@show_type_keys).$lweb::cgi->popup_menu(-name => 'show_number', '-labels' => \%show_number_keys_labels, '-values' => \@show_number_keys).$lweb::cgi->popup_menu(-name => 'sort_type', '-labels' => \%sort_type_keys_labels, '-values' => \@sort_type_keys).$lweb::cgi->submit(-name => 'button', -value => 'Show'));
    &Out::add('</td></tr><tr><td></td><td colspan=7>');
    &Out::add($lweb::cgi->submit(-name => 'button', -value => $ViewButtonText));
    
    &Out::add('</td></tr>');

    my $dark_color = "d2d2d2";

    my $color_id = "e2e2e2";
    my $color_date = "e2e2e2";
    my $color_retries = "e2e2e2";
    my $color_type = "e2e2e2";
    my $color_to = "e2e2e2";
    my $color_status = "e2e2e2";
    my $color_subject = "e2e2e2";
    my $color_list = "e2e2e2";
    my %in;

    if ($show_type eq 'all') {
        %in = &lyris::OutMailSummary($show_number);
        #&lyris::DisplayAssoc(%in);
    }
    else {
        if ($show_type eq 'postings') {
            %in = &lyris::OutMailSummaryType("list", $show_number);
            #&lyris::DisplayAssoc(%in);
        }
        elsif ($show_type eq 'postings-sent') {
            %in = &lyris::OutMailSummaryStatusType("done", "list", $show_number);
            #&lyris::DisplayAssoc(%in);
        }
        elsif ($show_type eq 'postings-active') {
            %in = &lyris::OutMailSummaryStatusType("pending", "list", $show_number);
            #&lyris::DisplayAssoc(%in);
        }
        elsif ($show_type eq 'postings-unsent') {
            %in = &lyris::OutMailSummaryStatusType("new,pending,retry", "list", $show_number);
            #&lyris::DisplayAssoc(%in);
        }
        elsif ($show_type eq 'postings-unsent') {
            %in = &lyris::OutMailSummaryType("list", $show_number);
            #&lyris::DisplayAssoc(%in);
        }
        elsif ($show_type =~ /Unsent: (.*)/) {
            $list = $1;
            %in = &lyris::OutMailSummaryStatusListType("new,pending,retry", "list", $list, $show_number);
            #&lyris::DisplayAssoc(%in);
        }
        elsif ($show_type =~ /Sent: (.*)/) {
            $list = $1;
            %in = &lyris::OutMailSummaryStatusListType("done", "list", $list, $show_number);
            #&lyris::DisplayAssoc(%in);
        }
        elsif ($show_type =~ /Active: (.*)/) {
            $list = $1;
            %in = &lyris::OutMailSummaryStatusListType("pending", "list", $list, $show_number);
            #&lyris::DisplayAssoc(%in);
        }
        elsif ($show_type =~ /Postings: (.*)/) {
            $list = $1;
            %in = &lyris::OutMailSummaryListType($list, "list", $show_number);
            #&lyris::DisplayAssoc(%in);
        }
        elsif ($show_type =~ /List: (.*)/) {
            $list = $1;
            %in = &lyris::OutMailSummaryList($list, $show_number);
            #&lyris::DisplayAssoc(%in);
        }
        else {
            if ($show_type eq 'not-list') {
                $list_to_find = '';
            }
            else {
                $list_to_find = substr($show_type, 6, 99);
            }
    
            %in = &lyris::OutMailSummary($show_number);
            #&lyris::DisplayAssoc(%in);
        
            foreach $key (keys(%in)) {
                $This_line = $in{$key};
                $This_line =~ s/[\n\r\t]/ /g;
                $This_line =~ /l\[(.*)\]l y\[(.*)\]y d\[(.*)\]d a\[(.*)\]a t\[(.*)\]t s\[(.*)\]s r\[(.*)\]r/;
                $list = $1;
    
                if ($show_type eq 'list') {
                    if (length($list) > 0) {
                        $new_in{$key} = $in{$key};
                    }
                }
                elsif ($list eq $list_to_find) {
                    $new_in{$key} = $in{$key};
                }
            }
            %in = %new_in;
        }
    }

    my $sort_type = $lweb::cgi->param('sort_type');

    my @keys;

    if ($sort_type eq 'Type') {
        $color_type = $dark_color;
        foreach $key (keys(%in)) {
            $This_line = $in{$key};
            $This_line =~ s/[\n\r\t]/ /g;
            $This_line =~ /l\[(.*)\]l y\[(.*)\]y d\[(.*)\]d a\[(.*)\]a t\[(.*)\]t s\[(.*)\]s r\[(.*)\]r/;
            $sort_line = $2 . $key;
            $tmp_array{$key} = $sort_line;
        }
        #&lyris::DisplayAssoc(%tmp_array);
        @keys = &lweb::ConvertAssoc2VSortArray(%tmp_array);
    }
    elsif ($sort_type eq 'To') {
        $color_to = $dark_color;
        foreach $key (keys(%in)) {
            $This_line = $in{$key};
            $This_line =~ s/[\n\r\t]/ /g;
            $This_line =~ /l\[(.*)\]l y\[(.*)\]y d\[(.*)\]d a\[(.*)\]a t\[(.*)\]t s\[(.*)\]s r\[(.*)\]r/;
            ($to, $this_name) = &SplitRfcEmailAddress($5);
            $sort_line = $to . $key;
            $tmp_array{$key} = $sort_line;
        }
        #&lyris::DisplayAssoc(%tmp_array);
        @keys = &lweb::ConvertAssoc2VSortArray(%tmp_array);
    }
    elsif ($sort_type eq 'Status') {
        $color_status = $dark_color;
        foreach $key (keys(%in)) {
            $This_line = $in{$key};
            $This_line =~ s/[\n\r\t]/ /g;
            $This_line =~ /l\[(.*)\]l y\[(.*)\]y d\[(.*)\]d a\[(.*)\]a t\[(.*)\]t s\[(.*)\]s r\[(.*)\]r/;
            $sort_line = $4 . $key;
            $tmp_array{$key} = $sort_line;
        }
        #&lyris::DisplayAssoc(%tmp_array);
        @keys = &lweb::ConvertAssoc2VSortArray(%tmp_array);
    }
    elsif ($sort_type eq 'Subject') {
        $color_subject = $dark_color;
        foreach $key (keys(%in)) {
            $This_line = $in{$key};
            $This_line =~ s/[\n\r\t]/ /g;
            $This_line =~ /l\[(.*)\]l y\[(.*)\]y d\[(.*)\]d a\[(.*)\]a t\[(.*)\]t s\[(.*)\]s r\[(.*)\]r/;
            $sort_line = $6 . $key;
            $tmp_array{$key} = $sort_line;
        }
        #&lyris::DisplayAssoc(%tmp_array);
        @keys = &lweb::ConvertAssoc2VSortArray(%tmp_array);
    }
    elsif ($sort_type eq 'Date') {
        $color_date = $dark_color;
        foreach $key (keys(%in)) {
            $This_line = $in{$key};
            $This_line =~ s/[\n\r\t]/ /g;
            $This_line =~ /l\[(.*)\]l y\[(.*)\]y d\[(.*)\]d a\[(.*)\]a t\[(.*)\]t s\[(.*)\]s r\[(.*)\]r/;
            $sort_line = $3 . $key;
            $tmp_array{$key} = $sort_line;
        }
        #&lyris::DisplayAssoc(%tmp_array);
        @keys = &lweb::ConvertAssoc2VSortArray(%tmp_array);
    }
    elsif ($sort_type eq 'Retries') {
        $color_retries = $dark_color;
        foreach $key (keys(%in)) {
            $This_line = $in{$key};
            $This_line =~ s/[\n\r\t]/ /g;
            $This_line =~ /l\[(.*)\]l y\[(.*)\]y d\[(.*)\]d a\[(.*)\]a t\[(.*)\]t s\[(.*)\]s r\[(.*)\]r/;
            $sort_line = $7 . $key;
            $tmp_array{$key} = $sort_line;
        }
        &lyris::DisplayAssoc(%tmp_array);
        @keys = &lweb::ConvertAssoc2VSortArray(%tmp_array);
    }
    elsif ($sort_type eq 'List') {
        $color_list = $dark_color;
        foreach $key (keys(%in)) {
            $This_line = $in{$key};
            $This_line =~ s/[\n\r\t]/ /g;
            $This_line =~ /l\[(.*)\]l y\[(.*)\]y d\[(.*)\]d a\[(.*)\]a t\[(.*)\]t s\[(.*)\]s r\[(.*)\]r/;
            $sort_line = $1 . $key;
            $tmp_array{$key} = $sort_line;
        }
        #&lyris::DisplayAssoc(%tmp_array);
        @keys = &lweb::ConvertAssoc2VSortArray(%tmp_array);
    }
    else {
        $color_id = $dark_color;
        @keys = reverse sort numerically keys(%in);
    }
    @sort_type_keys = ("ID", "Date", "From", "To", "Status", "List", "Subject", "Retries");

    &Out::add('<tr><td>'.''.'</td><td bgcolor="d2d2d2"><b>ID:</b></td><td bgcolor="d2d2d2"><b>Date:</b></td><td bgcolor="d2d2d2"><b>Type:</b></td><td bgcolor="d2d2d2"><b>To:</b></td><td bgcolor="d2d2d2"><b>Status:</b></td><td bgcolor="d2d2d2"><b>List:</b></td><td bgcolor="d2d2d2"><b>Subject:</b></td><td bgcolor="d2d2d2"><b>Retries:</b></td></tr><br>');
    $checked = " CHECKED";

    $to_check = $lweb::cgi->param('MessageID');
    if (($to_check == 0) || (length($in{$to_check}) == 0)) {
        $to_check = $keys[0];
    }


    foreach $key (@keys) {
        $This_line = $in{$key};
        $This_line =~ s/[\n\r\t]/ /g;
        
        $This_line =~ /l\[(.*)\]l y\[(.*)\]y d\[(.*)\]d a\[(.*)\]a t\[(.*)\]t s\[(.*)\]s r\[(.*)\]r/;
        $List = $1;
        $Type = $2;
        $Date = $3;
        $Status = $4;
        $Subject = $6;
        $Retries = $7;
        #$To = $5;

        &lweb::message($This_line);
        &lweb::message("retr: $Retries");
        ($To, $this_name) = &SplitRfcEmailAddress($5);

        if (length($List) == 0) {
            $List = ".";
            $Lists{$List} = 1;
        }

        if (length($Subject) > 25) {
            $Subject = substr($Subject,0, 23)."...";
        }


        if ($key eq $to_check) {
            $checked = " CHECKED";
        }
        else {
            undef $checked;
        }

        &Out::add('<tr><td><INPUT TYPE="radio" NAME="MessageID" VALUE="'.$key.'"'.$checked.'></td><td bgcolor="'.$color_id.'">'.$key.'</td><td bgcolor="'.$color_date.'">'.&lweb::ReformatDate($Date).'</td><td bgcolor="'.$color_type.'">'.$lweb::cgi->escapeHTML($Type).'</td><td bgcolor="'.$color_to.'">'.$lweb::cgi->escapeHTML($To).'</td><td bgcolor="'.$color_status.'">'."$Status</td>".'<td bgcolor="'.$color_list.'">'.$lweb::cgi->escapeHTML($List).'</td><td bgcolor="'.$color_subject.'">'.$lweb::cgi->escapeHTML($Subject)."</td><td bgcolor=".$color_retries.">".($Retries+0)."</td></tr>");
    }

    if ($show_number > 10) {
        &Out::add('<tr><td></td><td colspan=6>');
        &Out::add($lweb::cgi->submit(-name => 'button', -value => $ViewButtonText));
        &Out::add('</td></tr>');
    }

    &Out::add('</form>');
    &Out::add('<tr><td></td><td colspan=7 valign=top>');

    &Out::add(&lweb::href_this_bookmark);
    &Out::add(&lweb::html_save_common_fields);

    $access_mode = $lweb::cgi->param('mail_access_mode');
    if ($access_mode eq 'list') {
        $lweb::cgi->param('page', 'list_admin2');
        &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Go to list admin menu'));
    }
    elsif ($access_mode eq 'server') {
        $lweb::cgi->param('page', 'Server Admin');
        &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Go to server admin menu'));
    }
    else {
        &lweb::send_generic_conf_page('Unknown access mode: '.$access_mode);
        return;
    }
    &Out::add($lweb::cgi->hidden(-name => 'page'));

    &Out::add('<br>');
    &Out::add($lweb::cgi->hidden(-name => 'page'));
    &Out::add('</td></tr>');
    &Out::add('</table>');
    &Out::add('</form>');
    &Out::add(&lweb::html_bottom_site_admin('OutgoingMail'));
    &Out::send;
}

sub outgoing_mail2 {

    &lweb::RetrieveSiteLogo;

    $MessageID = $lweb::cgi->param('MessageID');

    %att = &lyris::OutMailAttribs($MessageID);
    &lyris::DisplayAssoc(%att);


    &Out::new_page('View Message');
    &Out::add(&lweb::html_top_server_admin('View Message'));
    &Out::add(&lweb::TopOfGenericForm);

    &Out::add(&lweb::href_this_bookmark);
    &Out::add(&lweb::html_save_common_fields);
    $lweb::cgi->param('page', 'Outgoing Mail');
    &Out::add($lweb::cgi->hidden(-name => 'page'));
    &Out::add($lweb::cgi->hidden(-name => 'sort_type'));
    &Out::add($lweb::cgi->hidden(-name => 'show_type'));
    &Out::add($lweb::cgi->hidden(-name => 'show_number'));
    &Out::add($lweb::cgi->hidden(-name => 'mail_access_mode'));
    &Out::add($lweb::cgi->hidden(-name => 'MessageID'));

    &Out::add('<tr><td></td><td align=right>');
    &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Go back'));
    &Out::add('</td></tr>');

    $MessageID = $att{'MessageID'};
    $Type = $att{'Type'};
    $List = $att{'List'};
    $HdrAll = $lweb::cgi->escapeHTML($att{'HdrAll'});
    $Body = $lweb::cgi->escapeHTML($att{'Body'});
    $Status = $att{'Status'};
    $Created = $att{'Created'};
    $From = $att{'From'};
    $To = $att{'To'};
    $Domain = $att{'Domain'};
    $SendDate = $att{'SendDate'};
    $SendTry = $att{'SendTry'};
    $MemberID = $att{'MemberID'};
    $Finished = $att{'Finished'};

    $E_ToSend = $att{'E_ToSend'};
    $E_Success = $att{'E_Success'};
    $E_Unreach = $att{'E_Unreach'};
    $E_Serious = $att{'E_Serious'};
    $E_Trans = $att{'E_Trans'};
    
    $ID_ToSend = $att{'ID_ToSend'};
    $ID_Success = $att{'ID_Success'};
    $ID_Unreach = $att{'ID_Unreach'};
    $ID_Serious = $att{'ID_Serious'};
    $ID_Trans = $att{'ID_Trans'};

    $RetryTime = $att{'RetryTime'};
    $RetryTrans = $att{'RetryTrans'};
    $RetrySer = $att{'RetrySer'};
    
    $NumRetrTra = $att{'NumRetrTra'};
    $NumRetrSer = $att{'NumRetrSer'};

    #HdrAll =~ s/\n/<br>/g;
    #$Body =~ s/\r/<br>/g;
    #$Body =~ s/\n/<br>/g;

    $lweb::cgi->param('MessageID', $att{'MessageID'});
    $lweb::cgi->param('Type', $att{'Type'});
    $lweb::cgi->param('List', $att{'List'});
    $lweb::cgi->param('HdrAll', $att{'HdrAll'});
    $lweb::cgi->param('Body', $att{'Body'});
    $lweb::cgi->param('Status', $att{'Status'});
    $lweb::cgi->param('Created', &lweb::ReformatDateEuro2000($att{'Created'}));
    $lweb::cgi->param('From', $att{'From'});
    $lweb::cgi->param('To', $att{'To'});
    $lweb::cgi->param('Domain', $att{'Domain'});
    $lweb::cgi->param('SendDate', &lweb::ReformatDateEuro2000($att{'SendDate'}));
    $lweb::cgi->param('SendTry', $att{'SendTry'});
    $lweb::cgi->param('MemberID', $att{'MemberID'});
    $lweb::cgi->param('Finished', $att{'Finished'});
    $lweb::cgi->param('RetryTime', $att{'RetryTime'});
    $lweb::cgi->param('RetryTrans', $att{'RetryTrans'});
    $lweb::cgi->param('RetrySer', $att{'RetrySer'});
    $lweb::cgi->param('NumRetrTra', $att{'NumRetrTra'});
    $lweb::cgi->param('NumRetrSer', $att{'NumRetrSer'});

    $lweb::cgi->param('E_ToSend', $att{'E_ToSend'});
    $lweb::cgi->param('E_Success', $att{'E_Success'});
    $lweb::cgi->param('E_Unreach', $att{'E_Unreach'});
    $lweb::cgi->param('E_Serious', $att{'E_Serious'});
    $lweb::cgi->param('E_Trans', $att{'E_Trans'});

    $lweb::cgi->param('ID_ToSend', $att{'ID_ToSend'});
    $lweb::cgi->param('ID_Success', $att{'ID_Success'});
    $lweb::cgi->param('ID_Unreach', $att{'ID_Unreach'});
    $lweb::cgi->param('ID_Serious', $att{'ID_Serious'});
    $lweb::cgi->param('ID_Trans', $att{'ID_Trans'});
    $lweb::cgi->param('Transact', $att{'Transact'});

    #&Out::add(&lweb::FormItem('Status', "The current processing status of this message", $lweb::cgi->textfield(-name => 'Status', -size => 15, -maxlength => 250)));
    #&Out::add(&lweb::FormItem('Header', "The header of this message", $lweb::cgi->textarea(-name => 'Header', 'wrap' => 'virtual', -columns => 80, -rows => 8)));

    &Out::add(&lweb::FormGroup('Message Text'));
    &Out::add(&lweb::FormItem('Header', "The header of this message", $lweb::cgi->textarea(-name => 'HdrAll', 'wrap' => 'virtual', -columns => 80, -rows => 8)));
    &Out::add(&lweb::FormItem('Body', "The body of this message", $lweb::cgi->textarea(-name => 'Body', 'wrap' => 'virtual', -columns => 80, -rows => 15)));

    &Out::add(&lweb::FormGroup('Message Information'));
    &Out::add(&lweb::FormItem('Transaction Report', "Description of the steps Lyris has made in delivering this message.", $lweb::cgi->textarea(-name => 'Transact', 'wrap' => 'virtual', -columns => 80, -rows => 10)));
    &Out::add(&lweb::FormItem('Message ID', "Unique identification number of this message", $lweb::cgi->textfield(-name => 'MessageID', -size => 15, -maxlength => 250)));
    if (length($Type) > 0) { &Out::add(&lweb::FormItem('Type', "Type of message this is", $lweb::cgi->textfield(-name => 'Type', -size => 20, -maxlength => 250))); }
    if (length($List) > 0) { &Out::add(&lweb::FormItem('List', "Mailing list this message applies to", $lweb::cgi->textfield(-name => 'List', -size => 30, -maxlength => 250))); }
    if (length($Created) > 0) { &Out::add(&lweb::FormItem('Date Created', "The date this message was created by Lyris", $lweb::cgi->textfield(-name => 'Created', -size => 15, -maxlength => 250))); }
    if (length($From) > 0) { &Out::add(&lweb::FormItem('From', "The SMTP transaction MAIL FROM value", $lweb::cgi->textfield(-name => 'From', -size => 65, -maxlength => 250))); }
    if (length($To) > 0) { &Out::add(&lweb::FormItem('To', "The To: of this message", $lweb::cgi->textfield(-name => 'To', -size => 45, -maxlength => 250))); }
    if ($MemberID > 0) { &Out::add(&lweb::FormItem('Member ID', "The member who this message relates to", $lweb::cgi->textfield(-name => 'MemberID', -size => 15, -maxlength => 250))); }

    &Out::add(&lweb::FormGroup('Delivery Information'));
    if (length($Status) > 0) { &Out::add(&lweb::FormItem('Status', "The current processing status of this message ('pending' means currently sending)", $lweb::cgi->textfield(-name => 'Status', -size => 15, -maxlength => 250))); }

    if (length($RetryTime) > 0) { 
        $lweb::cgi->param('DispRetryTime', &lweb::ParsePackedDate($RetryTime));
        &Out::add(&lweb::FormItem('Retry Time', "The date and time Lyris will retry sending this message to the remaining recipients", $lweb::cgi->textfield(-name => 'DispRetryTime', -size => 20, -maxlength => 250))); 
    }

    if (length($Finished) > 0) { &Out::add(&lweb::FormItem('Finished Date', "The date and time Lyris finished sending this message", $lweb::cgi->textfield(-name => 'Finished', -size => 20, -maxlength => 250))); }
    if (length($SendDate) > 0) { &Out::add(&lweb::FormItem('Date Sent', "The date Lyris last attempted to send this message", $lweb::cgi->textfield(-name => 'SendDate', -size => 15, -maxlength => 250))); }
    if ($SendTry > 0) { &Out::add(&lweb::FormItem('Retry Count', "Number of times Lyris has retried sending this message", $lweb::cgi->textfield(-name => 'SendTry', -size => 15, -maxlength => 250))); }

    &Out::add(&lweb::FormGroup('Recipient Information'));
    if (length($E_ToSend) > 0) { &Out::add(&lweb::FormItem('To Send', "Email addresses left to send this message to", $lweb::cgi->textfield(-name => '$E_ToSend', -size => 45, -maxlength => 250))); }
    if (length($E_Success) > 0) { &Out::add(&lweb::FormItem('Successfully<br>Sent To', "Email addresses who successfully received this message", $lweb::cgi->textfield(-name => 'E_Success', -size => 45, -maxlength => 250))); }
    if (length($E_Unreach) > 0) { &Out::add(&lweb::FormItem('Unreachable', "Email addresses who have so far been unreachable", $lweb::cgi->textfield(-name => 'E_Unreach', -size => 45, -maxlength => 250))); }
    if (length($E_Serious) > 0) { &Out::add(&lweb::FormItem('Serious', "Email addresses who so far have had serious problems with receiving mail", $lweb::cgi->textfield(-name => 'E_Serious', -size => 45, -maxlength => 250))); }
    if (length($E_Trans) > 0) { &Out::add(&lweb::FormItem('Transient', "Email addresses who so far have had minor problems with receiving mail", $lweb::cgi->textfield(-name => 'E_Trans', -size => 45, -maxlength => 250))); }

    @all_ids =  (split(/ /, $ID_ToSend), split(/ /, $ID_Unreach), split(/ /, $ID_Serious), split(/ /, $ID_Trans), split(/ /, $ID_Success));
    $total_id_count = scalar (@all_ids);
    $lweb::cgi->param('total_id_count', $total_id_count);
    if ($total_id_count > 0) { &Out::add(&lweb::FormItem('Total<br>Recipients', "Total number of members who are receiving this message", $lweb::cgi->textfield(-name => 'total_id_count', -size => 8, -maxlength => 250))); }

    if (length($ID_ToSend) > 0) {
        @ids = split(/ /, $ID_ToSend);
        $id_count = scalar(@ids);
        $id_percent = 0;
        if ($id_count > 0) { $id_percent = (int($id_count/($total_id_count)*1000))/10 };
        $rows = 8;
        if ($id_count < 8) { $rows = $id_count; };

        if (length($ID_ToSend) < 2000) {
            undef %ids;
            %ids = &lyris::MemberEmailMulti(split(/ /, $ID_ToSend));
            $lweb::cgi->param('ids', join("\n", sort lowercasesort values(%ids)));
        }
        else {
            $lweb::cgi->param('ids', "(too many recipients to display)");
            $rows = 1;
        }
        &Out::add(&lweb::FormItem("$id_count Members<br>To Send To<br>($id_percent%)", $id_count." members IDs left to send this message to ($id_percent%)", $lweb::cgi->textarea(-name => 'ids', 'wrap' => 'virtual', -columns => 50, -rows => $rows))); 
    }

    if (length($ID_Success) > 0) {
        @ids = split(/ /, $ID_Success);
        $id_count = scalar(@ids);
        $id_percent = 0;
        if ($id_count > 0) { $id_percent = (int($id_count/($total_id_count)*1000))/10 };
        $rows = 8;
        if ($id_count < 8) { $rows = $id_count; };

        if (length($ID_Success) < 2000) {
            undef %ids;
            %ids = &lyris::MemberEmailMulti(split(/ /, $ID_Success));
            $lweb::cgi->param('ids', join("\n", sort lowercasesort values(%ids)));
        }
        else {
            $lweb::cgi->param('ids', "(too many recipients to display)");
            $rows = 1;
        }
        &Out::add(&lweb::FormItem("$id_count Members<br>Successfully<br>Sent To<br>($id_percent%)", $id_count." members who successfully received this message ($id_percent%)", $lweb::cgi->textarea(-name => 'ids', 'wrap' => 'virtual', -columns => 50, -rows => $rows))); 
    }

    if (length($ID_Unreach) > 0) {
        @ids = split(/ /, $ID_Unreach);
        $id_count = scalar(@ids);
        $id_percent = 0;
        if ($id_count > 0) { $id_percent = (int($id_count/($total_id_count)*1000))/10 };
        $rows = 8;
        if ($id_count < 8) { $rows = $id_count; };

        if (length($ID_Unreach) < 5000) {
            undef %ids;
            %ids = &lyris::MemberEmailMulti(split(/ /, $ID_Unreach));
            $lweb::cgi->param('ids', join("\n", sort lowercasesort values(%ids)));
        }
        else {
            $lweb::cgi->param('ids', "(too many recipients to display)");
            $rows = 1;
        }
        &Out::add(&lweb::FormItem("$id_count Members<br>Currently<br>Unreachable<br>($id_percent%)", $id_count." members who have so far been unreachable ($id_percent%)", $lweb::cgi->textarea(-name => 'ids', 'wrap' => 'virtual', -columns => 50, -rows => $rows))); 
    }

    if (length($ID_Serious) > 0) {
        @ids = split(/ /, $ID_Serious);
        $id_count = scalar(@ids);
        $id_percent = 0;
        if ($id_count > 0) { $id_percent = (int($id_count/($total_id_count)*1000))/10 };
        $rows = 8;
        if ($id_count < 8) { $rows = $id_count; };

        if (length($ID_Serious) < 5000) {
            undef %ids;
            %ids = &lyris::MemberEmailMulti(split(/ /, $ID_Serious));
            $lweb::cgi->param('ids', join("\n", sort lowercasesort values(%ids)));
        }
        else {
            $lweb::cgi->param('ids', "(too many recipients to display)");
            $rows = 1;
        }
        &Out::add(&lweb::FormItem("$id_count Members<br>With Serious<br>Problems<br>($id_percent%)", $id_count." members who so far have had serious problems with receiving mail ($id_percent%)", $lweb::cgi->textarea(-name => 'ids', 'wrap' => 'virtual', -columns => 50, -rows => $rows))); 
    }

    if (length($ID_Trans) > 0) {
        @ids = split(/ /, $ID_Trans);
        $id_count = scalar(@ids);
        $id_percent = 0;
        if ($id_count > 0) { $id_percent = (int($id_count/($total_id_count)*1000))/10 };
        $rows = 8;
        if ($id_count < 8) { $rows = $id_count; };

        if (length($ID_Trans) < 5000) {
            undef %ids;
            %ids = &lyris::MemberEmailMulti(split(/ /, $ID_Trans));
            $lweb::cgi->param('ids', join("\n", sort lowercasesort values(%ids)));
        }
        else {
            $lweb::cgi->param('ids', "(too many recipients to display)");
            $rows = 1;
        }
        &Out::add(&lweb::FormItem("$id_count Members<br>With Transient<br>Problems<br>($id_percent%)", $id_count." members who so far have had minor problems with receiving mail ($id_percent%)", $lweb::cgi->textarea(-name => 'ids', 'wrap' => 'virtual', -columns => 50, -rows => $rows))); 
    }

    &Out::add('</td></tr>');
    &Out::add('<tr><td></td><td align=right>');
    &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Go back'));
    &Out::add('</td></tr>');
    &Out::add('</table>');
    &Out::add('</form>');
    &Out::add(&lweb::html_bottom_site_admin('OutgoingMail'));
    &Out::send;
}


sub incoming_mail {

    $ViewButtonText = 'View Selected Message';

    if ($lweb::cgi->param('button') eq $ViewButtonText) {
        &lweb::incoming_mail2;
        return;
    }

    &lweb::RetrieveSiteLogo;

    &Out::new_page('Incoming Email Messages');
    &Out::add(&lweb::html_top_server_admin('Messages Received by Lyris (Incoming Email)'));

    &Out::add('<table border="0">');

    &Out::add(&lweb::href_this_bookmark);
    &Out::add(&lweb::html_save_common_fields);

    $lweb::cgi->param('page', 'Incoming Mail');
    &Out::add($lweb::cgi->hidden(-name => 'page'));

    %sort_type_keys_labels = ("ID" => "Sort by ID", "Date" => "Sort by Date", "From" => "Sort by From:", "To"=>"Sort by To:", "Status"=>"Sort by Status", "List"=>"Sort by List", "Subject"=>"Sort by Subject");
    @sort_type_keys = ("ID", "Date", "From", "To", "Status", "List", "Subject");

    @show_number_keys = (10, 20, 30, 50, 100, 200, 300, 400, 500, 750, 1000, 2000, 3000, 4000, 5000);
    foreach $item(@show_number_keys) {
        $show_number_keys_labels{$item} = "Show up to $item items";
    }

    my %show_type_keys_labels = ("all" => "Show all messages", "list" => "Show all list", "not-list" => "Show all not list");
    my @show_type_keys = ("all");
    my @lists=&lyris::ListAll;
    foreach $list (@lists) {
        push (@show_type_keys, "List: $list");
        $show_type_keys_labels{"List: $list"} = "$list: all";
    }

    $show_number = $lweb::cgi->param('show_number');
    if ($show_number == 0) {
        $show_number = 20;
        $lweb::cgi->param('show_number', $show_number);
    }

    &Out::add('<tr><td></td><td colspan=7>');

    $access_mode = $lweb::cgi->param('mail_access_mode');
    if ($access_mode eq 'list') {
        $show_type = "List: ".$lweb::cgi->param('list');
        $lweb::cgi->param('show_type', $show_type);
        &Out::add($lweb::cgi->hidden(-name => 'show_type'));
    }
    elsif ($access_mode eq 'server') {
        &Out::add($lweb::cgi->popup_menu(-name => 'show_type', '-labels' => \%show_type_keys_labels, '-values' => \@show_type_keys));
    }
    else {
        &lweb::send_generic_conf_page('Unknown access mode: '.$access_mode);
        return;
    }

    #&Out::add($lweb::cgi->popup_menu(-name => 'show_type', '-labels' => \%show_type_keys_labels, '-values' => \@show_type_keys).$lweb::cgi->popup_menu(-name => 'show_number', '-labels' => \%show_number_keys_labels, '-values' => \@show_number_keys).$lweb::cgi->popup_menu(-name => 'sort_type', '-labels' => \%sort_type_keys_labels, '-values' => \@sort_type_keys).$lweb::cgi->submit(-name => 'button', -value => 'Show'));
    &Out::add($lweb::cgi->popup_menu(-name => 'show_number', '-labels' => \%show_number_keys_labels, '-values' => \@show_number_keys).$lweb::cgi->popup_menu(-name => 'sort_type', '-labels' => \%sort_type_keys_labels, '-values' => \@sort_type_keys).$lweb::cgi->submit(-name => 'button', -value => 'Show'));
    &Out::add('</td></tr><tr><td></td><td colspan=7>');
    &Out::add($lweb::cgi->submit(-name => 'button', -value => $ViewButtonText));
    &Out::add($lweb::cgi->hidden(-name => 'mail_access_mode'));
    &Out::add('</td></tr>');

    my $dark_color = "d2d2d2";

    my $color_id = "e2e2e2";
    my $color_date = "e2e2e2";
    my $color_from = "e2e2e2";
    my $color_to = "e2e2e2";
    my $color_status = "e2e2e2";
    my $color_subject = "e2e2e2";
    my $color_list = "e2e2e2";

    my $show_type = $lweb::cgi->param('show_type');
    my %in;

    if (($show_type eq 'all') || ($show_type eq '')) {
        %in = &lyris::InMailSummary($show_number);
        $lweb::cgi->param('show_type', 'all');
    }
    elsif ($show_type =~ /List: (.*)/) {
        $list = $1;
        %in = &lyris::InMailSummaryList($list, $show_number);
        #&lyris::DisplayAssoc(%in);
    }
    else {
        %in = &lyris::InMailSummary($show_number);
        if ($show_type eq 'not-list') {
            $list_to_find = '';
        }
        else {
            $list_to_find = substr($show_type, 6, 99);
        }

        foreach $key (keys(%in)) {
            $This_line = $in{$key};
            $This_line =~ s/[\n\r\t]/ /g;
            $This_line =~ /f\[(.*)\]f d\[(.*)\]d a\[(.*)\]a t\[(.*)\]t s\[(.*)\]s l\[(.*)\]l/;
            $list = $6;

            if ($show_type eq 'list') {
                if (length($list) > 0) {
                    $new_in{$key} = $in{$key};
                }
            }
            elsif ($list eq $list_to_find) {
                $new_in{$key} = $in{$key};
            }
        }
        %in = %new_in;
    }


    $sort_type = $lweb::cgi->param('sort_type');

    if ($sort_type eq 'From') {
        $color_from = $dark_color;
        foreach $key (keys(%in)) {
            $This_line = $in{$key};
            $This_line =~ s/[\n\r\t]/ /g;
            $This_line =~ /f\[(.*)\]f d\[(.*)\]d a\[(.*)\]a t\[(.*)\]t s\[(.*)\]s l\[(.*)\]l/;
            ($From, $this_name) = &SplitRfcEmailAddress($1);
            $sort_line = $From . $key;
            $tmp_array{$key} = $sort_line;
        }
        #&lyris::DisplayAssoc(%tmp_array);
        @keys = &lweb::ConvertAssoc2VSortArray(%tmp_array);
    }
    elsif ($sort_type eq 'To') {
        $color_to = $dark_color;
        foreach $key (keys(%in)) {
            $This_line = $in{$key};
            $This_line =~ s/[\n\r\t]/ /g;
            $This_line =~ /f\[(.*)\]f d\[(.*)\]d a\[(.*)\]a t\[(.*)\]t s\[(.*)\]s l\[(.*)\]l/;

            ($ToAddr, $this_name) = &SplitRfcEmailAddress($4);
            if ($ToAddr =~ /(.*?)\@.*/) {
                $To = $1;
            }
            else {
                $To = $ToAddr;
            }
            $sort_line = $To . $key;
            $tmp_array{$key} = $sort_line;
        }
        #&lyris::DisplayAssoc(%tmp_array);
        @keys = &lweb::ConvertAssoc2VSortArray(%tmp_array);
    }
    elsif ($sort_type eq 'Status') {
        $color_status = $dark_color;
        foreach $key (keys(%in)) {
            $This_line = $in{$key};
            $This_line =~ s/[\n\r\t]/ /g;
            $This_line =~ /f\[(.*)\]f d\[(.*)\]d a\[(.*)\]a t\[(.*)\]t s\[(.*)\]s l\[(.*)\]l/;
            $sort_line = $3 . $key;
            $tmp_array{$key} = $sort_line;
        }
        #&lyris::DisplayAssoc(%tmp_array);
        @keys = &lweb::ConvertAssoc2VSortArray(%tmp_array);
    }
    elsif ($sort_type eq 'Subject') {
        $color_subject = $dark_color;
        foreach $key (keys(%in)) {
            $This_line = $in{$key};
            $This_line =~ s/[\n\r\t]/ /g;
            $This_line =~ /f\[(.*)\]f d\[(.*)\]d a\[(.*)\]a t\[(.*)\]t s\[(.*)\]s l\[(.*)\]l/;
            $sort_line = $5 . $key;
            $tmp_array{$key} = $sort_line;
        }
        #&lyris::DisplayAssoc(%tmp_array);
        @keys = &lweb::ConvertAssoc2VSortArray(%tmp_array);
    }
    elsif ($sort_type eq 'Date') {
        $color_date = $dark_color;
        foreach $key (keys(%in)) {
            $This_line = $in{$key};
            $This_line =~ s/[\n\r\t]/ /g;
            $This_line =~ /f\[(.*)\]f d\[(.*)\]d a\[(.*)\]a t\[(.*)\]t s\[(.*)\]s l\[(.*)\]l/;
            $sort_line = $2 . $key;
            $tmp_array{$key} = $sort_line;
        }
        #&lyris::DisplayAssoc(%tmp_array);
        @keys = &lweb::ConvertAssoc2VSortArray(%tmp_array);
    }
    elsif ($sort_type eq 'List') {
        $color_list = $dark_color;
        foreach $key (keys(%in)) {
            $This_line = $in{$key};
            $This_line =~ s/[\n\r\t]/ /g;
            $This_line =~ /f\[(.*)\]f d\[(.*)\]d a\[(.*)\]a t\[(.*)\]t s\[(.*)\]s l\[(.*)\]l/;
            $sort_line = $6 . $key;
            $tmp_array{$key} = $sort_line;
        }
        #&lyris::DisplayAssoc(%tmp_array);
        @keys = &lweb::ConvertAssoc2VSortArray(%tmp_array);
    }
    else {
        $color_id = $dark_color;
        @keys = reverse sort numerically keys(%in);
    }
    @sort_type_keys = ("ID", "Date", "From", "To", "Status", "List", "Subject");

    &Out::add('<tr><td>'.''.'</td><td bgcolor="d2d2d2"><b>ID:</b></td><td bgcolor="d2d2d2"><b>Date:</b></td><td bgcolor="d2d2d2"><b>From:</b></td><td bgcolor="d2d2d2"><b>To:</b></td><td bgcolor="d2d2d2"><b>Status:</b></td><td bgcolor="d2d2d2"><b>List:</b></td><td bgcolor="d2d2d2"><b>Subject:</b></td></tr><br>');
    $checked = " CHECKED";

    $to_check = $lweb::cgi->param('MessageID');
    if (($to_check == 0) || (length($in{$to_check}) == 0)) {
        $to_check = $keys[0];
    }

    foreach $key (@keys) {
        $This_line = $in{$key};
        $This_line =~ s/[\n\r\t]/ /g;
        
        $This_line =~ /f\[(.*)\]f d\[(.*)\]d a\[(.*)\]a t\[(.*)\]t s\[(.*)\]s l\[(.*)\]l/;
        $Date = $2;
        $Status = $3;
        $Subject = $5;
        $List = $6;

        if (length($Subject) == 0) { $Subject = "." };

        if (length($List) == 0) {
            $List = ".";
            $Lists{$List} = 1;
        }

        ($From, $this_name) = &SplitRfcEmailAddress($1);

        if (length($Subject) > 25) {
            $Subject = substr($Subject,0, 23)."...";
        }

        if (index($4, '@') > -1) {
            ($ToAddr, $this_name) = &SplitRfcEmailAddress($4);
        }
        else {
            $ToAddr = $4;
            $this_name = "";
        }

        if ($ToAddr =~ /(.*?)\@.*/) {
            $To = $1;
        }
        else {
            $To = $ToAddr;
        }

        if ($key eq $to_check) {
            $checked = " CHECKED";
        }
        else {
            undef $checked;
        }

        &Out::add('<tr><td><INPUT TYPE="radio" NAME="MessageID" VALUE="'.$key.'"'.$checked.'></td><td bgcolor="'.$color_id.'">'.$key.'</td><td bgcolor="'.$color_date.'">'.&lweb::ReformatDate($Date).'</td><td bgcolor="'.$color_from.'">'.$lweb::cgi->escapeHTML($From).'</td><td bgcolor="'.$color_to.'">'.$lweb::cgi->escapeHTML($To).'</td><td bgcolor="'.$color_status.'">'."$Status</td>".'<td bgcolor="'.$color_list.'">'.$lweb::cgi->escapeHTML($List).'</td><td bgcolor="'.$color_subject.'">'.$lweb::cgi->escapeHTML($Subject)."</td></tr>");
    }

    if ($show_number > 10) {
        &Out::add('<tr><td></td><td colspan=6>');
        &Out::add($lweb::cgi->submit(-name => 'button', -value => $ViewButtonText));
        &Out::add('</td></tr>');
    }

    &Out::add('</form>');
    &Out::add('<tr><td></td><td colspan=7 valign=top>');

    &Out::add(&lweb::href_this_bookmark);
    &Out::add(&lweb::html_save_common_fields);

    &Out::add('<br>');

    $access_mode = $lweb::cgi->param('mail_access_mode');
    if ($access_mode eq 'list') {
        $lweb::cgi->param('page', 'list_admin2');
        &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Go to list admin menu'));
    }
    elsif ($access_mode eq 'server') {
        $lweb::cgi->param('page', 'Server Admin');
        &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Go to server admin menu'));
    }
    else {
        &lweb::send_generic_conf_page('Unknown access mode: '.$access_mode);
        return;
    }
    &Out::add($lweb::cgi->hidden(-name => 'page'));


    &Out::add('</td></tr>');


    &Out::add('</table>');
    &Out::add('</form>');
    &Out::add(&lweb::html_bottom_site_admin('IncomingMail'));
    &Out::send;
}

sub incoming_mail2 {

    &lweb::RetrieveSiteLogo;

    $MessageID = $lweb::cgi->param('MessageID');

    %att = &lyris::InMailAttribs($MessageID);
    #&lyris::DisplayAssoc(%att);


    &Out::new_page('View Message');
    &Out::add(&lweb::html_top_server_admin('View Message'));
    &Out::add(&lweb::TopOfGenericForm);

    &Out::add(&lweb::href_this_bookmark);
    &Out::add(&lweb::html_save_common_fields);
    $lweb::cgi->param('page', 'Incoming Mail');
    &Out::add($lweb::cgi->hidden(-name => 'page'));
    &Out::add($lweb::cgi->hidden(-name => 'sort_type'));
    &Out::add($lweb::cgi->hidden(-name => 'show_type'));
    &Out::add($lweb::cgi->hidden(-name => 'show_number'));
    &Out::add($lweb::cgi->hidden(-name => 'mail_access_mode'));
    &Out::add($lweb::cgi->hidden(-name => 'MessageID'));

    #$tmpHeader = $lweb::cgi->escapeHTML($att{'HdrAll'});
    #$tmpHeader = ($att{'HdrAll'});
    #$tmpHeader =~ s/\r/<br>/g;
    #$tmpHeader =~ s/\n/<br>/g;

    #$tmpBody = $lweb::cgi->escapeHTML($att{'Body'});
    #$tmpBody = ($att{'Body'});
    #$tmpBody =~ s/\r/<br>/g;
    #$tmpBody =~ s/\n/<br>/g;

    &Out::add('<tr><td></td><td align=right>');
    &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Go back'));
    &Out::add('</td></tr>');

    $lweb::cgi->param('Header', $att{'HdrAll'});
    $lweb::cgi->param('Body', $att{'Body'});
    $lweb::cgi->param('Created', &lweb::ReformatDate($att{'Created'}));
    $lweb::cgi->param('MessageID', $att{'MessageID'});
    $lweb::cgi->param('ByEmail',  &lweb::CbBool2Text($att{'ByEmail'}));
    $lweb::cgi->param('Status', $att{'Status'});
    $lweb::cgi->param('HdrFromSpc', $att{'HdrFromSpc'});
    $lweb::cgi->param('Transact', $att{'Transact'});
    $lweb::cgi->param('To', $att{'To'});

    &Out::add(&lweb::FormGroup('Message Text'));
    &Out::add(&lweb::FormItem('Header', "The header of this message", $lweb::cgi->textarea(-name => 'Header', 'wrap' => 'virtual', -columns => 80, -rows => 8)));
    &Out::add(&lweb::FormItem('Body', "The body of this message", $lweb::cgi->textarea(-name => 'Body', 'wrap' => 'virtual', -columns => 80, -rows => 15)));

    &Out::add(&lweb::FormGroup('Other Information'));
    &Out::add(&lweb::FormItem('Transaction Report', "Description of the steps Lyris has made in processing this message.", $lweb::cgi->textarea(-name => 'Transact', 'wrap' => 'virtual', -columns => 80, -rows => 10)));
    &Out::add(&lweb::FormItem('Message ID', "Unique identification number of this message", $lweb::cgi->textfield(-name => 'MessageID', -size => 8, -maxlength => 250)));
    &Out::add(&lweb::FormItem('Status', "The current processing status of this message", $lweb::cgi->textfield(-name => 'Status', -size => 15, -maxlength => 250)));
    if (length($att{'Created'}) > 0) { &Out::add(&lweb::FormItem('Date', "The date this message was received by Lyris", $lweb::cgi->textfield(-name => 'Created', -size => 15, -maxlength => 250))); }
    &Out::add(&lweb::FormItem('Sent by Email', "Was this email message sent by email? (could be via the web)", $lweb::cgi->textfield(-name => 'ByEmail', -size => 5, -maxlength => 250)));
    &Out::add(&lweb::FormItem('Mail From', "The SMTP transaction MAIL FROM value", $lweb::cgi->textfield(-name => 'HdrFromSpc', -size => 55, -maxlength => 250)));
    &Out::add(&lweb::FormItem('Rcpt To', "The SMTP transaction RCPT TO value", $lweb::cgi->textfield(-name => 'To', -size => 55, -maxlength => 250)));
    #&Out::add(&lweb::FormItem('Header', "The header of this message", $tmpHeader));
    #&Out::add(&lweb::FormItem('Body', "The body of this message", $tmpBody));
    &Out::add('</td></tr>');
    &Out::add('<tr><td></td><td align=right>');
    &Out::add($lweb::cgi->submit(-name => 'button', -value => 'Go back'));
    &Out::add('</td></tr>');
    &Out::add('</table>');
    &Out::add('</form>');
    &Out::add(&lweb::html_bottom_site_admin('IncomingMail'));
    &Out::send;
}


sub ListSiteLookup {
    # given a list name, return the site which hosts it

    my $List = $_[0];
    my %ListAttrib = &lyris::ListAttribs ( $List );
    if (length($ListAttrib{'Name'}) < 1) {
        return "";
    }

    my $topic = $ListAttrib{'Topic'};
    %TopicAttrib = &lyris::TopicAttribs ( $topic );
    if (length($TopicAttrib{'Title'}) < 1) {
        return "";
    }

    my $site_name = $TopicAttrib{'SiteName'};
    return $site_name;
}

sub site_peo3 {
    &lweb::RetrieveSiteLogo;
    my %ThisAttribs;
    $ThisAttribs{'Name'} = $lweb::cgi->param('Name');
    $ThisAttribs{'EmailAddr'} = $lweb::cgi->param('EmailAddr');
    $ThisAttribs{'TelNum'} = $lweb::cgi->param('TelNum');
    $ThisAttribs{'FaxNum'} = $lweb::cgi->param('FaxNum');
    $ThisAttribs{'PostAddr'} = $lweb::cgi->param('PostAddr');
    #$ThisAttribs{'Language'} = join("|", $lweb::cgi->param('Language'));
    $ThisAttribs{'Comment'} = $lweb::cgi->param('Comment');
    $ThisAttribs{'WhatSites'} = join("|", $lweb::cgi->param('WhatSites'));
    $ThisAttribs{'SiteAdmin'} = $lweb::cgi->param('SiteAdmin');
    $ThisAttribs{'ServerAdm'} = $lweb::cgi->param('ServerAdm');
    $ThisAttribs{'Password'} = $lweb::cgi->param('Password');

    if ($lweb::cgi->param('people_context') eq 'all') {
        $ThisAttribs{'Site'} = 'all';
    }
    else {
        $ThisAttribs{'Site'} = $lweb::cgi->param('site');
    }

    if ($lweb::cgi->param('button') ne 'Save') {
        if ($lweb::cgi->param('people_context') eq 'all') {
            &lweb::server_admin;
        }
        else {
            &lweb::site_admin2;
        }
    }
    else {
        if (length($ThisAttribs{'Name'}) < 1) {
            if ($lweb::cgi->param('people_context') eq 'all') {
                &lweb::send_server_admin_conf_page('The "Name" field must be filled in.', "Please go back to the previous page and enter these fields.<p>Or, press button to:");
            }
            else {
                &lweb::send_site_admin_conf_page('The "Name" field must be filled in.', "Please go back to the previous page and enter these fields.<p>Or, press button to:");
            }
            return;
        }

        if ($lweb::cgi->param('person_state') eq 'create') {

            my %tmp_attribs = &lyris::PeopleAttribs($ThisAttribs{'Name'});
            if (length($tmp_attribs{'Name'}) > 0) {
                if ($lweb::cgi->param('people_context') eq 'all') {
                    &lweb::send_server_admin_conf_page("Sorry, but an administrator by the name of<br>'$ThisAttribs{'Name'}' already exists.", "Please go back to the previous page and choose a new name.<p>Or, press button to:");
                }
                else {
                    &lweb::send_site_admin_conf_page("Sorry, but an administrator by the name of<br>'$ThisAttribs{'Name'}' already exists.", "Please go back to the previous page and choose a new name.<p>Or, press button to:");
                }
                return;
            }

            my $delete_result;
            my $save_result;
            $Person_id = &lyris::PeopleCreate(%ThisAttribs);

            if ($Person_id > 0) {
                if ($lweb::cgi->param('people_context') eq 'all') {
                    &lweb::send_server_admin_conf_page("Saved.");
                }
                else {
                    &lweb::send_site_admin_conf_page("Saved.");
                }
            }
            else {
                if ($lweb::cgi->param('people_context') eq 'all') {
                    &lweb::send_server_admin_conf_page('Save failed!', &lweb::html_bug_report);
                }
                else {
                    &lweb::send_site_admin_conf_page('Save failed!', &lweb::html_bug_report);
                }
            }
            return;
        }
        elsif ($lweb::cgi->param('person_state') eq 'edit') {
            my $delete_result;
            my $save_result;
            $save_result = &lyris::PeopleUpdate(%ThisAttribs);

            if ($save_result eq '1') {
                if ($lweb::cgi->param('people_context') eq 'all') {
                    &lweb::send_server_admin_conf_page("Saved.");
                }
                else {
                    &lweb::send_site_admin_conf_page("Saved.");
                }
            }
            else {
                if ($lweb::cgi->param('people_context') eq 'all') {
                    &lweb::send_server_admin_conf_page('Save failed!', &lweb::html_bug_report);
                }
                else {
                    &lweb::send_site_admin_conf_page('Save failed!', &lweb::html_bug_report);
                }
            }
            return;
        }
        else {
            if ($lweb::cgi->param('people_context') eq 'all') {
                &lweb::send_server_admin_conf_page('Unknown command!', &lweb::html_bug_report);
            }
            else {
                &lweb::send_site_admin_conf_page('Unknown command!', &lweb::html_bug_report);
            }
        }
    }
}

# takes long lines and wraps them at 75 characters or shorter, if possible
sub LineWrap {

    my $MaxLineLength = 75;
    my @OutMessage;
    my $Line;
    undef @OutMessage;

    foreach $Line(split(/\n/, $_[0])) {
        if (length($Line) < $MaxLineLength) {
            #print "line is short, no problem\n";
            push(@OutMessage, $Line);
        }
        else {
            $CurrentLine = $Line;
            my $Leave = 1;
            while ($Leave == 1) {
                # trim off trailing whitespace
                $CurrentLine =~ s/[\s]+$//g;

                # calculate the position of the last space
                $SpacePos = rindex($CurrentLine, " ", $MaxLineLength);

                # if this is a short line or a "> " quoted line then don't touch it
                if ((length($CurrentLine) < $MaxLineLength) || (substr($CurrentLine, 0, 2) eq '> ')) {
                    push(@OutMessage, $CurrentLine);
                    $Leave = 0;
                }
                else {
                    if ($SpacePos > 1) {
                        #print "Extracting text: ".substr($CurrentLine, 0, $SpacePos)."\n";
                        push(@OutMessage, substr($CurrentLine, 0, $SpacePos + 1));
                        $CurrentLine = substr($CurrentLine, $SpacePos + 1);
                        #print "Current Line: ".$CurrentLine."\n";
                    }
                    else {
                        $SpacePos2 = index($CurrentLine, " ", $SpacePos + 1);
                        if ($SpacePos2 > 0) {
                            push(@OutMessage, substr($CurrentLine, 0, $SpacePos2 + 1));
                            $CurrentLine = substr($CurrentLine, $SpacePos2 + 1);
                        }
                        else {
                            push(@OutMessage, $CurrentLine);
                            #print "!!!\n";
                            $Leave = 0;
                        }
                    }
                }
            }

        }
    }

    my $FinishedBody = join("\n", @OutMessage)."\n";
    return $FinishedBody;
}


sub help {

    if ($lyris::help eq 'no') {
        return "";
    }

    $Retval = {
    'ServerAdminMenu' => 'ServerAdminMenu',
    'SitesMenu' => 'SitesMenu',
    'Host' => 'Host',
    'CreateSite' => 'CreateSite',
    'ServerConfig' => 'ServerConfig',
    'ServerDocuments' => 'ServerDocuments',
    'ServerActionPhrases' => 'ServerActionPhrases',
    'Auto_Responders' => 'Auto_Responders',
    'ServerPeople' => 'ServerPeople',
    'ServerAdminLog' => 'ServerAdminLog',
    'ShutdownServer' => 'ShutdownServer',
    'SiteAdminMenu' => 'SiteAdminMenu',
    'Site Info' => 'SiteInfo',
    'Topics' => 'Topics',
    'MailingLists' => 'MailingLists',
    'Documents' => 'Documents',
    'ListAdminMenu' => 'ListAdminMenu',
    'ListInfo' => 'ListInfo',
    'Members' => 'Members',
    'ModeratedMessages' => 'ModeratedMessages',
    'SiteName' => 'SiteName',
    'SiteDescription' => 'SiteDescription',
    'SiteLogo' => 'SiteLogo',
    'SiteURL' => 'SiteURL',
    'SiteAdmin' => 'SiteAdmin',
    'Tech' => 'Tech',
    'Language' => 'Language',
    'Location' => 'Location',
    'Address' => 'Address',
    'ListName' => 'ListName',
    'Topic' => 'Topic',
    'ListDescription' => 'ListDescription',
    'URLLogo' => 'URLLogo',
    'LongDescriptionofList' => 'LongDescriptionofList',
    'Comments' => 'Comments',
    'Hello' => 'Hello',
    'Goodbye' => 'Goodbye',
    'Language_1' => 'Language_1',
    'Language_2' => 'Language_2',
    'ListAdmin' => 'ListAdmin',
    'ListSponsor' => 'ListSponsor',
    'URLList' => 'URLList',
    'ListKeywords' => 'ListKeywords',
    'Security' => 'Security',
    'Visitors' => 'Visitors',
    'AllowInfo' => 'AllowInfo',
    'AdminSend' => 'AdminSend',
    'Moderated' => 'Moderated',
    'ApproveNumber' => 'ApproveNumber',
    'Release' => 'Release',
    'Global' => 'Global',
    'ListSubject' => 'ListSubject',
    'ListPassword' => 'ListPassword',
    'Confirm' => 'Confirm',
    'DailyMessageLimit' => 'DailyMessageLimit',
    'MessageSizeLimit' => 'MessageSizeLimit',
    'ReplyTo' => 'ReplyTo',
    'SMTPFrom' => 'SMTPFrom',
    'From' => 'From',
    'PreserveX_Tags' => 'PreserveX_Tags',
    'Messageheader' => 'Messageheader',
    'Messagefooter' => 'Messagefooter',
    'SMTPheaders' => 'SMTPheaders',
    'CreateTopicPage' => 'CreateTopicPage',
    'TopicName' => 'TopicName',
    'TopicDescription' => 'TopicDescription',
    'LongDescription' => 'LongDescription',
    'Logo' => 'Logo',
    'Comment' => 'Comment',
    'TopicSponsor' => 'TopicSponsor',
    'HomePage' => 'HomePage',
    'SponsorLogo' => 'SponsorLogo',
    'TopicKeywords' => 'TopicKeywords',
    'FirstLanguage' => 'FirstLanguage',
    'SecondLanguage' => 'SecondLanguage',
    'TopicAdmin' => 'TopicAdmin',
    'MemberEmail' => 'MemberEmail',
    'FullName' => 'FullName',
    'MemberPassword' => 'MemberPassword',
    'Kind' => 'Kind',
    'Status' => 'Status',
    'Expire' => 'Expire',
    'Acknowledge' => 'Acknowledge',
    'Approval' => 'Approval',
    'NumberofApprovals' => 'NumberofApprovals',
    'MailingListAdmin' => 'MailingListAdmin',
    'AdminMail' => 'AdminMail',
    'Moderate' => 'Moderate',
    'Moderate2' => 'Moderate2',
    'ErrorMail' => 'ErrorMail',
    'Members' => 'Members',
    'CreatePhrase' => 'CreatePhrase',
    'CreateAuto_Responder' => 'CreateAuto_Responder',
    'CreatePerson' => 'CreatePerson',
    'CreateDocument' => 'CreateDocument',
    'SiteActionPhrases' => 'SiteActionPhrases',
    'SitePeople' => 'SitePeople',
    'SiteAdminLog' => 'SiteAdminLog',
    'Auto_Responder' => 'Auto_Responder',
    'Release' => 'Release',
    'DNSServer' => 'DNSServer',
    'LCPHosts' => 'LCPHosts',
    'LCPPassword' => 'LCPPassword',
    'Serial' => 'Serial',
    'LyrisURL' => 'LyrisURL',
    'RelayHost' => 'RelayHost',
    'ForwardMail' => 'ForwardMail',
    'MultipleTCP_IPaddresses' => 'MultipleTCP_IPaddresses',
    'DeliverySpeed' => 'DeliverySpeed',
    'IncomingMailRewrites' => 'IncomingFrom_MailRewrites',
    'IncomingTo_MailRewrites' => 'IncomingTo_MailRewrites',
    'SMTPPort' => 'SMTPPort',
    'Runprogrambeforelyris_' => 'Runprogrambeforelyris_',
    'Runprogramafterlyris_' => 'Runprogramafterlyris_',
    'Auto_HoldUsers' => 'Auto_HoldUsers',
    'ListDocuments' => 'ListDocuments',
    'ListActionPhrases' => 'ListActionPhrases',
    'ListAutoResponders' => 'ListAutoResponders',
    'To_Header' => 'To_Header',
    'RemoveHeaders' => 'RemoveHeaders',
    'Archives' => 'Archives',
    'ArchiveSearching' => 'ArchiveSearching',
    'HoldUsers' => 'HoldUsers',
    'Runaprogrambefore' => 'Runaprogrambefore',
    'Runaprogramafter' => 'Runaprogramafter',
    'ArchiveDays' => 'ArchiveDays',
    'ArchiveNumber' => 'ArchiveNumber',
    'Non_MembersCanPost' => 'Non_MembersCanPost',
    'DigestHeader' => 'DigestHeader',
    'DigestFooter' => 'DigestFooter',
    'RejectEmailSubmissions' => 'RejectEmailSubmissions',
    'AvailableasaNewsgroup' => 'AvailableasaNewsgroup',
    'AllowCrossposting' => 'AllowCrossposting',
    'AllowDuplicatePosting' => 'AllowDuplicatePosting',
    'CrosspostingandDuplicates' => 'CrosspostingandDuplicates',
    'HeldNotifyInterval' => 'HeldNotifyInterval',
    'HeldNotifyDays' => 'HeldNotifyDays',
    'HeldDocument' => 'HeldDocument',
    'PurgeHeld' => 'PurgeHeld',
    'PurgeUnconfirmed' => 'PurgeUnconfirmed',
    'PurgeUnapproved' => 'PurgeUnapproved',
    'PurgeExpired' => 'PurgeExpired',
    'ForwardingOrders' => 'ForwardingOrders',
    'EnableNewsgroups' => 'EnableNewsgroups',
    'NewsgroupPort' => 'NewsgroupPort',
    'RestrictMemberOptions' => 'RestrictMemberOptions',
    'AskSubscribersforName' => 'AskSubscribersforName',
    'AskSubscribersforPassword' => 'AskSubscribersforPassword',
    'AllowJoiningbyEmail' => 'AllowJoiningbyEmail',
    'BannedMembers' => 'BannedMembers',
    'SecurityofMemberList' => 'SecurityofMemberList',
    'ConfirmUnsubscribes' => 'ConfirmUnsubscribes',
    'BanMailFrom' => 'BanMailFrom',
    'RemoveLyrisAddresses' => 'RemoveLyrisAddresses',
    'DisableExtensions' => 'DisableExtensions',
    'ExtensionsDirectory' => 'ExtensionsDirectory',
    'List_HelpHeaders' => 'List_HelpHeaders',
    'Hide' => 'Hide',
    'HoldUser' => 'HoldUser',
    'Repro' => 'Repro',
    'Phrase' => 'Phrase',
    'Response1' => 'Response1',
    'Rule' => 'Rule',
    'Context' => 'Context',
    'ReplaceWith' => 'ReplaceWith',
    'Notify1' => 'Notify1',
    'Runaprogrambefore1' => 'Runaprogrambefore1',
    'Runaprogramafter1' => 'Runaprogramafter1',
    'Runaprogrambefore2' => 'Runaprogrambefore2',
    'Runaprogramafter2' => 'Runaprogramafter2',
    'EmailAddress' => 'EmailAddress',
    'Response2' => 'Response2',
    'Notify2' => 'Notify2',
    'IncomingMail' => 'IncomingMail',
    'OutgoingMail' => 'OutgoingMail',
    'HideTopic' => 'HideTopic',
    'Comment2' => 'Comment2',
    'MailReceiveRules' => 'MailReceiveRules',
    'LCPPort' => 'LCPPort',
    'Comments2' => 'Comments2',
    'UserID2' => 'UserID2',
    '' => ''
    }->{$_[0]};

    if (length($Retval) > 0 ) {
        if (length($lyris::help_url) >0) {
            return ($lyris::help_url.'/'.$Retval.'.html');
        }
        else {
            return ('http://www.lyris.com/help/'.$Retval.'.html');
        }
    }
    return "";
}

sub TopOfGenericForm() {
   return ('<table cellpadding=8 border="0">');
    #return ('<table cellpadding=8 border="0"><tr><td colspan=2></td></tr>');
}

sub FormToGoSomeplace() {
    $lweb::cgi->param('page', $_[1]);

    my $to_return;
    $to_return .= (&lweb::href_this_bookmark);
    $to_return .= ($lweb::cgi->hidden(-name => 'page'));
    $to_return .= ($_[2]);
    $to_return .= ($lweb::cgi->submit(-name => 'button', -value => $_[0]));
    $to_return .= (&lweb::html_save_common_fields);
    $to_return .= ('</form>');
    return $to_return;
}

# displays a message, and sends them to a given URL
sub GotoUrlNotice {

    &Out::new_page($_[0]);
    &Out::add(&lweb::html_top_server_admin($_[0]));
    &Out::add('<table border="0"><tr><td>');
    &Out::add('<h3>'.$_[1].'</h3>');
    &Out::add('<b><a href="'.$_[2].'">Click here</a></b>');
    &Out::add('</td></tr><tr><td></td></tr>');
    &Out::add('</table>');
    &Out::add(&lweb::html_bottom_server_admin(""));
    &Out::send;
}


# returns the email address, name and possibly whether digest or not
sub SplitRfcEmailAddress {

    my $tmpEmail2 = $_[0];
    $tmpEmail2 =~ s/\r//g;
    $tmpEmail2 =~ s/\n//g;
    $tmpEmail2 =~ s/\s$//g;
    $tmpEmail2 =~ s/\t/ /g;

    # Stanley Eng 72507,540
    if ($tmpEmail2 =~ /(.*?) ?(\d\d\d\d?\d?\d?\d?\d?),(\d\d\d?\d?\d?\d?\d?)/) {
        return ("$2\.$3\@compuserve.com", $1, "");
    }

    # "John Buckman" <jbuckman@shelby.com>
    if ($tmpEmail2 =~ /\s*"?(.*?)"? *\<\s*(.*\@[^\s]*)\s*\>.*/) {
        return ($2, $1, "");
    }

    # jbuckman@shelby.com (John Buckman)
    if ($tmpEmail2 =~ /\s*(.*\@[^\s]*)\s*\((.*)\).*/) {
        return ($1, $2, "");
    };

    # jbuckman@shelby.com John Buckman or NTLIST formats: ("jbuckman@shelby.com -" OR "jbuckman@shelby.com DIGEST")
    if ($tmpEmail2 =~ /\s*(.*\@[^\s]*)\s+"?([^"]+).*/) {
        if ($2 eq '-') {
            return ($1, "", 'mail');
        }   
        elsif (uc($2) eq 'DIGEST') {
            return ($1, "", 'digest');
        }
        elsif (uc($2) eq 'NORMAL') {
            return ($1, "", 'mail');
        }
        else {
            return ($1, $2, "");
        }
    };

    # jbuckman@shelby.com 
    if ($tmpEmail2 =~ /\s*([^\s]*\@[^\s]*)\s*/) {
        return ($1, "", "");
    }

    return ("", "", "");
}


sub CheckEmailAddress() {
#  This regexp validates the format of an email address. It returns the cleaned
#  version of the email address, or blank if the address was not valid.
#
#  An email address must be of the form:
#  1) (trim any spaces or tabs or linefeeds or carriage returns)
#  2) (possibly one quotation mark)
#  3) (one or more characters for username, excepting a quotation mark)
#  4) (possibly one quotation mark)
#  5) @
#  6) (one or more characters for hostname(s), excepting [ <>\t])
#  7) .
#  8) (two or more characters for top-level-domain, excepting [ <>\t])
#  9) (trim any spaces or tabs or linefeeds or carriage returns)
#
#             1            2  3      4  56        7 8                 9
#             .............'''.......'''.'''''''''..''''''''''''''''''............. 
    $_[0] =~ /[ |\t|\r|\n]*\"?([^\"]+\"?@[^ <>\t]+\.[^ <>\t][^ <>\t]+)[ |\t|\r|\n]*/;
    return $1;
}

sub ThreadMessages {
    my %Messages = @_;
    my @subject_ordering;
    my %Subjects;
    my $ThisMess;
    my %Subjects;
    my %Out;    
    my %Mess;
    my @ids;

    # first group the messages by subject
    foreach $EachID (sort numerically keys(%Messages)) {
        $ThisMess = $Messages{$EachID};
        ($Subject, $Author, $Date) = &lweb::ParseMessageLine($ThisMess);
        #$ThisMess =~ /s\[(.*)\]s a\[(.*)\]a d\[(.*)\]d/;

        #$Subject = $1;
        #$Author = $2;
        #$Date = $3;

        $Subject =~ s/re re: //ig;
        $Subject =~ s/re: //ig;
        $Subject =~ s/re://ig;

        if (exists $Subjects{$Subject}) {
            $Subjects{$Subject} .= ",$EachID";
        }
        else {
            $Subjects{$Subject} .= "$EachID";
            push (@subject_ordering, $Subject);
        }

        $Out{$EachID} = $Subject;
    }

    # now re-order the messages
    foreach $each_subject (@subject_ordering) {
        my $mids = $Subjects{$each_subject};
        my @these_message_ids = split(/,/, $mids);
        my $count = 1;
        my $key_id = 0;
        my $total_count = @these_message_ids;
        foreach $each_id (reverse @these_message_ids) {
            my $This_line = $Messages{$each_id};
            my ($Subject, $Author, $Date) = &lweb::ParseMessageLine($This_line);
            #$This_line =~ /s\[(.*)\]s a\[(.*)\]a d\[(.*)\]d/;
    
            #$Subject = $1;
            #$Author = $2;
            #$Date = $3;

            my ($email, $name) = &lweb::SplitRfcEmailAddress($Author);
            if (length($name) > 0) {
                $disp_author = $name;
            }
            elsif (length($email) > 0) {
                $disp_author = $email;
            }
            else {
                $disp_author = "unknown";
            }
    
    
            if ($count == $total_count) {
                #print $This_subject."<br>";
                $Mess{$each_id} = "$Subject - ".&lweb::ReformatDate($Date)." [$disp_author]";
                $key_id = $each_id;
                #$Mess{$each_id} = "--------------> $Author";
                #push (@ids, $each_id);
            }
            else {
                #print "author"."<br>";
                $Mess{$each_id} = "---> $disp_author";
            }
            if ($each_id > 0) {
                #print $each_id."<br>";
                unshift (@ids, $each_id);
            }
            $count++;


        }
        if ($key_id > 0) {
            #unshift (@ids, $key_id);
        }
    }

    #&lyris::DisplayAssoc(%Subjects);
    #&lyris::DisplayArray(@subject_ordering);
    %messages = %Mess;
    #@_ = %Mess;
    return @ids;
}

sub OrganizeMessages {

    #my $FirstDate = "";
    #my $LastDate = "";
    my $This_line;
    my $Date;
    #my $FirstDate;
    #my $LastDate;
    my $Subject;
    my $Author;
    my $Email;
    my $name;
    #my %Mess;
    undef %Mess;

    foreach $EachID (keys(%messages)) {
        $This_line = $messages{$EachID};
        $This_line =~ /s\[(.*)\]s a\[(.*)\]a d\[(.*)\]d/;
        $Date = $3;
        if (($Date < $FirstDate) || ($FirstDate eq "")) {
            $FirstDate = $Date;
        }

        if (($Date > $LastDate) || ($LastDate eq "")) {
            $LastDate = $Date;
        }
    }

    $LastDate = &lweb::ReformatDate($LastDate);
    $FirstDate = &lweb::ReformatDate($FirstDate);

    if ($lweb::cgi->param('DisplayOrder') eq 'by_date') {

        foreach $EachID (keys(%messages)) {
            $This_line = $messages{$EachID};
            ($Subject, $Author, $Date) = &lweb::ParseMessageLine($This_line);
            #$This_line =~ /s\[(.*)\]s a\[(.*)\]a d\[(.*)\]d/;

            #$Subject = $1;
            #$Author = $2;
            #$Date = $3;

            ($email, $name) = &lweb::SplitRfcEmailAddress($Author);
            if (length($name) > 0) {
                $disp_author = $name;
            }
            elsif (length($email) > 0) {
                $disp_author = $email;
            }
            else {
                $disp_author = "unknown";
            }

            if ($EachID > 0) {
                $Mess{$EachID} = "[".&lweb::ReformatDate($Date)."] $Subject ($disp_author)";
            }
        }
        %messages = %Mess;
        @message_keys = reverse sort numerically (keys(%messages));
        return;
    }
    elsif ($lweb::cgi->param('DisplayOrder') eq 'by_author') {

        foreach $EachID (keys(%messages)) {
            $This_line = $messages{$EachID};
            ($Subject, $Author, $Date) = &lweb::ParseMessageLine($This_line);
            #$This_line =~ /s\[(.*)\]s a\[(.*)\]a d\[(.*)\]d/;

            #$Subject = $1;
            #$Author = $2;
            #$Date = $3;

            ($email, $name) = &lweb::SplitRfcEmailAddress($Author);
            if (length($name) > 0) {
                $disp_author = $name;
            }
            elsif (length($email) > 0) {
                $disp_author = $email;
            }
            else {
                $disp_author = "unknown";
            }

            if ($EachID > 0) {
                $Mess{$EachID} = "($disp_author) $Subject [".&lweb::ReformatDate($Date)."]";
            }
        }
        @message_keys = &lweb::ConvertAssoc2VSortArray(%Mess);
        %messages = %Mess;
        return;
    }
    #elsif ($lweb::cgi->param('DisplayOrder') eq 'by_subject') {
    #    @message_keys = sort numerically (keys(%messages));
    #}
    else  {
        @message_keys = &lweb::ThreadMessages(%messages);
    }
}

sub RandomPassword {
    if ($random_seeded != 1) {
        $random_seeded = 1;
        srand;
    }

    $random_number = int(rand(999999));
    return substr($random_number, 0, 5);
}

sub CbBool2Text() {
    if ($_[0] eq 'T') {
        return "yes";
    }
    else {
        return "no";
    }

}

sub ParseMessageLine {
    $_[0] =~ /s\[(.*)\]s a\[(.*)\]a d\[(.*)\]d/;
    
    local($Subject) = $1;
    local($Author) = $2;
    local($Date) = $3;
    
    if (length($lweb::cgi->param('list_from')) > 0) {
        $Author = $lweb::cgi->param('list_from');
    }
    return ($Subject, $Author, $Date);
}

sub ParsePackedDate {
    my $tmp_auto_ap_date = $_[0];
    $tmp_auto_ap_date =~ /(\d\d\d\d)(\d\d)(\d\d)(\d\d)(\d\d)/;
    my $rel_year = $1;
    my $rel_month = $2;
    my $rel_day = $3;
    my $rel_hour = $4;
    my $rel_minute = $5;
    my $disp_date = ($rel_year).'/'.($rel_month).'/'.($rel_day).' '.($rel_hour).':'.$rel_minute;
    return $disp_date;
}

1;

__END__

