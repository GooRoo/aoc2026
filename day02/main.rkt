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

(solve (string-trim (file->string "data/task.data")))

(module+ test
  (require rackunit)

  (check-equal? (solve "obbvb") 16)
  (check-equal? (solve "roygbv") 11)
  (check-equal? (solve "vbgyor") 30)
  (check-equal? (solve "vvvvvv") 35)
  (check-equal? (solve "") 0))

