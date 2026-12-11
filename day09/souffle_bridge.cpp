// SPDX-FileCopyrightText: © 2026, Serhii “GooRoo” Olendarenko
// SPDX-License-Identifier: BlueOak-1.0.0

#include "souffle_bridge.hpp"

#include <array>
#include <memory>
#include <set>
#include <stdexcept>
#include <utility>

#include <souffle/SouffleInterface.h>

#include "disjoint_set.hpp"

using souffle::RamSigned;

using Edge = std::array<RamSigned, 4>;
using Edges = std::set<Edge>;

Edges read_edges(souffle::SouffleProgram& program, const char* relation);
Edges find_forbidden(const Board& board, const Edges& connected, const Edges& blocked);

RepairResult repair(const Board& board, bool full) {
	using namespace souffle;

	Edges forbidden;

	while (true) {
		std::unique_ptr<SouffleProgram> program(
			ProgramFactory::newInstance("board")
		);

		if (!program)
			throw std::runtime_error("Cannot instantiate board");

		auto* tile = program->getRelation("tile");

		for (std::size_t y = 0; y < board.size(); ++y) {
			for (std::size_t x = 0; x < board[y].size(); ++x) {
				tile->insert(tuple(tile)
					<< RamSigned(x)
					<< RamSigned(y)
					<< std::string(1, board[y][x]));
			}
		}

		auto* relation = program->getRelation("forbidden");

		for (const auto& [x, y, dx, dy] : forbidden) {
			relation->insert(tuple(relation)
				<< x << y << dx << dy);
		}

		program->run();

		if (full) {
			const auto connected = read_edges(*program, "connected");
			const auto blocked = read_edges(*program, "blocked");

			const auto next = find_forbidden(
				board, connected, blocked
			);

			if (!next.empty()) {
				forbidden.insert(next.begin(), next.end());
				continue;
			}
		}

		Board repaired = board;

		for (auto& t : *program->getRelation("repaired")) {
			RamSigned x, y;
			std::string shape;

			t >> x >> y >> shape;
			repaired[y][x] = shape.front();
		}

		RamSigned cost = 0;

		for (auto& t : *program->getRelation("total_cost"))
			t >> cost;

		return {std::move(repaired), cost};
	}
}

Edges read_edges(souffle::SouffleProgram& program, const char* relation) {
	Edges edges;

	for (auto& t : *program.getRelation(relation)) {
		Edge e;
		t >> e[0] >> e[1] >> e[2] >> e[3];
		edges.insert(e);
	}

	return edges;
}

Edges find_forbidden(const Board& board, const Edges& connected, const Edges& blocked) {
	const auto width = static_cast<RamSigned>(board.front().size());
	const auto height = static_cast<RamSigned>(board.size());

	const auto id = [width](auto x, auto y) {
		return y * width + x;
	};

	DisjointSet dsu{width * height};

	std::size_t trace_count = 0;

	for (const auto& row : board)
		for (char c : row)
			if (c != '#')
				++trace_count;

	for (const auto& [x, y, dx, dy] : connected)
		dsu.unite(id(x, y), id(x + dx, y + dy));

	Edges forbidden;

	constexpr RamSigned directions[][2] = {
		{1, 0}, {0, 1}
	};

	for (RamSigned y = 0; y < height; ++y) {
		for (RamSigned x = 0; x < width; ++x) {
			if (board[y][x] == '#')
				continue;

			for (const auto& [dx, dy] : directions) {
				const auto nx = x + dx;
				const auto ny = y + dy;

				if (nx >= width || ny >= height)
					continue;

				if (board[ny][nx] == '#')
					continue;

				const Edge edge{x, y, dx, dy};

				if (connected.count(edge) || blocked.count(edge))
					continue;

				const auto a = id(x, y);
				const auto b = id(nx, ny);

				if (dsu.find(a) == dsu.find(b)
					&& dsu.component_size(a) < trace_count) {
					forbidden.insert(edge);
				}
			}
		}
	}

	return forbidden;
}
