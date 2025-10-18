# lyris.pl - Perl5 interface to Lyris
# Copyright 1996 Walter Shelby Group Ltd.
# All rights reserved worldwide.

package lyris;

    use CGI;

# uncomment this if you are running AOLServer, otherwise, due to a bug in AOLserver, TCP/IP will not work
#$ENV{"SYSTEMROOT"} = "C:\\WINNT35";

#open (ELOG, '>/temp/lyris.txt');
# displays the designated message on the screen, if debug is on.
sub message {
    $lweb::debug_log .= $_[0]."\n";
    # if debugging is not on, don't show message
    #if ($lyris::debug ne 'yes') { return };
}

sub init {

    $lyris::true = 1;
    $lyris::false = 0;

    $lyris::failure = $lyris::false;
    $lyris::success = $lyris::true;

    $lyris::yes = $lyris::true;
    $lyris::no = $lyris::false;

    $lyris::error = "~~error~~";

    if ($lyris::connected == $lyris::yes) {
        &lyris::disconnect;
        undef $lyris::connected;
    }

    &lyris::config_init;
    &lyris::socket_init;
}

sub config_init {

    if (length($lyris::config_filename) < 1) { $lyris::config_filename = $0."c" };
    $retval = open ('CONFIG_FILE' , $lyris::config_filename);

    if (!($retval)) {
        # use defaults if no config file
        $lyris::site = '';
        $lyris::server_ip_port = '2020';
        $lyris::socket_retries = 1;
        $lyris::lyris_url = '/lyris';
        $lyris::debug = 'no';
        $lyris::password = 'LCPPasswd';

        # need to do better with determining temporary directory, but it's not used yet, so it doesn't need to be correct yet
        $lyris::temp = 'temp';

        if (length($lyris::server_ip_address) == 0) {
            $lyris::server_ip_address = '127.0.0.1';
        }
        $lyris::admin_allowed = 1;
        $lyris::user_allowed = 1;
    }
    else {
        $lyris::ConfigFile = new CGI( \*CONFIG_FILE );
        $lyris::ConfigFile->import_names('lyris');
        close('CONFIG_FILE');
        $lyris::default_site = $lyris::site;

    }

    #$lyris::debug = 'yes';

    &lyris::assert('length($lyris::server_ip_address) >= 6');
    &lyris::assert('$lyris::server_ip_port > 0');
    &lyris::assert('$lyris::socket_retries > 0');
    &lyris::assert('length($lyris::lyris_url) > 0');
}

# optional initialization which determines debug mode, and admin/user interface rights
sub init_each_time {
    $lyris::debug = 'no';
    $lyris::site = $lyris::default_site;

    if ($ENV{'REMOTE_ADDR'} =~ '207.90.155') {$lyris::debug = 'yes'};

    $lyris::user_allowed = 1;
    if (($lyris::user_ip > 0)) {
        $lyris::user_allowed = 0;
        foreach $ip(($lyris::user_ip, $lyris::admin_ip)) {
            if (index($ENV{'REMOTE_ADDR'}, $ip) > -1) {
                $lyris::user_allowed = 1;
                last;
            }
        }
    }

    $lyris::admin_allowed = 1;
    if ($lyris::admin_ip > 0) {
        $lyris::admin_allowed = 0;
        foreach $ip($lyris::admin_ip) {
            if (index($ENV{'REMOTE_ADDR'}, $ip) > -1) {
                $lyris::admin_allowed = 1;
                $lyris::user_allowed = 1;
                last;
            }
        }
    }
}

# creates the background information needed to create, bind and connect a socket
sub socket_init {

    my @IpParts = split(/\./, $lyris::server_ip_address);
    my $PackedAddress = chr($IpParts[0]) . chr($IpParts[1]) . chr($IpParts[2]) . chr($IpParts[3]);
    #print "repacking address: $lyris::server_ip_address\n";

    my $sockaddr = 'S n a4 x8';
    my ($name,$aliases,$temp_prot) = getprotobyname('tcp');
    $lyris::proto = $temp_prot;

    $lyris::AF_INET = 2;

    #################
    # SOLARIS and IRIX socket values
    #$lyris::SOCK_STREAM = 2;

    #################
    # WINDOWS, AIX (and most others) socket values
    $lyris::SOCK_STREAM = 1;

    #################
    # the correct, cross platform way to get the socket values, by using "use Socket"
    #$lyris::AF_INET = &Socket::AF_INET;
    #$lyris::SOCK_STREAM  = &Socket::SOCK_STREAM;
    undef $lyris::local_host, $lyris::remote_host;
    $lyris::local_host = pack($sockaddr, $lyris::AF_INET, 0, "");
    $lyris::remote_host = pack($sockaddr, $lyris::AF_INET, $lyris::server_ip_port, $PackedAddress);

    $lyris::initialized = $lyris::yes;
}

