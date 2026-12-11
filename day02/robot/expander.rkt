;; SPDX-FileCopyrightText: © 2026 Serhii “GooRoo” Olendarenko
;; SPDX-License-Identifier: BlueOak-1.0.0

#lang racket

(require "solve.rkt")

(provide
 #%datum
 (rename-out [robot-module-begin #%module-begin]))

(define-syntax-rule (robot-module-begin program)
  (#%module-begin
   (printf "Part 1: ~a\n" (part1 program))
   (printf "Part 2: ~a\n" (part2 program))))
