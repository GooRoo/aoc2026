REBOL [
	Title: "Advent of Code 2026: Day 3"
    Author: "Serhii Olendarenko"
    Date: 2026-12-03
    SPDX-License-Identifier: "BlueOak-1.0.0"
    SPDX-FileCopyrightText: "© 2026 Serhii “GooRoo” Olendarenko"
]

part1: func [
	grid 
	/local w h total x y d x2 y2
] [
    w: length? first grid
    h: length? grid
    total: 0

    repeat y h [
        repeat x w [
            if grid/:y/:x = #"#" [
                repeat d (min (w - x) (h - y)) [
                    x2: x + d
                    y2: y + d

                    if all [
                        grid/:y/:x2 = #"#"
                        grid/:y2/:x = #"#"
                        grid/:y2/:x2 = #"#"
                    ][
                        total: total + 1
                    ]
                ]
            ]
        ]
    ]

    total
]

part2: func [
    grid
    /local w h total x y dx dy i max-dy bx by cx cy ex ey
][
    w: length? first grid
    h: length? grid
    total: 0

    repeat y h [
        repeat x w [
            if grid/:y/:x = #"#" [
                repeat dx (min (w - x) (h - y)) [
                    max-dy: min (x - 1) (h - y - dx)

                    repeat i (max-dy + 1) [
                        dy: i - 1

                        bx: x + dx
                        by: y + dy

                        cx: x - dy
                        cy: y + dx

                        ex: bx - dy
                        ey: by + dx

                        if all [
                            grid/:by/:bx = #"#"
                            grid/:cy/:cx = #"#"
                            grid/:ey/:ex = #"#"
                        ][
                            total: total + 1
                        ]
                    ]
                ]
            ]
        ]
    ]

    total
]

grid: read/lines %data/task.data

print ["Part 1:" part1 grid]
print ["Part 2:" part2 grid]
