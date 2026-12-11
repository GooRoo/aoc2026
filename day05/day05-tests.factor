! SPDX-FileCopyrightText: © 2026, Serhii “GooRoo” Olendarenko
! SPDX-License-Identifier: BlueOak-1.0.0

USING:
    day05
    kernel
    math
    sequences
    sets
    tools.test
;

IN: day05.tests

! ==============================
! Button operation tests
! ==============================

{ 99 }   [ 9 9 append-number ] unit-test
{ 1242 } [ 12 42 append-number ] unit-test
{ 9 }    [ 0 9 append-number ] unit-test
{ 120 }  [ 12 0 append-number ] unit-test
{ 0 }    [ 0 0 append-number ] unit-test

{ 808 } [ 101 1 8 replace-number ] unit-test
{ 8 }   [ 0 0 8 replace-number ] unit-test
{ 331 } [ 12121 12 3 replace-number ] unit-test
{ 123 } [ 123 9 8 replace-number ] unit-test

! ==============================
! Button constructor tests
! ==============================

{ 129 } [
    12 9 append-button call( n -- n )
] unit-test

{ 1353 } [
    123 11 mul-button call( n -- n )
] unit-test

{ 16 } [
    118 7 div-button call( n -- n )
] unit-test

{ 808 } [
    101 1 8 replace-button call( n -- n )
] unit-test

{ 173 } [
    123 oct-button call( n -- n )
] unit-test

{ 255 } [
    123
    oct-button call( n -- n )
    oct-button call( n -- n )
] unit-test

{ 2 } [
    26 bksp-button call( n -- n )
] unit-test

{ 0 } [
    2 bksp-button call( n -- n )
] unit-test

{ 0 } [
    0 bksp-button call( n -- n )
] unit-test

! ==============================
! Parser tests
! ==============================

{ { "9" "*9" "/2" "1->9" "oct" "bksp" } } [
    "[9] [*9] [/2] [1->9] [oct] [bksp]" tokenize
] unit-test

{ { "9" "*9" "/2" } } [
    "[9]\n[*9]\t[/2]" tokenize
] unit-test

{ 1239 } [
    123 "9" parse-button call( n -- n )
] unit-test

{ 1107 } [
    123 "*9" parse-button call( n -- n )
] unit-test

{ 16 } [
    118 "/7" parse-button call( n -- n )
] unit-test

{ 808 } [
    101 "1->8" parse-button call( n -- n )
] unit-test

{ 173 } [
    123 "oct" parse-button call( n -- n )
] unit-test

{ 2 } [
    26 "bksp" parse-button call( n -- n )
] unit-test

{ 6 } [
    "[9] [*9] [/2] [1->9] [oct] [bksp]"
    parse-input length
] unit-test

! ==============================
! Solver tests
! ==============================

{ t } [
    { 2 3 } "[*2] [*3]"
    parse-input step
    { 4 6 9 } set=
] unit-test

{ t } [
    "[9]" parse-input reachable
    { 0 9 99 999 } set=
] unit-test

{ 0 } [
    "[*9]" solve
] unit-test

{ 1107 } [
    "[9]" solve
] unit-test

! ==============================
! Full example
! ==============================

{ t } [
    "[9] [*9] [/2] [1->9] [oct] [bksp]"
    parse-input reachable
    {
        0 1 2 4 5 8 9 11 13 36 40
        49 81 89 99 119 121 143 729 819 891 999
    } set=
] unit-test

{ 4268 } [
    "[9] [*9] [/2] [1->9] [oct] [bksp]"
    solve
] unit-test

! ==============================
! Task 2
! ==============================

{ 8192 } [
    4096 2 mul-button bounded-press
] unit-test

{ 8192 } [
    8192 2 mul-button bounded-press
] unit-test

{ 9999 } [
    999 9 append-button bounded-press
] unit-test

{ 9999 } [
    9999 9 append-button bounded-press
] unit-test

{ 8 } [
    16 2 div-button bounded-press
] unit-test

{ t } [
    { 4096 8192 } "[*2]" parse-input bounded-step
    { 8192 } set=
] unit-test

{ t } [
    { 0 9 }
    { 9 }
    "[9] [*9] [/2] [1->9] [oct] [bksp]" parse-input
    next-frontier
    { 99 81 4 11 } set=
] unit-test

{ t } [
    "[9]" parse-input reachable-all
    { 0 9 99 999 9999 } set=
] unit-test

{ 0 } [
    "[*2]" solve2
] unit-test

{ 35332647 } [
    "[9] [*9] [/2] [1->9] [oct] [bksp]" solve2
] unit-test
