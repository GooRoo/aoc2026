// SPDX-FileCopyrightText: © 2026, Serhii “GooRoo” Olendarenko
// SPDX-License-Identifier: BlueOak-1.0.0

use Heap;
use IO;
use List;
use Map;
use Sort;

const directions = [
	(-1, 0), (1, 0),
	(0, -1), (0, 1)
];

// Input
proc readRegions() {
	var regions: list(list(string));
	var region: list(string);
	var line: string;

	while stdin.readLine(line, stripNewline=true) {
		if line.isEmpty() {
			if !region.isEmpty() {
				regions.pushBack(region);
				region.clear();
			}
		} else {
			region.pushBack(line);
		}
	}

	if !region.isEmpty() then
		regions.pushBack(region);

	return regions;
}

proc makeGrid(const ref region: list(string)) {
	const D = {0..<region.size, 0..<region[0].size};
	var grid: [D] string;

	for r in D.dim(0) {
		if region[r].size != D.dim(1).size then
			halt("Non-rectangular region");

		for (c, tile) in zip(D.dim(1), region[r]) do
			grid[r, c] = tile;
	}

	return grid;
}

proc findTiles(const ref grid: [?D] string, tile: string) {
	var positions: list(2*int);

	for pos in D do
		if grid[pos] == tile then
			positions.pushBack(pos);

	return positions;
}

// Multi-source BFS from all shelters. Each robot has its own
// isolated component with exactly one reachable shelter.
proc shelterDistances(const ref grid: [?D] string) {
	var dist: [D] int = -1;
	var queue = findTiles(grid, "S");
	var head = 0;

	for pos in queue do
		dist[pos] = 0;

	while head < queue.size {
		const pos = queue[head];
		head += 1;

		for (dr, dc) in directions {
			const next = (pos[0] + dr, pos[1] + dc);

			if !D.contains(next) then continue;
			if grid[next] == "#" then continue;
			if dist[next] != -1 then continue;

			dist[next] = dist[pos] + 1;
			queue.pushBack(next);
		}
	}

	return dist;
}

// Part One
proc solve(const ref region: list(string)): int {
	const grid = makeGrid(region);
	const robots = findTiles(grid, "@");
	const distances = shelterDistances(grid);

	return + reduce [pos in robots] distances[pos];
}

// Part Two
proc broadcast(
	const ref grid: [?D] string,
	const ref positions: list(2*int),
	direction: 2*int
) {
	var result: list(2*int);

	for pos in positions {
		const next = (
			pos[0] + direction[0],
			pos[1] + direction[1]
		);

		if D.contains(next) && grid[next] != "#" then
			result.pushBack(next);
		else
			result.pushBack(pos);
	}

	return result;
}

proc stateKey(const ref positions: list(2*int)): string {
	var key = "";

	for (r, c) in positions do
		key += r:string + "," + c:string + ";";

	return key;
}

proc heuristic(
	const ref distances: [?D] int,
	const ref positions: list(2*int)
): int {
	return max reduce [pos in positions] distances[pos];
}

record searchNode {
	var g: int;
	var h: int;
	var positions: list(2*int);
}

record searchComparator : keyComparator {
	proc key(node: searchNode) {
		// Heap is a max-heap; prefer smaller f and then larger g.
		return (-(node.g + node.h), node.g);
	}
}

proc solve2(const ref region: list(string)): int {
	const grid = makeGrid(region);
	const robots = findTiles(grid, "@");
	const distances = shelterDistances(grid);

	for pos in robots do
		if distances[pos] < 0 then
			halt("Robot cannot reach a shelter");

	var queue = new heap(
		searchNode,
		comparator = new searchComparator()
	);
	var best: map(string, int);

	queue.push(new searchNode(0, heuristic(distances, robots), robots));
	best.addOrReplace(stateKey(robots), 0);

	while !queue.isEmpty() {
		const node = queue.pop();
		const key = stateKey(node.positions);

		if node.g > best.get(key, max(int)) then continue;
		if node.h == 0 then return node.g;

		for direction in directions {
			const next = broadcast(grid, node.positions, direction);
			const nextKey = stateKey(next);
			const g = node.g + 1;

			if g >= best.get(nextKey, max(int)) then continue;

			best.addOrReplace(nextKey, g);
			queue.push(new searchNode(g, heuristic(distances, next), next));
		}
	}

	halt("No broadcast solution found");
	return -1;
}

proc main() {
	const regions = readRegions();
	var part1 = 1;
	var part2 = 1;

	coforall region in regions
		with (* reduce part1, * reduce part2) {
		part1 *= solve(region);
		part2 *= solve2(region);
	}

	writeln("Part One: ", part1);
	writeln("Part Two: ", part2);
}
