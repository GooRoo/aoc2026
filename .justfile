# SPDX-FileCopyrightText: © Serhii “GooRoo” Olendarenko
# SPDX-License-Identifier: BlueOak-1.0.0

@default:
	just --choose

day1:
	@nu day01/task.nu 1 
	@nu day01/task.nu 2

day2:
	racket day02/task.rkt

day3:
	r3 day03/task.r3

day4:
	swipl day04/task.pl < day04/data/task.data

day5:
	factor -roots="." -run=day05 day05/data/task.example

test-day5:
	factor -roots="." -run=tools.test day05

day6:
	jank run day06/task.jank
