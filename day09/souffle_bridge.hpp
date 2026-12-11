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
