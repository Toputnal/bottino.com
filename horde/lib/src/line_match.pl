#!/usr/bin/perl

%NEW_LIB;
open( NEW_LIB, 'horde.lib' );
while( <NEW_LIB> ) {
   $NEW_LIB{ $_ } = 0;
}
close( NEW_LIB );
open( OLD_LIB, 'horde.lib.old' );
while( <OLD_LIB> ) {
   $OLD_LIB{ $_ } = 0;
}
close( OLD_LIB );

foreach $line ( keys %OLD_LIB ) {
   if ( $NEW_LIB{ $line } == 0 ) {
      $NEW_LIB{ $line } = 1;
   }
}
foreach $line ( keys %NEW_LIB ) {
   if ( $OLD_LIB{ $line } == 0 ) {
      $OLD_LIB{ $line } = 1;
   }
}

print "MISSING LINES FROM OLD LIB : \n";
$line_cnt = 0;
foreach $line ( keys %OLD_LIB ) {
   $line_cnt++;
   if ( $OLD_LIB{ $line } == 0 ) {
      print $line_cnt . ": " . $line;
   }
}

print "MISSING LINES FROM NEW LIB : \n";
$line_cnt = 0;
foreach $line ( keys %NEW_LIB ) {
   $line_cnt++;
   if ( $NEW_LIB{ $line } == 0 ) {
      print $line_cnt . ": " . $line;
   }
}
 
