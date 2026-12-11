;; SPDX-FileCopyrightText: © 2026 Serhii “GooRoo” Olendarenko
;; SPDX-License-Identifier: BlueOak-1.0.0

#lang racket

(provide part1 part2)

(define colors
  (for/hash ([c (in-string "roygbv")]
             [i (in-naturals)])
    (values c i)))

(define (distance from to)
  (add1 (modulo (sub1 (- to from)) 6)))

(define (solve program)
  (for/fold ([prev 0]
             [total 0]
             #:result total)
            ([c (in-string program)])
    (define next (hash-ref colors c))
    (values next
            (+ total (distance prev next)))))

(define (rearrange program)
  (list->string
   (for*/list ([color (in-string "rvbgyo")]
               [c (in-string program)]
               #:when (char=? c color))
     c)))

(define (part1 program)
  (solve program))

(define (part2 program)
  (solve (rearrange program)))
