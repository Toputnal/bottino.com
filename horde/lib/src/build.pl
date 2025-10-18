#!/usr/bin/perl -w

# Simplified module build script

sub print_usage {
   print <<"USAGE"

buildlib.pl : Horde Library build program.

   This program builds a Horde library.

   It can take as arguments the location of a file with more directives:
      ./build.pl --with-config=./build.opts

   Another example would be :
      ./build.pl --with-config=/etc/horde/imp/build.opts

   There are currently no useful config options for the Horde libraries

USAGE
}

# Default file containing all the options
$Options_File = "build.opts";

# Final resting place of the module's libraries
$Horde_Library_File = "../horde.lib";
$Horde_Mime_File = "../mime.lib";

# Parse command-line arguments
foreach $Argument (@ARGV) {

    # Check to see if they tell us a new config file location
    if($Argument =~ /--with-config=(.*)/) {
	$Options_File = $1;
    # We have no idea what this is
    } else {
	&print_usage;
	exit;
    }
}

# If it exists, Open the options file and set all of the options into a hash
if(-e $Options_File) {
    open(OPTIONS, $Options_File) ||
	die "Couldn't open specified options file $Options_File: $!\n )";
    
    while(<OPTIONS>) {
	chomp();
	#($Option_Name, $Option_Value) = split('=', $_);
	#$Options{$Option_Name} = $Option_Value;
	#print "Set $Option_Name equal to $Option_Value\n";  # debugging
    }
    close(OPTIONS);
} else {
    open(OPTIONS, $Options_File) ||
	warn "Ignoring missing options file $Options_File: $!\n";
}


# Construct the basic list of files to include for the main Horde library
@Horde_Library_Files = (
			'includes/HordeCopyright.inc',
			'defines/GlobalDefines.def',
                        'defines/HordeActions.def',
			'defines/HordeLibVersion.def',
			'objects/HordeConfigForm.object',
			'objects/HordeCookies.object',
			'objects/HordeDefaults.object',
			'objects/HordeHelp.object',
			'objects/HordeLocaleLang.object',
			'objects/Html/HtmlBold.object',
			'objects/Html/HtmlDocument.object',
			'objects/Html/HtmlFont.object',
			'objects/Html/HtmlTable.object',
			'objects/Html/HtmlTableCell.object',
			'objects/Html/HtmlTableRow.object',
			'objects/WebClient.object',
			'functions/set_env_in_string.func',
			'functions/mailfrom.func',
			'functions/caching_headers.func',
			'functions/select_lang.func',
			'functions/valid_lang.func',
                        'functions/textwrap.func',
                        'functions/wrap_message.func',
                        'functions/include_lynx_menu.func',
                        'functions/mytrim.func',
                        'functions/status.func',
			'initialization/InitHordeDefaults.init',
                        'initialization/InitHelp.init'
			);

# Construct the basic list of files to include for the Horde Mime library
@Horde_Mime_Files = (
                        'includes/HordeCopyright.inc',
                        'objects/mime_part.object',
                        'objects/mime_message.object',
                        );

# Build the library
print "Building HORDE libraries...";
build_lib($Horde_Library_File, @Horde_Library_Files);
build_lib($Horde_Mime_File, @Horde_Mime_Files);
print "...done.\n";

# Helper functions
sub build_lib {

    # Get the library name and the array of files to build from the argument list
    local($Library_Name, @Library_Files) = @_;

    # Open the library file up or die trying
    open( LIBRARY, "> $Library_Name" )
   	|| die "Can\'t open $Library_Name for writing: $!\n";

    # Start the file with the requisite PHP magic
    print LIBRARY "<?php\n\n";

    # Put all of the files into the library
    foreach $Library_File (@Library_Files) {
	#print "I should be adding: $Library_File\n"; # debugging
	add_file(LIBRARY, $Library_File);
    }

    # Close the file with the requisite PHP magic
    print LIBRARY "?>\n";
    close( LIBRARY );
}

sub add_file {
   local(*OUT_FH, $Filename) = @_;
   #print "\tAdding file : $Filename\n"; #debugging

   # Open the library section with a comment on the upcoming source file
   print OUT_FH "/*\nSource File - $Filename\n*/\n";

   # Open the source file and dump the contents into the library
   open( IN_FH, $Filename ) || die "Unable to open $Filename: $!\n";
   while( <IN_FH> ) { print OUT_FH $_; }
   close( IN_FH );   

   # Close the library section with a comment
   print OUT_FH "/*  EOF - $Filename  */\n";
}


