#!/usr/bin/perl

# jcount.cgi simple counter script for Java front end -- Paul Lutus lutusp@arachnoid.com

# version date: Friday, July 25, 1997

print "Content-type:text/plain\n\n";

$filename = "defaultfile";

if ($ENV{'QUERY_STRING'} ne '') {
		$buffer = $ENV{'QUERY_STRING'}; # get the file name from counter.cgi?ownername construct
	@pairs = split(/&/,$buffer);
	foreach $pair (@pairs) {
		($name,$value) = split(/=/,$pair);
		$value =~ tr/+/ /;
		$value =~ s/%([a-fA-F0-9][a-fA-F0-9])/pack("C",hex($1))/eg;
		$FORM{$name} = $value;
	}
	$filename = $FORM{"counter"}; # get the name of the counter file
}

$countpath = "data/$filename";

$lockpath = "$countpath\.lock";

$count = 0;

# this script has been resetting valid counters, so do a better check

$waitcount = 0;

while((!(-e $countpath)) && ($waitcount < 32)) { # while file appears not to exist
	sleep(2);
	$waitcount++;
}

if($waitcount == 32) { # no file (?)
	open(DATA, ">$countpath");
	print DATA "1";
	close DATA;
}

# while lock flag present, wait as long as necessary

while(-e $lockpath) { sleep 1 }

open(LOCK,">$lockpath"); # create null lock file
close LOCK;

# while counter not writable, wait as long as necessary
while(!(-w $countpath)) { sleep 1 }

if(open (DATA,$countpath)) { # if file is accessible and opened
	
	$count = 0; # default value in case of read error
	$count = <DATA>;
	close DATA;

	if($count > 0) { # counters are never zero		
		$count++;	
		open (DATA,">$countpath");
		print DATA "$count\n";
		close DATA;
	}
}

unlink($lockpath);

print "$count\n";
