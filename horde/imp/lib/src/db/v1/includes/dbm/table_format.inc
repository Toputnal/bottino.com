/*
  DBM Files written by: Stephan Lagerholm <stephan@unilog.se>
  
  
  Preferences are saved in a global dbm, named $default->db_pref_table. 
  I use /var/imp/imp_pref. ( /var/imp directory writable for 'nobody')    
  
  Addresses are saved in a unique dbm for every user, named
  $default->db_address_table + username;
  I use /var/imp/imp_addr.
  This gives me dbms with names like:
  imp_addrstephan.db
  imp_addrfoo.db
  imp_addrbar.db
  
  The library have been tested on Apache-1.3.6 + php 3.0.7 under FreeBSD
  3.1 using IMP 1.99.1.43. The library needs to be chopped up in functions
  in order to work with the new setup stuff, I leave that to you Chuck!
  
  
  Table structure for dbm version:
  
  Preference Table:  
  key:          value:
  user     ->  [signature, fullname, replyto, language]

  Address Table:
  key:         value:
  address -> [nickname,fullname]
*/