# creates a socket which will be used for connecting to the lyris server
sub create_socket {
    #print "::AF_INET, ::SOCK_STREAM\n";
    #print &Socket::AF_INET.", ".&Socket::SOCK_STREAM."\n";
    #if (socket(aSocket, 2, 1, $lyris::proto)) {
    if (socket(aSocket, $lyris::AF_INET, $lyris::SOCK_STREAM, $lyris::proto)) {
        return $lyris::success;
    }
    return $lyris::failure;
}

# binds the socket to the local host IP address
sub bind_socket {
    if (bind(aSocket, $lyris::local_host)) {
        return $lyris::success;
    }
    return $lyris::failure;
}

# connect to the lyris server IP address and port designated in the config file
sub connect_socket {
    if (connect(aSocket, $lyris::remote_host)) {
        $lyris::connected = $lyris::yes;
        return $lyris::success;
    }
    return $lyris::failure;
}

# convenience class which creates a socket, binds it and connects to the lyris server.
# a connect request can sometimes fail (perhaps the OS socket cleanup routine hasn't yet run)
# and so this routine will attempt connect retries, the number of retries being defined
# in the config file.
sub connect {

    if ((!defined $lyris::initialized) || ($lyris::initialized != $lyris::yes)) {
        #&debug::message("Not initialized, so doing auto-init");
        &lyris::init;
    }

    if (&lyris::create_socket != $lyris::success) {
        die "create socket failed: $!\n";
    }

    if (&lyris::bind_socket != $lyris::success) {
        die "bind socket failed: $!\n";
    }

    if (&lyris::connect_socket != $lyris::success) {
        #my $socket_connected = $lyris::no;
        #my $count_down;
        #for ($count_down = $lyris::socket_retries; $count_down > 0; $count_down-- ) {
        #    &lyris::message ("Retrying connect to ".$lyris::server_ip_address." ".$lyris::server_ip_port." attempt #".($lyris::socket_retries - $count_down + 1));
        #    if (&lyris::connect_socket == $lyris::success) {
        #        $socket_connected = $lyris::yes;
        #        last;
        #    }
        #}

        #if ($socket_connected != $lyris::yes) {
        &lyris::message ("Failed to connect to ".$lyris::server_ip_address." ".$lyris::server_ip_port);

        # note: we use a "print" statement here because output on the "die" command
        # is sent to STDERR, which is usually not displayed by a web server, and we want
        # this output to be on the web server.  You can change these lines below if you
        # want to capture the die{} from within perl yourself. The lines below attempt
        # to determine if we are running under a CGI environment by checking for
        # $ENV{'REMOTE_ADDR'} and printing if we are under CGI.
        if (length($lyris::down) > 0) {
            if ($ENV{'REMOTE_ADDR'}) {
                print STDOUT "<html>".$lyris::down."</html>\n";
            }
            die "<html>".$lyris::down."</html>\n";
        }
        else {
            if ($ENV{'REMOTE_ADDR'}) {
                print STDOUT "<html><h3>This Lyris Server is currently unavailable.<br>\n</h3><hr></html>\n";
            }
            die "<html><h3>This Lyris Server is currently unavailable.<br>\n</h3><hr></html>\n";
        }
    }

    # send the LCP username and password
    &lyris::get;
    &lyris::put("LCP");
    local $retval = &lyris::put($lyris::password);
    if ($retval eq $lyris::error) {
        print STDOUT "<h1>Web Interface authentication failed.</h1>\n<h3>Either this Web Server is not a security-approved web interface host for this Lyris server, or the LCP password is incorrect.</h3><p><hr><hr><hr>\n";
    }
    return $lyris::success;
}

# ends a session with a lyris server.  sends the "exit" command and closes the socket connection.
sub disconnect {
    close(aSocket);
    $lyris::socket_connected = $lyris::no;
    &lyris::message("Closing down socket");
    undef $lyris::initialized;
}

