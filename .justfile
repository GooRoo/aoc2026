# SPDX-FileCopyrightText: © 2026, Serhii “GooRoo” Olendarenko
# SPDX-License-Identifier: BlueOak-1.0.0

@default:
	just --choose

reuse:
	reuse lint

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

day7 ext="example":
	runghc day07/task.hs day07/data/task.{{ext}}

day8 ext="example":
	picat day08/task.pi day08/data/task.{{ext}}

[working-directory: 'day09']
day9 ext="example":
	xmake run day09 data/task.{{ext}}

build-day10:
	chpl --fast day10/task.chpl -o day10/task

run-day10 ext="example":
	./day10/task < day10/data/task.{{ext}}

day10 ext="example": build-day10 (run-day10 ext)

day11 ext="example":
	lean --run day11/task.lean day11/data/task.{{ext}}

day12 ext="example":
    docker run --rm --platform linux/amd64 \
        -v "../recoil:/compiler" \
        -v "{{justfile_directory()}}:/work" \
        -w /compiler \
        --entrypoint r3 recoil \
        -s recoil.r3 /work/day12/task.rcl -- /work/day12/data/task.{{ext}}
