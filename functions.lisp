;;;; Higher-order functions: utilities that work with other functions.

(uiop:define-package :challenge-utilities/functions
  (:use :cl)
  (:export #:fixpoint))

(in-package :challenge-utilities/functions)

(defun fixpoint (function value &key (test #'equal) (max-steps 1000000))
  "Call FUNCTION on VALUE, then on each result in turn, until a result satisfies
TEST with the value it was made from, and return that value. The second value
is the number of calls that changed it, so a VALUE that is already a fixed
point returns 0. TEST defaults to EQUAL; pass #'GRID= for grids.

If the value has changed MAX-STEPS times and the next call still changes it,
stop and return the value as it is, with NIL as the second value. MAX-STEPS NIL
means no limit, so it loops forever if FUNCTION never settles."
  (loop with steps = 0
        for next = (funcall function value)
        when (funcall test value next)
          return (values value steps)
        when (eql steps max-steps)
          return (values value nil)
        do (setf value next)
           (incf steps)))
