;;;; Utilities for working with numbers.

(uiop:define-package :challenge-utilities/numbers
  (:use :cl)
  (:export #:composite-p
           #:triangle))

(in-package :challenge-utilities/numbers)

;; Public interface

(declaim (ftype (function (fixnum) boolean) composite-p))
(defun composite-p (n)
  "Return T if N is a composite number: a whole number greater than 1 with a
divisor other than 1 and itself. 0, 1 and the primes are not composite."
  (and (> n 1)
       (loop for i from 2 to (isqrt n)
             thereis (zerop (mod n i)))))

(declaim (ftype (function (fixnum) fixnum) triangle)
         (inline triangle))
(defun triangle (n)
  "Return the sum of all numbers from 1 to N using the triangular
number formula.
N and the result are declared fixnums, so N can be at most 3037000499
on 64-bit SBCL; above that the result is too big for a fixnum and a
TYPE-ERROR is signalled."
  (ash (* n (1+ n)) -1))
