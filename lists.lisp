;;;; Utilities for operating on lists.

(uiop:define-package :challenge-utilities/lists
  (:use :cl)
  (:export #:digits
           #:digits-to-number
           #:frequencies
           #:frequency-alist
           #:flip
           #:grid-symmetries
           #:last1
           #:multi-intersection
           #:ncycle
           #:number-to-digits
           #:rotate-right
           #:transpose))

(in-package :challenge-utilities/lists)

;; Public interface

(defun transpose (lists)
  "Return the transpose of LISTS, a list of rows, as a list of columns.
For example, ((1 2 3) (4 5 6)) gives ((1 4) (2 5) (3 6)). Rows of different
lengths are truncated to the shortest. Returns NIL when LISTS is empty."
  (when lists
    (apply #'mapcar #'list lists)))

(defun flip (lists)
  "Return the result of flipping LISTS around the vertical axis.
For example, ((1 2) (3 4)) gives ((2 1) (4 3)). Most useful when
rows are of the same lengths. Returns NIL when LISTS is empty."
  (when lists
    (mapcar #'reverse lists)))

(defun rotate-right (lists)
  "Return LISTS, a list of rows, rotated a quarter turn clockwise.
For example, ((1 2) (3 4)) gives ((3 1) (4 2)), and the rows of
((1 2 3) (4 5 6)) become the columns of ((4 1) (5 2) (6 3)). Returns NIL
when LISTS is empty."
  (when lists
    (flip (transpose lists))))

(defun grid-symmetries (lists)
  "Return a list of the eight symmetries of LISTS, a list of rows: its four
rotations, starting with LISTS itself, then the four rotations of its flip.
A grid that is already symmetric gives some of the same grids more than once.
Returns NIL when LISTS is empty."
  (when lists
    (loop for grid in (list lists (flip lists))
          nconc (loop repeat 4
                      for rotated = grid then (rotate-right rotated)
                      collect rotated))))

(defun digits (string)
  "Return a list of the digits in STRING.
Characters that are not digits are transformed into NIL."
  (map 'list #'digit-char-p string))

(defun digits-to-number (lst)
  "Return a decimal number by combining the digits in LST"
  (reduce (lambda (acc n) (+ (* 10 acc) n))
          lst
          :initial-value 0))

(defun number-to-digits (n)
  "Return a list of the decimal digits of N, a non-negative integer, most
significant first. 0 gives (0). Signals a TYPE-ERROR for anything else."
  (check-type n (integer 0))
  (let ((digits '()))
    (loop
      (multiple-value-bind (quotient digit) (floor n 10)
        (push digit digits)
        (setf n quotient))
      (when (zerop n)
        (return digits)))))

(defun ncycle (list)
  "Make LIST circular by pointing its last cons back to its first, and return
it. LIST is modified."
  (when list
    (setf (cdr (last list)) list)
    list))

(declaim (inline last1))
(defun last1 (lst)
  "Return the last element in LST. Unlike the built-in
LAST function which returns a cons, this just returns the object."
  (car (last lst)))

(defun multi-intersection (lists &key (test #'eql))
  "Return a list of the items that appear in every list in LISTS, compared
with TEST, which defaults to EQL. The order of the result is unspecified. A
single list is returned as it is. Returns NIL when LISTS is empty."
  (when lists
    (reduce (lambda (l1 l2) (intersection l1 l2 :test test))
            lists)))

(defun frequencies (list &key (test #'eql))
  "Return a hash table mapping each distinct item in LIST to the number of
times it occurs. TEST is the hash table test, one of EQ, EQL, EQUAL or EQUALP,
and defaults to EQL."
  (let ((counts (make-hash-table :test test)))
    (dolist (item list counts)
      (incf (gethash item counts 0)))))

(defun frequency-alist (list &key (test #'eql))
  "Return an alist of (item . count) for each distinct item in LIST, in no
particular order. TEST is as for FREQUENCIES."
  (loop for k being the hash-keys of (frequencies list :test test)
          using (hash-value v)
        collect (cons k v)))
