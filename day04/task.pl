:- use_module(library(readutil)).
:- initialization(main, main).

color('?', _) :-
	!.
color(C, C).

matches([], _, _).
matches([C|Cs], Pattern, I) :-
	length(Pattern, P),
	J is I mod P,
	nth0(J, Pattern, C),
	I1 is I + 1,
	matches(Cs, Pattern, I1).

cost(Barcode, P) :-
	string_chars(Barcode, Chars),
	maplist(color, Chars, Colors),
	length(Colors, N),
	between(1, N, P),
	length(Pattern, P),
	matches(Colors, Pattern, 0),
	!.

main :-
	read_string(user_input, _, Input),
	split_string(Input, "\n", "\r\n", Lines),
	exclude(=(""), Lines, Barcodes),
	maplist(cost, Barcodes, Costs),
	sum_list(Costs, Total),
	writeln(Total).
