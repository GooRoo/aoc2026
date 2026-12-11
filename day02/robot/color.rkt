;; SPDX-FileCopyrightText: © 2026 Serhii “GooRoo” Olendarenko
;; SPDX-License-Identifier: BlueOak-1.0.0

#lang racket

(require framework racket/gui/base)

(provide robot-lexer)

(for ([entry '((r 211 47 47) (o 230 126 0) (y 181 155 0)
               (g 39 133 60) (b 48 116 200) (v 150 86 181))])
  (define name (format "framework:syntax-color:scheme:robot-~a" (first entry)))
  (color-prefs:register-color-preference
   (string->symbol name) name (apply make-object color% (rest entry))))

(define (robot-lexer in)
  (define-values (_line _col start) (port-next-location in))
  (define c (read-char in))
  (define-values (_end-line _end-col end) (port-next-location in))
  (cond
    [(eof-object? c) (values c 'eof #f #f #f)]
    [else
     (values (string c)
             (cond [(memv c '(#\r #\o #\y #\g #\b #\v))
                    (string->symbol (format "robot-~a" c))]
                   [(char-whitespace? c) 'white-space]
                   [else 'error])
             #f start end)]))