# sends the designated string to the lyris server.  if not already connected to the lyris server,
# this calls 'connect' to instantiate a connection.
sub put {

    if (index($_[0], "\n") > -1) {
        my ($package, $filename, $line) = caller();
        print "\nERROR: CR found in PUT call made from $filename, line $line, context '$package'.\n\n";
        exit;
    };
    if ((!defined $lyris::connected) || ($lyris::connected != $lyris::yes)) {
        #&lyris::message("Not connected, so doing auto-connect");
        if (&lyris::connect != $lyris::success) {
            return $lyris::failure;
        }
    }
    # the return value of the send is the # of characters sent.
    # If 0 characters were sent, an error occured and the socket is dead.
    # return an error to indicate that

    if ( send(aSocket, $_[0]."\n", 0 ) > 1) {
        return &lyris::get;
    }
    else {
        # If the socket is not connected, then try a reconnect, and retry the send
        # This test is for mod_perl and PerlEx, who keep a persistent connection with
        # the Lyris server, but that connection may come down if the Lyris server is
        # restarted, or due to inactivity (Lyris disconnects the LCP connection if there
        # is no activity)
        $lyris::socket_connected = $lyris::no;
        if (&lyris::connect != $lyris::success) {
            return $lyris::failure;
        }
        else {
            if ( send(aSocket, $_[0]."\n", 0 ) > 1) {
                return &lyris::get;
            }
            else {
                return $lyris::failure;
            }
        }
        return $lyris::error;
    }
}

# receives all the characters being sent from a lyris server.  This is usually run at the beginning
# of a connection (to get the welcome message) and after each command sent (to get the response and/or
# the next cursor prompt.  this routine will keep looking for input until it reaches the lyris
# prompt '## ' or the server disconnects the connection.  All lyris commands end with a lyris prompt,
# to indicate that the lyris server is ready for more input.
sub get {
    my $ReturnString = "";
    my $LeaveRecv = $lyris::no;
    my $ThisRecvString = "";

    # this while{} loop reads the "welcome" header from a Lyris login prompt.
    while ($LeaveRecv eq $lyris::no) {
        my $retval = recv (aSocket, $ThisRecvString, 2000, 0);

        # if nothing was received, the socket was closed on the other end, or a bad error has occured.  Shut down everything.
        if (length($ThisRecvString) < 1) {
            $LeaveRecv = $lyris::yes;
            $ReturnString = $lyris::error;
        }

        $ReturnString .= $ThisRecvString;

        # stop looking for more received data when we get the end-of-output cursor marker "%% "
        if (substr($ReturnString, length($ReturnString) - 3) eq '%% ') {
            $LeaveRecv = $lyris::yes;

            # remove the final cursor from the string returned.
            chop($ReturnString);
            chop($ReturnString);
            chop($ReturnString);
        }
    }
    return $ReturnString;
}

# debugging classes, which have no effect when debugging is off (which is set in the config file)

# asserts that the if() clause passed to it is true, otherwise halts execution and displays
# the program location where the assertion failed.
# example: assert('$a > 1')
sub assert {
    # if debugging is not on, don't do assertion
    if ($lyris::debug ne 'yes') { return; };

    my $Params = $_[0];
    my $Test =  "if ((" . $Params . ") == 1) { return 1; } else { return 0 };";
    if (eval($Test) == 1) {
        return;
    }
    my ($package, $filename, $line) = caller();
    &message( "\nAssertion failed: '$Params'\nAt $filename, line $line, context '$package'.\n\n");
    exit;
}

# Lyris Control Protocol uses the Perl4 mnemonics for TRUE and FALSE, which are the strings 'TRUE' and 'FALSE'
# this routing ensures that we do pass the right thing to LCP
sub Bool2LBool {
    if ($_[0] eq FALSE) { return 'FALSE'; }
    return 'TRUE';
}

sub StoreArray {
    my @array = @_;
    my $ReturnString = 'undef(@array);';

    my $count = 0;
    foreach $item (@array) {
        $ReturnString .= '$array['.$count.']='.&lyris::ConvertStringToLCP($item).';';
        $count++;
    }
    return $ReturnString;

}

