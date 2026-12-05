USING:
    combinators
    command-line
    io.encodings.utf8
    io.files
    kernel
    locals
    math
    math.parser
    namespaces
    prettyprint
    sequences
    sets
    splitting
;

IN: day05

! ==============================
! Button operations
! ==============================

: append-number ( n a -- result )
    [ number>string ] bi@
    append string>number ;

: replace-number ( n a b -- result )
    [ number>string ] tri@
    replace string>number ;

! ==============================
! Button constructors
! ==============================

: append-button ( a -- quot )
    [ append-number ] curry ;

: mul-button ( a -- quot )
    [ * ] curry ;

: div-button ( a -- quot )
    [ /i ] curry ;

: replace-button ( a b -- quot )
    [ replace-number ] 2curry ;

: oct-button ( -- quot )
    [ 8 >base string>number ] ;

: bksp-button ( -- quot )
    [ 10 /i ] ;

! ==============================
! Parsing
! ==============================

: tokenize ( str -- tokens )
    "[] \t\r\n" split harvest ;

: parse-button ( token -- quot )
    {
        { [ dup "oct" = ]
          [ drop oct-button ] }

        { [ dup "bksp" = ]
          [ drop bksp-button ] }

        { [ dup "*" head? ]
          [ rest string>number mul-button ] }

        { [ dup "/" head? ]
          [ rest string>number div-button ] }

        { [ dup "->" subseq-of? ]
          [ "->" split1
            [ string>number ] bi@
            replace-button ] }

        [ string>number append-button ]
    } cond ;

: parse-input ( str -- buttons )
    tokenize [ parse-button ] map ;

! ==============================
! Task 1
! ==============================

: step ( numbers buttons -- results )
    [ call( n -- n ) ] cartesian-map concat members ;

: reachable ( buttons -- numbers )
    [ dup drop ] suffix
    { 0 } swap
    3 [ [ step ] keep ] times
    drop ;

: solve ( str -- result )
    parse-input reachable sum ;

! ==============================
! Task 2
! ==============================

: bounded-press ( n button -- result )
    over [ call( n -- n ) ] dip
    over 9999 >
    [ nip ] [ drop ] if ;

: bounded-step ( numbers buttons -- results )
    [ bounded-press ] cartesian-map concat members ;

: next-frontier ( visited frontier buttons -- new-frontier )
    bounded-step swap diff ;

:: explore ( visited frontier buttons -- numbers )
    frontier empty? [
        visited
    ] [
        visited frontier buttons next-frontier :> next
        visited next union
        next
        buttons
        explore
    ] if ;

:: reachable-all ( buttons -- numbers )
    { 0 } { 0 } buttons explore ;

: solve2 ( str -- result )
    parse-input reachable-all sum ;

: main ( -- )
    command-line get first
    utf8 file-contents
    [ solve . ] [ solve2 . ] bi ;

MAIN: main
