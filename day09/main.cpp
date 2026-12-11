// SPDX-FileCopyrightText: © 2026, Serhii “GooRoo” Olendarenko
// SPDX-License-Identifier: BlueOak-1.0.0

#include "souffle_bridge.hpp"

#include <cstdio>
#include <fstream>
#include <print>
#include <string_view>
#include <utility>

constexpr std::string_view glyph(char c) {
	switch (c) {
		case '|': return "│";
		case '-': return "─";
		case 'F': return "┌";
		case '7': return "┐";
		case 'L': return "└";
		case 'J': return "┘";
		case '#': return "█";
		case '.': return "·";
		default:  return "?";
	}
}

void print_board(const Board& board) {
	for (const auto& row : board) {
		std::string line;

		for (char c : row)
			line += glyph(c);

		std::println("{}", line);
	}
}

int main(int argc, char** argv) {
	if (argc != 2) {
		std::println(stderr, "Usage: {} <file>", argv[0]);
		return 1;
	}

	std::ifstream file(argv[1]);

	if (!file) {
		std::println(stderr, "Cannot open: {}", argv[1]);
		return 1;
	}

	Board board;

	for (std::string line; std::getline(file, line);)
		board.push_back(std::move(line));

	const auto [part1, cost1] = repair(board);
	print_board(part1);
	std::println("Part One: {}\n", cost1);

	const auto [part2, cost2] = repair(board, true);
	print_board(part2);
	std::println("Part Two: {}", cost2);
}
 