# Create LCP code for storing a Perl array in LCP
# Performs the necessary escaping of \n \" \\
sub CreateAssoc {
    my %Array = @_;
    my $ReturnString = 'undef(%array);';
    my $key = '';
    foreach $key(keys(%Array)) {
        $ReturnString .= '$array{"'.$key.'"}='.&lyris::ConvertStringToLCP($Array{$key}).';';
    }
    return $ReturnString;
}

sub ConvertStringToLCP {
    my $String = $_[0];

    # remove \r 
    $String =~ s/\r\n/\n/g;
    $String =~ s/\r/\n/g;

    # convert quote (") into chr(34)
    $String =~ s/"/".chr(34)."/g;

    # convert slash (\) into chr(92)
    $String =~ s/\\/".chr(92)."/g;

    # convert carriage return (\n) into chr(13)
    $String =~ s/\n/".chr(13)."/g;

    # wrap the string in quotes
    $String = '"'.$String.'"';

    # remove unnecessary empty quotes
    $String =~ s/\.""//g;

    return $String;

}

# takes as input the result of the LCP command Assoc2String, parses it and returns it as an associative array.
sub ParseReturnedAssoc {

    my %ReturnAssoc;
    if (&NoError($_[0]) != $lyris::success) {
        return %ReturnAssoc;
    }

    my $ReturnText = $_[0];

    #remove carriage return
    chop($ReturnText);

    # check for end marker: ~~E and remove it
    if (substr($ReturnText, length($ReturnText) - 3, 3) eq '~~E') {
        chop($ReturnText);
        chop($ReturnText);
        chop($ReturnText);
    }
    else {
        # if there is no return marker, there's a problem, return nothing.
        return %ReturnAssoc;
    }

    my @AllRows = split(/~~K/, $ReturnText);
    my $EachRow;
    foreach $EachRow(@AllRows) {
        my $ThisValuePosition = index($EachRow, '~~V');
        if ($ThisValuePosition > 0) {
            my $ThisKey = substr($EachRow, 0, $ThisValuePosition);
            my $ThisValue = substr($EachRow, $ThisValuePosition + 3);
            $ReturnAssoc{$ThisKey} = $ThisValue;
        }
    }
    return %ReturnAssoc;
}

# takes as input the result of the LCP command Array2String, parses it and returns it as an associative array.
sub ParseReturnedArray {
    my @ReturnArray;
    if (&NoError($_[0]) != $lyris::success) {
        return @ReturnArray;
    }

    my $ReturnText = $_[0];

    #remove carriage return
    chop($ReturnText);

    # check for end marker: ~~E and remove it
    if (substr($ReturnText, length($ReturnText) - 3, 3) eq '~~E') {
        chop($ReturnText);
        chop($ReturnText);
        chop($ReturnText);
    }
    else {
        # if there is no return marker, there's a problem, return nothing.
        return @ReturnArray;
    }

    my @AllRows = split(/~~V/, $ReturnText);
    my $EachRow;
    foreach $EachRow(@AllRows) {
        if (length($EachRow) > 0) {
            push (@ReturnArray, $EachRow);
        };
    }
    return @ReturnArray;
}

# Checks to see if the string passed to it contains the error-indicator key: '!! ' in it.  Return failure if it does.
sub NoError {
    if (substr( $_[0], 0, 3) eq '!! ') { return $lyris::failure } else { return $lyris::success };
}

sub DisplayAssoc {
    my %array = @_;
    foreach $key(keys(%array)) {
        &lyris::message($key.": ".$array{$key});
    }
}

sub DisplayArray {
    my @array = @_;
    my $count = 0;
    foreach $item(@array) {
        &lyris::message($count.": ".$item);
        $count++;
    }
}


