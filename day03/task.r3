REBOL []

grid: read/lines %data/task.data

height: length? grid
width: length? first grid
total: 0

repeat y height [
    repeat x width [
        if grid/:y/:x = #"#" [
            repeat d (min (width - x) (height - y)) [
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

print total
