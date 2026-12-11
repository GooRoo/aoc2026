;; SPDX-FileCopyrightText: © 2026 Serhii “GooRoo” Olendarenko
;; SPDX-License-Identifier: BlueOak-1.0.0

; Simple solution without a separate language

#lang racket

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

(module+ main
  (define input (string-trim (file->string "data/task.data")))

  (printf "Part 1: ~a\n" (part1 input))
  (printf "Part 2: ~a\n" (part2 input)))

(module+ test
  (require rackunit
           rackunit/text-ui)

  (run-tests
   (test-suite
    "Day 2"

    (test-suite
     "Part 1"
     (check-equal? (part1 "obbvb") 16)
     (check-equal? (part1 "roygbv") 11)
     (check-equal? (part1 "vbgyor") 30)
     (check-equal? (part1 "vvvvvv") 35))

    (test-suite
     "Part 2"
     (check-equal? (part2 "rybryb") 32)
     (check-equal? (part2 "vrvbvg") 33)
     (check-equal? (part2 "groovyyoyo") 55)
     (check-equal? (part2 "roygbvroygbvroygbv") 103)))))