# defines the calling protoypes for LCP commands, used by the autoloader.  These are:
# no0  = passes no parameters, returns nothing
# as0  = passes no parameters, returns an associative array, as in "%assoc = &Command;"
# as1  = passes one parameter, returns an associative array, as in "%assoc = &Command("string");"
# as2  = passes two parameters, returns an associative array, as in "%assoc = &Command("string", "string");"
# ar0  = passes no parameters, returns a standard array, as in "@array = &Command;"
# ar1  = passes one parameter, returns a standard array, as in "@array = &Command("string");"
# boas = passes an associative array, returns a success/failure boolean, as in "$success = &Command(%assoc);"
# asas = passes an associative array, returns a as associative array
# bo1 = passes one parameter, returns a success/failure boolean, as in "$success = &Command("string");"
# bo2 = passes two parameters, returns a success/failure boolean, as in "$success = &Command("string", "string");"
# st0 = passes no parameters, returns a string, as in "$string = &Command("string");"
# st1 = passes one parameter, returns a string, as in "$string = &Command("string");"
# st2 = passes two parameters, returns a string, as in "$string = &Command("string", "string");"
# st3 = passes three parameters, returns a string, as in "$string = &Command("string", "string", "string");"
# ar3b = passes four parameters, the fourth of which is a boolean TRUE/FALSE, and returns an array, as in "@array = &Command( "string", "string", "string", TRUE);
# as3b = passes four parameters, the fourth of which is a boolean TRUE/FALSE, and returns an associative array, as in "%assoc = &Command( "string", "string", "string", TRUE);

