;;;; Tests for Lists utilities.

(defpackage :challenge-utilities/test/lists
  (:use :cl :fiveam :challenge-utilities)
  (:import-from :challenge-utilities/test/suite))

(in-package :challenge-utilities/test/lists)

(def-suite lists :in :challenge-utilities)
(in-suite lists)

;; transpose tests

(test transpose-a-null-list
  (is (null (transpose nil))))

(test transpose-a-single-list
  (is (equal '((1) (2) (3)) (transpose '((1 2 3))))))

(test transpose-a-square-list
  (is (equal '((1 3) (2 4)) (transpose '((1 2) (3 4))))))

(test transpose-a-rectangular-list
  (is (equal '((1 4) (2 5) (3 6)) (transpose '((1 2 3) (4 5 6))))))

;; flip tests

(test flip-a-null-list
  (is (null (flip nil))))

(test flip-a-square-list
  (is (equal '((2 1) (4 3)) (flip '((1 2) (3 4))))))

(test flip-a-rectangular-list
  (is (equal '((3 2 1) (6 5 4)) (flip '((1 2 3) (4 5 6))))))

(test flip-twice-is-unchanged
  (let ((lists '((1 2 3) (4 5 6))))
    (is (equal lists (flip (flip lists))))))

;; rotate-right tests

(test rotate-right-a-null-list
  (is (null (rotate-right nil))))

(test rotate-right-a-square-list
  (is (equal '((3 1) (4 2)) (rotate-right '((1 2) (3 4))))))

(test rotate-right-a-rectangular-list
  (is (equal '((4 1) (5 2) (6 3)) (rotate-right '((1 2 3) (4 5 6))))))

(test rotate-right-four-times-is-unchanged
  (let ((lists '((1 2 3) (4 5 6) (7 8 9))))
    (is (equal lists (rotate-right (rotate-right (rotate-right (rotate-right lists))))))))

;; grid-symmetries tests

(test grid-symmetries-of-a-null-list
  (is (null (grid-symmetries nil))))

(test grid-symmetries-of-a-square-list
  (is (equal '(((1 2) (3 4)) ((3 1) (4 2)) ((4 3) (2 1)) ((2 4) (1 3))
               ((2 1) (4 3)) ((4 2) (3 1)) ((3 4) (1 2)) ((1 3) (2 4)))
             (grid-symmetries '((1 2) (3 4))))))

(test grid-symmetries-of-an-asymmetric-list-are-all-different
  (let ((symmetries (grid-symmetries '((1 2 3) (4 5 6) (7 8 9)))))
    (is (= 8 (length symmetries)))
    (is (= 8 (length (remove-duplicates symmetries :test #'equal))))))

(test grid-symmetries-of-a-symmetric-list-keeps-duplicates
  (let ((symmetries (grid-symmetries '((1 1) (1 1)))))
    (is (= 8 (length symmetries)))
    (is (= 1 (length (remove-duplicates symmetries :test #'equal))))))

;; digits tests

(test empty-string-to-digits
  (is (null (digits ""))))

(test string-to-digits
  (is (equal '(1 2 3) (digits "123"))))

(test string-without-digits
  (is (equal '(nil nil nil) (digits "abc"))))

(test string-with-some-digits-to-digits
  (is (equal '(1 nil 2) (digits "1a2"))))

;; ncycle tests

(test ncycle-empty-list
  (is (null (ncycle nil))))

(test ncycle-continues-to-return-values
  (is (equal '(1 2 3 1 2 3)
             (loop for i below 6
                   for x in (ncycle (list 1 2 3))
                   collect x))))

(test ncycle-is-destructive
  (let* ((list (list 1 2 3))
         (cycle (ncycle list)))
    (is-true (eq list cycle))
    (is-true (eq cycle (nthcdr 3 cycle)))))

(test ncycle-unit-list
  (let ((c (ncycle (list 1))))
    (is-true (eq c (cdr c)))))

(test last1
  (is (equal 3 (last1 (list 1 2 3))))
  (is (equal 'a (last1 (list 'a))))
  (is (null (last1 nil))))

(test digits-to-number
  (is (equal 10 (digits-to-number (list 1 0))))
  (is (equal 0 (digits-to-number nil)))
  (is (equal 23 (digits-to-number (list 0 2 3))))
  (signals type-error (digits-to-number (digits "1a2")))
  (signals type-error (digits-to-number (list #\a #\b))))

(test number-to-digits
  (is (equal '(1 2 3) (number-to-digits 123)))
  (is (equal '(0) (number-to-digits 0)))
  (is (equal '(1 0 0) (number-to-digits 100)))
  (is (equal 9876543210 (digits-to-number (number-to-digits 9876543210))))
  (signals type-error (number-to-digits -12))
  (signals type-error (number-to-digits 1.5))
  (signals type-error (number-to-digits "12")))

;; multi-intersection tests

(test multi-intersection-of-no-lists
  (is (null (multi-intersection nil))))

(test multi-intersection-of-a-single-list
  (is (equal '(1 2 3) (multi-intersection '((1 2 3))))))

(test multi-intersection-of-several-lists
  (is (equal '(2 3)
             (sort (multi-intersection '((1 2 3 4) (2 3 5) (3 2 6))) #'<))))

(test multi-intersection-with-nothing-in-common
  (is (null (multi-intersection '((1 2) (3 4) (1 4))))))

(test multi-intersection-uses-the-test
  (let ((lists (list (list "ab" "cd") (list (copy-seq "ab") "ef"))))
    (is (null (multi-intersection lists)))
    (is (equal '("ab") (multi-intersection lists :test #'equal)))))

;; frequencies tests

(test frequencies-of-a-null-list
  (is (zerop (hash-table-count (frequencies nil)))))

(test frequencies-counts-each-item
  (let ((counts (frequencies '(a b a c a b))))
    (is (= 3 (hash-table-count counts)))
    (is (= 3 (gethash 'a counts)))
    (is (= 2 (gethash 'b counts)))
    (is (= 1 (gethash 'c counts)))))

(test frequencies-uses-the-test
  (let ((strings (list "ab" (copy-seq "ab") "cd")))
    (is (= 3 (hash-table-count (frequencies strings))))
    (let ((counts (frequencies strings :test #'equal)))
      (is (= 2 (hash-table-count counts)))
      (is (= 2 (gethash "ab" counts))))))

;; frequency-alist tests

(test frequency-alist-of-a-null-list
  (is (null (frequency-alist nil))))

(test frequency-alist-counts-each-item
  (is (equal '((1 . 2) (2 . 1) (3 . 3))
             (sort (frequency-alist '(3 1 3 2 1 3)) #'< :key #'car))))

(test frequency-alist-uses-the-test
  (is (equal '(("ab" . 2) ("cd" . 1))
             (sort (frequency-alist (list "ab" (copy-seq "ab") "cd") :test #'equal)
                   #'string< :key #'car))))
