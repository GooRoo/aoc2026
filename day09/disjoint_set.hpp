// SPDX-FileCopyrightText: © 2026, Serhii “GooRoo” Olendarenko
// SPDX-License-Identifier: BlueOak-1.0.0

#pragma once

#include <cstddef>
#include <numeric>
#include <utility>
#include <vector>

class DisjointSet {
	std::vector<std::size_t> _parent;
	std::vector<std::size_t> _size;

public:
	explicit DisjointSet(std::size_t n)
		: _parent(n), _size(n, 1)
	{
		std::iota(_parent.begin(), _parent.end(), 0);
	}

	std::size_t find(std::size_t x) {
		if (_parent[x] != x)
			_parent[x] = find(_parent[x]);

		return _parent[x];
	}

	void unite(std::size_t a, std::size_t b) {
		a = find(a);
		b = find(b);

		if (a == b)
			return;

		if (_size[a] < _size[b])
			std::swap(a, b);

		_parent[b] = a;
		_size[a] += _size[b];
	}

	std::size_t component_size(std::size_t x) {
		return _size[find(x)];
	}
};
