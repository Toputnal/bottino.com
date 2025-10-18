#!/usr/bin/perl

# import list of email address into a Lyris list, reads the ListProc ".subscribers" format

# import Lyris libraries
require 'lyrislib.pl';

    # specify the configuration filename for the Lyris Perl API
    $lyris::config_filename = 'lyris.plc';
    #if (!(-r $lyris::config_filename)) { print "Lyris configuration file '$lyris::config_filename' was not found.  You may have to edit this script to point to it."; exit; };

    # initialize Lyris interface, 
    &lyris::init;

    # Display a welcome message
    print "This program imports a list of email addresses into an existing \nLyris mailing list.\n\n";
    print "This is useful if you are moving your list from another mailing list \nprogram, and need to automatically subscribe a number of people.\n\n";
    print "Each email address must be on a separate line. Any text after the \nemail address is assumed to be the person's name.\n\n";

    # ask for the name of the list
    print "Enter the name of the Lyris list, or blank to quit.\n-->";
    #List = "list1";
    $List = <STDIN>;
    $List = &Trim($List);
    if (length($List) < 1) { exit; }

    # check that the list really does exist
    my %Attribs;
    %Attribs = &lyris::ListAttribs($List);
    if (length($Attribs{'Name'}) < 1) { print "That list name does not exist.\n"; exit; };

    # ask for the filename of the email addres file
    print "\n------------------------------------------\n\nEnter the name of the email address file, or blank to quit.\n-->";
    $File = <STDIN>;
    #$File = 'vince.txt';
    $File = &Trim($File);
    if (length($File) < 1) { exit; }

    # check that the file exists and is readable
    if (!(-r $File)) { print "File not found.\n"; exit; };

    print "\n------------------------------------------\n\nType the word 'skip' if you would like the import program to NOT\ncheck in the Lyris members' table for duplicate members during the\nimport process. Just press return to default to YES, do dupe checking.\n\nDisabling dupe checking speeds importing up by 35%, but can result in\nduplicate members if you are importing members which already exist.\n\nPress RETURN or type 'skip'\n-->";
    $skip = <STDIN>;
    if ($skip =~ 'skip') {
        $skip = "no";
    }
    else {
        $skip = "";
    }


    print "\n\nWorking...\n\n";

    #defines how often to do the import command
    $chunk = 200;

    # do the import
    &import_users($List, $File);


    print "\n\nDone!\n";
    print ("Total timing is ".(time - $^T)." seconds.\n");
                   
sub import_users {
    unlink ">results.txt";
    open (RESULTS, ">results.txt");
    print RESULTS "A '0' indicates a failure, any other number indicates success\n\n";

    my ($ListName, $FileName) = @_;

    # holds all the attributes of one Lyris member
    my %ThisAttribs;

    # holds the MessageID Lyris assigned to the newly created message
    my $message_id;

    # holds the current member
    my $Name;
    my $Email;

    # counts the message number, for informational purposes only
    my $Counter;

    # checks to see if a user already exists by that email address
    my $check_result;

    # number of approvals needed
    %ListAttribs = &lyris::ListAttribs ( $List );
    $ThisAttribs{'NumAppNeed'} = $ListAttribs{'ApproveNum'};

    $ThisAttribs{'ReceiveAck'} = "F";
    $ThisAttribs{'SubType'} = "mail";
    $ThisAttribs{'MemberType'} = 'normal';
    $ThisAttribs{'List'} = $List;
    $orig_subtype = $ThisAttribs{'SubType'};

    open (ARCHIVE, $FileName);
    $failed = "";
    $mem_count = 1;
    $since_last_save = 1;

    while ($ThisLine = <ARCHIVE>) {
        $Counter++;

        ($Email, $Name, $sub_type) = &SplitRfcEmailAddress($ThisLine);

        $ThisAttribs{'EmailAddr'} = $Email;
        $ThisAttribs{'FullName'} = $Name;

        undef $this_subtype;
        if (length($sub_type) > 0) {
            $ThisAttribs{'SubType'} = $sub_type;
            $this_subtype = ", $sub_type ";
        }
        else {
            # if no subtype is defined, then use default 
            $ThisAttribs{'SubType'} = $orig_subtype;
        }

        if (length($Email) < 1) {
            print "----------------------------------------\nSkipping unknown line:\n$ThisLine\n";
        }
        else {
            #print "----------------------------------------\n$ThisLine\n\n  Email: $Email\n  Type: $Ack\n  Password: $Password\n  Conceal: $Conceal\n  Name: $Name\n";
    
            if (exists($check_result{$Email})) {
                print "Skipping duplicate email address: $Email\n";
            }
            else {
                $check_result{$Email} = 1;
                &SaveBatch(%ThisAttribs);
                $mem_count++;
                $since_last_save++;

                if ($since_last_save >= $chunk) {
                    
                    print "Creating ".($mem_count-$old_mem_count)." members: ".($old_mem_count+0)." - ".$mem_count."\n";
                    $old_mem_count = $mem_count;
                    $result = &lyris::MemberBatchCreate($string_to_send, $skip);
                    print RESULTS $result;
                    undef $string_to_send;
                    $since_last_save = 0;
                }
            }
        }
    }
    close (ARCHIVE);

    print "Creating ".($mem_count-$old_mem_count)." members: ".($old_mem_count+0)." - ".$mem_count."\n";
    $old_mem_count = $mem_count;
    $result = &lyris::MemberBatchCreate($string_to_send, $skip);


    print RESULTS $result."\n";
    close(RESULTS);
    print "\n---\nImport results have been saved to 'results.txt'.";
    #&DisplayAssoc(%all_attribs);
    #print ("Sending command after: ".(time - $^T)." seconds.<br>\n");
    #&DisplayAssoc(%all_results);
}

sub SaveBatch {
    my %array = @_;
    foreach $key(keys(%array)) {
        $string_to_send .= $key.":".$array{$key}."\n";
    }
    $string_to_send .= "---\n";
};

sub DisplayAssoc {
    print "===================================\n";
    my %array = @_;
    foreach $key(keys(%array)) {
        print $key.": ".$array{$key}."\n---\n";
    }
}

# removes whitespace at the beginnign and end of a string
sub Trim {
    local $tmp = $_[0];
    $tmp =~ s/[\s]+$//g;
    $tmp =~ s/^[\s]+//g;
    $tmp =~ s/[\s]+$//g;
    $tmp =~ s/^[\s]+//g;

    $tmp =~ s/^ +//g;
    $tmp =~ s/ +$//g;

    return($tmp);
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
        elsif ($2 eq 'DIGEST') {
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


