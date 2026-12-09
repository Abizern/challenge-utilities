;;;; Tests for the higher-order function utilities.

(defpackage :challenge-utilities/test/functions
  (:use :cl :fiveam :challenge-utilities)
  (:import-from :challenge-utilities/test/suite))

(in-package :challenge-utilities/test/functions)

(def-suite functions :in :challenge-utilities)
(in-suite functions)

(test fixpoint-of-a-value-that-is-already-fixed
  (is (equal '(5 0)
             (multiple-value-list (fixpoint (lambda (n) (min n 5)) 5)))))

(test fixpoint-counts-the-steps-that-changed-it
  (is (equal '(10 7)
             (multiple-value-list (fixpoint (lambda (n) (min (1+ n) 10)) 3)))))

(test fixpoint-uses-equal-by-default
  ;; Each call makes a fresh list, so EQL would never see it settle.
  (is (equal '(0 0 0)
             (fixpoint (lambda (list) (mapcar (lambda (n) (max 0 (1- n))) list))
                       '(3 1 2)))))

(test fixpoint-uses-the-test
  ;; Halving 100 gives 50, 25, 12, 6, 3, 1: 3 to 1 is the first change under 3.
  (is (= 3 (fixpoint (lambda (n) (floor n 2)) 100
                     :test (lambda (a b) (< (- a b) 3))))))

(test fixpoint-of-a-grid
  ;; A cell becomes # if it or the cell to its left is #.
  (multiple-value-bind (grid steps)
      (fixpoint (lambda (grid)
                  (map-neighbourhoods
                   (lambda (n)
                     (if (or (eql #\# (neighbourhood-value n))
                             (eql #\# (neighbourhood-left n)))
                         #\# #\.))
                   grid))
                (lines-to-grid '("#.." "..." "..#"))
                :test #'grid=)
    (is (grid= (lines-to-grid '("###" "..." "..#")) grid))
    (is (= 2 steps))))

(test fixpoint-settling-at-max-steps-counts-the-steps
  (is (equal '(10 7)
             (multiple-value-list
              (fixpoint (lambda (n) (min (1+ n) 10)) 3 :max-steps 7)))))

(test fixpoint-stops-at-max-steps
  (is (equal '(9 nil)
             (multiple-value-list
              (fixpoint (lambda (n) (min (1+ n) 10)) 3 :max-steps 6))))
  (is (equal '(5 nil)
             (multiple-value-list (fixpoint #'1+ 0 :max-steps 5)))))

(test fixpoint-stops-by-default
  (is (equal '(1000000 nil)
             (multiple-value-list (fixpoint #'1+ 0)))))

(test fixpoint-without-a-limit
  (is (equal '(10 7)
             (multiple-value-list
              (fixpoint (lambda (n) (min (1+ n) 10)) 3 :max-steps nil)))))
