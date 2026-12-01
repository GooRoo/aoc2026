#!/usr/bin/env nu
# SPDX-FileCopyrightText: © Serhii “GooRoo” Olendarenko
# SPDX-License-Identifier: BlueOak-1.0.0

def for-task [ task: int ] {
	if ($task == 1) {
		last 3 
	} else {
		first 3
	}
}

def main [
	task: int@[1,2]
	--file: string = "day01/data/task.example"
] {
	open $file | lines | into int 
	| group-by --to-table 
	| update items {|row| $row.items | length} 
	| rename id count
	| sort-by count 
	| for-task $task
	| get id
	| reduce --fold 1 {|it, acc| $it * $acc}
}