%lyris_lcp_format = (
'ConfigAll'             => 'ar0',
'ConfigAttribs'         => 'as1',
'ConfigCreate'          => 'boas',
'ConfigDelete'          => 'bo1',
'ConfigSerialLimits'    => 'as1',
'ConfigSerialVerify'    => 'bo1',
'ConfigUpdate'          => 'boas',
'CountryAll'            => 'ar0',
'CountryAttNetCode'     => 'as1',
'CountryAttribs'        => 'as1',
'CountryCreate'         => 'boas',
'CountryDelete'         => 'bo1',
'CountryEngNat'         => 'as0',
'CountryLangList'       => 'ar0',
'CountryLangListEngNat' => 'as0',
'CountryLanguages'      => 'ar1',
'CountryPrimLang'       => 'st1',
'StatsAll'              => 'st0',
'ConfigReload'          => 'no0',
'ConfigAllAttribs'      => 'as0',
'StatsMailSend'         => 'st0',
'FirstTcpip'            => 'st0',
'IdReset'               => 'st0',
'CountryUpdate'         => 'boas',
'DocAll'                => 'ar1',
'DocAllID'              => 'ar1',
'DocAttribs'            => 'as2',
'DocAttribsID'          => 'as1',
'DocCreate'             => 'stas',
'DocDelete'             => 'bo2',
'DocDeleteID'           => 'bo1',
'DocIDLangTitle'        => 'as1',
'DocTitleNative'        => 'as1',
'DocTitleType'          => 'ar2',
'DocTitleTypeText'      => 'as2',
'DocTypesAll'           => 'ar0',
'DocTypesAllDesc'       => 'as0',
'DocUpdate'             => 'boas',
'DocUpdateID'           => 'boas',
'FileAll'               => 'ar0',
'FileAttribs'           => 'as1',
'FileCreate'            => 'boas',
'FileDelete'            => 'bo1',
'FileForList'           => 'ar1',
'FileUpdate'            => 'boas',
'InMailAddrTo'          => 'ar1',
'InMailAttribs'         => 'as1',
'InMailCreate'          => 'stas',
'InMailDelete'          => 'bo1',
'InMailDelete'          => 'bo1',
'InMailList'            => 'ar1',
'InMailStatus'          => 'ar1',
'InMailSummary'         => 'as1',
'InMailSummaryList'     => 'as2',
'InMailType'            => 'ar1',
'InMailUpdate'          => 'boas',
'ListAll'               => 'ar0',
'ListAttribs'           => 'as1',
'ListCreate'            => 'boas',
'ConfigMultiUpdate'     => 'asas',
'MemberBatchCreate'     => 'st2',
'ListDelete'            => 'bo1',
'ListForSite'           => 'ar1',
'ListForTopic'          => 'ar1',
'ListForTopicAll'       => 'ar1',
'ListForTopicLogo'      => 'as1',
'ListUpdate'            => 'boas',
'LogAll'                => 'ar0',
'LogAllRange'           => 'ar2',
'LogAllRangeText'       => 'as2',
'LogAttribs'            => 'as1',
'LogCreate'             => 'boas',
'LogDelete'             => 'bo1',
'LogDeleteRange'        => 'bo2',
'LogFromCreated'        => 'ar1',
'LogFromCreatedRange'   => 'ar2',
'LogFromReferer'        => 'ar1',
'LogFromUser'           => 'ar1',
'LogMinMax'             => 'ar0',
'LogUpdate'             => 'boas',
'MemberAllEmailID'      => 'as1',
'MemberAllNameEmail'    => 'as1',
'MemberCountBySubDate'  => 'as1',
'MemberAllNameID'       => 'as1',
'MemberAttEmailList'    => 'as2',
'MemberAttNameList'     => 'as2',
'MemberAttribs'         => 'as1',
'MemberCreate'          => 'stas',
'MemberDelAllList'      => 'st1',
'MemberDelEmailList'    => 'bo2',
'MemberDelNameList'     => 'bo2',
'MemberDelete'          => 'bo1',
'MemberCount'           => 'st1',
'MemberWhoAdmin'        => 'ar1',
'MemberWhoAdminText'    => 'as1',
'MemberFromList'        => 'ar1',
'MemberFromListText'    => 'as1',
'MemberGetNumber'       => 'st2',
'MemberLogin'           => 'st3',
'MemberSomeFromListStat'=> 'as4',
'MemberSomeFromListSubtype'=> 'as4',
'MemberSomeFromListText'=> 'as3',
'MemberUpdate'          => 'boas',
'MemberWhatAdmin'       => 'ar2',
'MemberWhatLists'       => 'ar1',
'MessageAttribs'        => 'as1',
'MessageCreate'         => 'stas',
'MessageDates'          => 'ar1',
'MessageDelete'         => 'bo1',
'MessageDescripts'      => 'asar',
'MemberEmailMulti'      => 'asar',
'MessageFetchAroundText'=> 'as4b',
'MessageFetchSome'      => 'ar3b',
'MessageFetchSomeText'  => 'as3b',
'MessageFromDate'       => 'st2',
'MessageFromList'       => 'ar1',
'MessageFromStatus'     => 'ar1',
'MessageNext'           => 'st2',
'MessageNextText'       => 'as2',
'MessagePrevious'       => 'st2',
'MessageSearch'         => 'as3b3',
'MessageUpdate'         => 'boas',
'ModerateAll'           => 'ar1',
'ModerateAllText'       => 'as1',
'ModerateAllText'       => 'as1',
'ModerateApprove'       => 'bo1',
'ModerateAttribs'       => 'as1',
'ModerateCreate'        => 'boas',
'ModerateDelete'        => 'bo1',
'ModerateMailUpdate'    => 'boas',
'ModerateReject'        => 'bo1',
'ModerateUpdate'        => 'boas',
'OutMailAll'            => 'ar0',
'OutMailAttribs'        => 'as1',
'OutMailCreate'         => 'stas',
'OutMailDelete'         => 'bo1',
'OutMailList'           => 'ar1',
'OutMailStatus'         => 'ar1',
'OutMailSummary'        => 'as1',
'OutMailSummaryList'    => 'as2',
'OutMailSummaryListType'=> 'as3',
'OutMailSummaryStatusListType'=> 'as4',
'OutMailSummaryStatusType'=> 'as3',
'OutMailSummaryType'    => 'as2',
'OutMailType'           => 'ar1',
'OutMailUpdate'         => 'boas',
'PeopleAll'             => 'ar1',
'PeopleAttribs'         => 'as1',
'PeopleCreate'          => 'boas',
'PeopleDelete'          => 'bo1',
'PeopleNameEmail'       => 'as1',
'PeopleUpdate'          => 'boas',
'PhraseAll'             => 'ar0',
'PhraseAllText'         => 'as1',
'PhraseAttribs'         => 'as1',
'PhraseCreate'          => 'stas',
'PhraseDelete'          => 'bo1',
'PhraseFromAppliesTo'   => 'ar1',
'PhraseFromContext'     => 'ar1',
'PhraseIDText'          => 'as2',
'PhraseUpdate'          => 'boas',
'RespondAll'            => 'ar0',
'RespondAttribs'        => 'as1',
'RespondByList'         => 'as1',
'RespondBySite'         => 'as1',
'RespondCreate'         => 'boas',
'RespondDelete'         => 'bo1',
'RespondUpdate'         => 'boas',
'SiteAll'               => 'ar0',
'SiteAttribs'           => 'as1',
'SiteForHostname'       => 'as1',
'SiteCreate'            => 'boas',
'SiteDelete'            => 'bo1',
'SiteUpdate'            => 'boas',
'TopicAll'              => 'ar1',
'TopicAllLogo'          => 'as1',
'TopicAttribs'          => 'as1',
'TopicCreate'           => 'boas',
'TopicDelete'           => 'bo1',
'TopicUpdate'           => 'boas',
'shutdown'              => 'imm'
);

