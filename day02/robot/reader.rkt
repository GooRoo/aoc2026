#lang racket

(require racket/runtime-path)

(define-runtime-module-path color-module "color.rkt")

(provide read-syntax get-info)

(define (get-info in modpath line col pos)
  (lambda (key default)
    (case key
      [(color-lexer) (dynamic-require color-module 'robot-lexer)]
      [else default])))

(define (read-syntax path port)
  (define program (string-trim (port->string port)))

  (datum->syntax
   #f
   `(module robot-program "robot/expander.rkt"
      ,program)))
