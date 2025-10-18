#!/usr/bin/perl

#import list standard archives into Lyris

# import Lyris libraries
require 'lyrislib.pl';

    # specify the configuration filename for the Lyris Perl API
    $lyris::config_filename = 'lyris.plc';
    #if (!(-r $lyris::config_filename)) { print "Lyris configuration file '$lyris::config_filename' was not found.  You may have to edit this script to point to it."; exit; };

    # initialize Lyris interface, 
    &lyris::init;

    $List = $ARGV[0]; 
    @Files = @ARGV;
    shift(@Files);

    #$List = "bach"; 
    #$File = '\temp\neo\incoming.mbx';

    print "This program imports standard mail archives into Lyris archives.\n";
    print "Each new message is assumed to begin with \"From \" line.\n\n";

    if (@ARGV < 2) {
        print "To run this program, you need to supply a Lyris list name, and a list of\n";
        print "text files to import.  For example: \n\n";
        print "  perl imp-arc.pl jazztalk 02-1997.MSG\n\n";
        print "or\n\n";
        print "  perl imp-arc.pl jazztalk *.MSG\n\n";
        exit;
    }

    # check that the list really does exist
    my %Attribs;
    %Attribs = &lyris::ListAttribs($List);
    if (length($Attribs{'Name'}) < 1) { print "That list name does not exist."; exit; };

    foreach $ArchiveFilename(@Files) {
        if (!(-r $ArchiveFilename)) { print "$ArchiveFilename: file not found."; exit; };
        print "Working...\n";
        &import_list_archives($List, $ArchiveFilename);
    }

    print "\n\nDone!\n";
                   
sub import_list_archives {
    my %months;
    $months{"jan"} = 1;
    $months{"feb"} = 2;
    $months{"mar"} = 3;
    $months{"apr"} = 4;
    $months{"may"} = 5;
    $months{"jun"} = 6;
    $months{"jul"} = 7;
    $months{"aug"} = 8;
    $months{"sep"} = 9;
    $months{"oct"} = 10;
    $months{"nov"} = 11;
    $months{"dec"} = 12;

    my ($ListName, $FileName) = @_;

    # holds all the attributes of one Lyris message
    my %ThisAttribs;

    # holds the MessageID Lyris assigned to the newly created message
    my $message_id;

    # holds the current message
    my $ThisMessage;

    # counts the message number, for informational purposes only
    my $Counter;

    open (ARCHIVE, $FileName);
    #binmode ARCHIVE;

    while ($ThisLine = <ARCHIVE>) {

        # if "From " is found, then this is a new message, so save the previous message
        if (substr($ThisLine, 0, 5) eq "From ") {

            # look for two carriage returns as the delimeter between the message header and the message body
            $HdrPos = index($ThisMessage, "\n\n");

            # if the message has a header, then proceed
            if ($HdrPos > 0) {

                # extact the message header
                $HdrAll = substr($ThisMessage, 0, $HdrPos);

                # extract the message body
                $Body = substr($ThisMessage, $HdrPos + 2);

                # find the subject line
                $SubjectPos = index($ThisMessage, "Subject: ");
                $EndSubjectPos = index($ThisMessage, "\n", $SubjectPos);

                # find the date line
                $DatePos = index($ThisMessage, "Date: ");
                $EndDatePos = index($ThisMessage, "\n", $DatePos);

                # find the from line
                $FromPos = index($ThisMessage, "From: ");
                $EndFromPos = index($ThisMessage, "\n", $FromPos);

                # if the message has a subject, the proceed.
                if ($SubjectPos > 0) {

                    # extract the From line from the header
                    $From = &Trim(substr($ThisMessage, $FromPos + 6, $EndFromPos - $FromPos - 6));

                    # extract the subject line from the header
                    $Subject = &Trim(substr($ThisMessage, $SubjectPos + 9, $EndSubjectPos - $SubjectPos - 9));

                    # extract the date line from the header
                    if ($DatePos > -1) {
                        $Date = &Trim(substr($ThisMessage, $DatePos + 6, $EndDatePos - $DatePos - 6));
                        $Date = lc($Date);
    
                        # parse mail date format
                        $Date =~ /([0-9]+[0-9]?) (jan|feb|mar|apr|may|jun|jul|aug|sep|oct|nov|dec) 1?9?([8-9]+[0-9]+)/;
                        $Day = $1;
                        $Month = $months{$2};
                        $Year = $3;
                        $NewDate = $Month.'/'.$Day.'/'.$Year;
                        $StdDate = &UnformatDate($NewDate);
                        #print "Day: $Day  Month: $Month  Year: $Year  $NewDate\n";
                        if ($Month < 1) {
                            print "Unable to parse date: $Date\n";
                            <STDIN>;
                        }
                        else {
                            $ThisAttribs{'Created'} = $StdDate;
                        }
                    }
                     
                    # display the subject line as a progress indicator
                    $Counter++;
                    print $Counter.". ".$Subject."\n";
                
                    # assign each of the associative array elements from each message field
                    $ThisAttribs{'Body'} = $Body;
                    $ThisAttribs{'HdrFrom'} = $From;
                    $ThisAttribs{'HdrSubject'} = $Subject;
                    $ThisAttribs{'HdrAll'} = $HdrAll;
                    $ThisAttribs{'List'} = $ListName;
                    $ThisAttribs{'Status'} = 'new';

                    # mark this message as already digested, so that it doesn't get sent in tonight's digests
                    $ThisAttribs{'Digested'} = 'T';
                
                    # create the message
                    my $save_result;
                    $message_id = &lyris::MessageCreate(%ThisAttribs);
            
                    # if the message ID is not more than 0, then the message wasn't saved.  Display an error message.
                    if ($message_id < 1) {
                        print "Error, message was not saved.";
                        #<STDIN>;
                    }

                    # clear the message attributes associative array
                    undef %ThisAttribs;

                }
            }

            $ThisMessage = $ThisLine;
        }
        else {
            # if the "From " line was not found, this is a part of a messages, so add it to the variable holding the current message
            $ThisMessage .= $ThisLine;
        }
    }
    close (ARCHIVE);
}

# removes whitespace at the beginnign and end of a string
sub Trim {
    local $tmp = $_[0];
    $tmp =~ s/[\s]+$//g;
    $tmp =~ s/^[\s]+//g;
    return($tmp);
}

sub UnformatDate {
    my $InDate = $_[0];
    if ($InDate =~ /(.*?)\/(.*?)\/(.*)/) {
        my $tmpYear = "0019".$3;
        my $tmpMonth = "00".$1;
        my $tmpDay = "00".$2;
        my $ReturnDate = substr($tmpYear, length($tmpYear) - 4).substr($tmpMonth, length($tmpMonth) - 2).substr($tmpDay, length($tmpDay) - 2);
        return $ReturnDate;
    }
    return;
}


