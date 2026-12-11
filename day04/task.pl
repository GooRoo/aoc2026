% SPDX-FileCopyrightText: © 2026, Serhii “GooRoo” Olendarenko
% SPDX-License-Identifier: BlueOak-1.0.0

:- use_module(library(readutil)).
:- initialization(main, main).

color('?', _) :- !.
color(C, C).

matches([], _, _) :- !.
matches(Cs, [], Pattern) :- !,
	matches(Cs, Pattern, Pattern).
matches([C|Cs], [P|Ps], Pattern) :-
	C = P,
	matches(Cs, Ps, Pattern).

cost(Barcode, P) :-
	string_chars(Barcode, Chars),
	maplist(color, Chars, Colors),
	length(Colors, N),
	between(1, N, P),
	length(Pattern, P),
	matches(Colors, Pattern, Pattern),
	!.

part1(Barcodes, Total) :-
	maplist(cost, Barcodes, Costs),
	sum_list(Costs, Total).

part2(Barcodes, Total) :-
	atomics_to_string(Barcodes, "", Barcode),
	cost(Barcode, Total).

main :-
	read_string(user_input, _, Input),
	split_string(Input, "\n", "\r\n", Lines),
	exclude(=(""), Lines, Barcodes),

	part1(Barcodes, Part1),
	part2(Barcodes, Part2),

	format("Part 1: ~d~n", [Part1]),
	format("Part 2: ~d~n", [Part2]).
