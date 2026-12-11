// SPDX-FileCopyrightText: © 2026, Serhii “GooRoo” Olendarenko
// SPDX-License-Identifier: BlueOak-1.0.0

#pragma once

#include <cstdint>
#include <string>
#include <vector>

using Board = std::vector<std::string>;

struct RepairResult {
	Board board;
	std::int64_t cost;
};

RepairResult repair(const Board& board, bool full = false);