AUTOLOAD {
    my $func = $AUTOLOAD;
    my($package, $func_name) = $func=~/(.+)::([^:]+)$/;
    my $format = $lyris_lcp_format{ $func_name };
    &lyris::message ("autoloading: $package :: '$func_name'  format: $format\n");
    
    if ($format eq 'imm')       {
        my $command = $func_name;
        &lyris::message( $command );
        return &lyris::put( $command );
    }
    elsif ($format eq 'as0')       {
        my $command = 'run undef(%array); %array=&'.$func_name.'; print &Assoc2String(%array);';
        &lyris::message( $command );
        return &ParseReturnedAssoc(&lyris::put( $command ))
    }
    elsif ($format eq 'as1')    {
        my $command = 'run undef(%array); %array=&'.$func_name.'('.&ConvertStringToLCP($_[0]).'); print &Assoc2String(%array);';
        &lyris::message( $command );
        return &ParseReturnedAssoc(&lyris::put( $command ))
    }
    elsif ($format eq 'as2')    {
        my $command = 'run undef(%array); %array=&'.$func_name.'('.&ConvertStringToLCP($_[0]).','.&ConvertStringToLCP($_[1]).'); print &Assoc2String(%array);';
        &lyris::message( $command );
        return &ParseReturnedAssoc(&lyris::put( $command ))
    }
    elsif ($format eq 'as3')    {
        my $command = 'run undef(%array); %array=&'.$func_name.'('.&ConvertStringToLCP($_[0]).','.&ConvertStringToLCP($_[1]).','.&ConvertStringToLCP($_[2]).'); print &Assoc2String(%array);';
        &lyris::message( $command );
        return &ParseReturnedAssoc(&lyris::put( $command ))
    }
    elsif ($format eq 'as4')    {
        my $command = 'run undef(%array); %array=&'.$func_name.'('.&ConvertStringToLCP($_[0]).','.&ConvertStringToLCP($_[1]).','.&ConvertStringToLCP($_[2]).','.&ConvertStringToLCP($_[3]).'); print &Assoc2String(%array);';
        &lyris::message( $command );
        return &ParseReturnedAssoc(&lyris::put( $command ))
    }
    elsif ($format eq 'boas')   {
        my $command = 'run '.&CreateAssoc(@_).'assert(&'.$func_name.'(%array) eq TRUE);';
        &lyris::message( $command );
        if (&lyris::put( $command ) eq '') { return $lyris::success; } else { return $lyris::failure; }
    }
    elsif ($format eq 'asas')   {
        my $command = 'run '.&CreateAssoc(@_).'%assoc = &'.$func_name.'(%array); print &Assoc2String(%assoc);';
        &lyris::message( $command );
        #print "running command\n";
        return &ParseReturnedAssoc(&lyris::put( $command ))
    }
    elsif ($format eq 'ar0')    {
        my $command = 'run undef(@array);@array=&'.$func_name.';print &Array2String(@array);';
        &lyris::message( $command );
        return &ParseReturnedArray(&lyris::put( $command ));
    }
    elsif ($format eq 'ar1')    {
        my $command = 'run undef(@array);@array=&'.$func_name.'('.&ConvertStringToLCP($_[0]).');print &Array2String(@array);';
        &lyris::message( $command );
        return &ParseReturnedArray(&lyris::put( $command ));
    }
    elsif ($format eq 'ar2')    {
        my $command = 'run undef(@array);@array=&'.$func_name.'('.&ConvertStringToLCP($_[0]).', '.&ConvertStringToLCP($_[1]).');print &Array2String(@array);';
        &lyris::message( $command );
        return &ParseReturnedArray(&lyris::put( $command ));
    }
    elsif ($format eq 'bo1')    {
        my $command = 'run $b=&'.$func_name.'('.&ConvertStringToLCP($_[0]).');';
        &lyris::message( $command );
        if ( &NoError( &lyris::put( $command ))) { return $lyris::success; } else { return $lyris::failure; }
    }
    elsif ($format eq 'bo2')    {
        my $command = 'run $b=&'.$func_name.'('.&ConvertStringToLCP($_[0]).','.&ConvertStringToLCP($_[1]).');';
        &lyris::message( $command );
        if ( &NoError( &lyris::put( $command ))) { return $lyris::success; } else { return $lyris::failure; }
    }
    elsif ($format eq 'no0')    {
        my $command = 'run &'.$func_name.';';
        &lyris::message( $command );
        &lyris::put( $command );
        return;
    }
    elsif ($format eq 'st0')    {
        my $command = 'run print &'.$func_name.';';
        &lyris::message( $command );
        return &lyris::put( $command );
    }
    elsif ($format eq 'st1')    {
        my $command = 'run print &'.$func_name.'('.&ConvertStringToLCP($_[0]).');';
        &lyris::message( $command );
        return &lyris::put( $command );
    }
    elsif ($format eq 'st2')    {
        my $command = 'run print &'.$func_name.'('.&ConvertStringToLCP($_[0]).','.&ConvertStringToLCP($_[1]).');';
        &lyris::message( $command );
        return &lyris::put( $command );
    }
    elsif ($format eq 'st3')    {
        my $command = 'run print &'.$func_name.'('.&ConvertStringToLCP($_[0]).','.&ConvertStringToLCP($_[1]).','.&ConvertStringToLCP($_[2]).');';
        &lyris::message( $command );
        return &lyris::put( $command );
    }
    elsif ($format eq 'stas')   {
        my $command = 'run '.&CreateAssoc(@_).'print &'.$func_name.'(%array);';
        &lyris::message( $command );
        return &lyris::put( $command );
    }
    elsif ($format eq 'as3b')   {
        my $command = 'run undef(%array); %array=&'.$func_name.'('.&ConvertStringToLCP($_[0]).','.&ConvertStringToLCP($_[1]).','.&ConvertStringToLCP($_[2]).','.&Bool2LBool($_[3]).'); print &Assoc2String(%array);';
        &lyris::message( $command );
        return &ParseReturnedAssoc(&lyris::put( $command ))
    }                                   
    elsif ($format eq 'as4b')   {
        my $command = 'run undef(%array); %array=&'.$func_name.'('.&ConvertStringToLCP($_[0]).','.&ConvertStringToLCP($_[1]).','.&ConvertStringToLCP($_[2]).','.&ConvertStringToLCP($_[3]).','.&Bool2LBool($_[4]).'); print &Assoc2String(%array);';
        &lyris::message( $command );
        return &ParseReturnedAssoc(&lyris::put( $command ))
    }                                   
    elsif ($format eq 'as5b')   {
        my $command = 'run undef(%array); %array=&'.$func_name.'('.&ConvertStringToLCP($_[0]).','.&ConvertStringToLCP($_[1]).','.&ConvertStringToLCP($_[2]).','.&ConvertStringToLCP($_[3]).','.&ConvertStringToLCP($_[4]).','.&Bool2LBool($_[5]).'); print &Assoc2String(%array);';
        &lyris::message( $command );
        return &ParseReturnedAssoc(&lyris::put( $command ))
    }                                   
    elsif ($format eq 'as3b3')   {
        my $command = 'run undef(%array); %array=&'.$func_name.'('.&ConvertStringToLCP($_[0]).','.&ConvertStringToLCP($_[1]).','.&ConvertStringToLCP($_[2]).','.&Bool2LBool($_[3]).','.&Bool2LBool($_[4]).','.&Bool2LBool($_[5]).'); print &Assoc2String(%array);';
        &lyris::message( $command );
        return &ParseReturnedAssoc(&lyris::put( $command ))
    }                                   
    elsif ($format eq 'ar3b')   {
        my $command = 'run undef(@array);@array=&'.$func_name.'('.&ConvertStringToLCP($_[0]).','.&ConvertStringToLCP($_[1]).','.&ConvertStringToLCP($_[2]).','.&Bool2LBool($_[3]).'); print &Array2String(@array);';
        &lyris::message( $command );
        return &ParseReturnedArray(&lyris::put( $command ));
    }                                   
    elsif ($format eq 'asar')   {
        my $command = 'run '.&StoreArray(@_).'undef(%assoc); %assoc=&'.$func_name.'(@array); print &Assoc2String(%assoc);';
        &lyris::message( $command );
        return &ParseReturnedAssoc(&lyris::put( $command ))
    }                                   
    print STDOUT "<h2>ERROR, CALLED UNKNOWN COMMAND $func </h2>";
}

1;

__END__

