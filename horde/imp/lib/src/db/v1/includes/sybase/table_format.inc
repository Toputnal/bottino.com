/* Table Structure for Sybase version:
 
 Preferences Table:
 field:     type:        description:
 username   varchar(255) not null    joe@imap.doe.com format username
 sig        text null                signature
 fullname   varchar(255) null        'Joe Doe' 
 replyto    varchar(255) null        joe@doe.com format
 lang       varchar(30)  null        users's preferred language (en, es, ...)
 (possibly more to be added later)
 
 Address Table:
 field:     type:      description:
 username   varchar(255) not null      joe@doe.com identifier of who this entry belongs to
 address    varchar(255) null      address@mail.server.com - the actual address
 nickname   varchar(255) null      any entered nickname - ie "bonnie".
 fullname   varchar(255) null      full name - "My Bonnie".
 */
