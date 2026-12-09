;;;; A grid of cells: a 2D array indexed by row then column.

(uiop:define-package :challenge-utilities/grid
  (:use :cl)
  (:export #:make-grid
           #:make-grid-xy
           #:lines-to-grid
           #:grid-rows
           #:grid-cols
           #:copy-grid
           #:neighbours
           #:cell-neighbours
           #:grid-neighbourhood
           #:cell-neighbourhood
           #:neighbourhood
           #:make-neighbourhood
           #:neighbourhood-p
           #:neighbourhood-value
           #:neighbourhood-up
           #:neighbourhood-down
           #:neighbourhood-left
           #:neighbourhood-right
           #:neighbourhood-top-left
           #:neighbourhood-top-right
           #:neighbourhood-bottom-left
           #:neighbourhood-bottom-right
           #:neighbourhood-diagonals-p
           #:map-neighbourhoods
           #:grid=
           #:cell-value
           #:cells-matching
           #:print-grid))

(in-package :challenge-utilities/grid)

(defun make-grid (rows cols &key initial-element initial-function)
  "Return a grid of ROWS by COLS cells: a 2D array indexed by row then column,
so (AREF GRID ROW COL) reads a cell and SETF of it writes one. Each cell is
INITIAL-ELEMENT or, if INITIAL-FUNCTION is given, the result of calling it
with the cell's row and column."
  (let ((grid (make-array (list rows cols) :initial-element initial-element)))
    (when initial-function
      (dotimes (row rows)
        (dotimes (col cols)
          (setf (aref grid row col) (funcall initial-function row col)))))
    grid))

(defun make-grid-xy (width height &key initial-element initial-function)
  "Return a grid of WIDTH columns by HEIGHT rows, for puzzles that give
positions as X (the column) and Y (the row), so the cell at X, Y is
(AREF GRID Y X). INITIAL-FUNCTION, if given, is called with each cell's X and
Y."
  (make-grid height width
             :initial-element initial-element
             :initial-function (and initial-function
                                    (lambda (row col)
                                      (funcall initial-function col row)))))

(defun lines-to-grid (lines &optional (cell-function #'identity))
  "Return a grid with a row for each string in the sequence LINES and a column
for each of its characters. CELL-FUNCTION is called with each character and
returns the cell's value; the default keeps the characters. The lines must all
be the same length."
  (let ((lines (coerce lines 'vector)))
    (make-grid (length lines)
               (if (plusp (length lines)) (length (aref lines 0)) 0)
               :initial-function (lambda (row col)
                                   (funcall cell-function
                                            (char (aref lines row) col))))))

(defun grid-rows (grid)
  "Return the number of rows of GRID."
  (array-dimension grid 0))

(defun grid-cols (grid)
  "Return the number of columns of GRID."
  (array-dimension grid 1))

(defun copy-grid (grid)
  "Return a new grid the same size as GRID with the same value in each cell,
so setting a cell in one doesn't change the other. The values themselves
aren't copied: a cell holding a list or a structure shares it with GRID."
  (make-grid (grid-rows grid) (grid-cols grid)
             :initial-function (lambda (row col) (aref grid row col))))

(defparameter *orthogonal* '((-1 . 0) (1 . 0) (0 . -1) (0 . 1))
  "Row and column offsets of the cells up, down, left and right of a cell.")

(defparameter *diagonal* '((-1 . -1) (-1 . 1) (1 . -1) (1 . 1))
  "Row and column offsets of the cells diagonally next to a cell.")

(defun neighbours (grid row col &key diagonals)
  "Return the cells next to ROW and COL that are inside GRID, as a list of
(ROW . COL) conses: up, down, left and right, then the four diagonal cells as
well if DIAGONALS is true."
  (loop for (dr . dc) in (if diagonals
                             (append *orthogonal* *diagonal*)
                             *orthogonal*)
        for r = (+ row dr)
        for c = (+ col dc)
        when (array-in-bounds-p grid r c)
          collect (cons r c)))

(defun cell-neighbours (grid cell &key diagonals)
  "Return the neighbours of CELL, a (ROW . COL) cons such as CELLS-MATCHING
returns, in the same way as NEIGHBOURS."
  (neighbours grid (car cell) (cdr cell) :diagonals diagonals))

(defstruct neighbourhood
  "The value of a cell and the values of the cells next to it, as
GRID-NEIGHBOURHOOD returns it. A neighbour outside the grid is NIL,
or the default asked for. DIAGONALS-P is true if the diagonal neighbours were
looked at, so NIL diagonals with DIAGONALS-P false only mean they weren't.
Neighbourhoods with the same slots are EQUALP, so they can be keys of an
EQUALP hash table."
  value
  up down left right
  top-left top-right bottom-left bottom-right
  diagonals-p)

(defun grid-neighbourhood (grid row col &key diagonals default)
  "Return a NEIGHBOURHOOD of the value in GRID of the cell at ROW and COL and
the values of the cells up, down, left and right of it, and of the diagonal
cells as well if DIAGONALS is true. A neighbour outside GRID is DEFAULT, NIL
unless given, which tells it apart from a cell holding NIL."
  (flet ((at (dr dc)
           (let ((r (+ row dr))
                 (c (+ col dc)))
             (if (array-in-bounds-p grid r c)
                 (aref grid r c)
                 default))))
    (make-neighbourhood :value (aref grid row col)
                        :up (at -1 0) :down (at 1 0)
                        :left (at 0 -1) :right (at 0 1)
                        :top-left (and diagonals (at -1 -1))
                        :top-right (and diagonals (at -1 1))
                        :bottom-left (and diagonals (at 1 -1))
                        :bottom-right (and diagonals (at 1 1))
                        :diagonals-p (and diagonals t))))

(defun cell-neighbourhood (grid cell &key diagonals default)
  "Return the values of CELL, a (ROW . COL) cons such as CELLS-MATCHING
returns, and its neighbours, in the same way as GRID-NEIGHBOURHOOD."
  (grid-neighbourhood grid (car cell) (cdr cell)
                      :diagonals diagonals :default default))

(defun map-neighbourhoods (function grid &key diagonals default)
  "Return a new grid the same size as GRID, with each cell the result of calling
FUNCTION with the NEIGHBOURHOOD of values of that cell in GRID, as
GRID-NEIGHBOURHOOD returns it with DIAGONALS and DEFAULT. Every cell
sees GRID as it was, so GRID isn't changed."
  (make-grid (grid-rows grid) (grid-cols grid)
             :initial-function
             (lambda (row col)
               (funcall function
                        (grid-neighbourhood grid row col
                                            :diagonals diagonals
                                            :default default)))))

(defun grid= (grid1 grid2 &key (test #'eql))
  "Return true if GRID1 and GRID2 are the same size and the values in each pair
of cells in the same place satisfy TEST."
  (and (equal (array-dimensions grid1) (array-dimensions grid2))
       (loop for i below (array-total-size grid1)
             always (funcall test
                             (row-major-aref grid1 i)
                             (row-major-aref grid2 i)))))

(defun cell-value (grid cell)
  "Return the value in GRID at CELL, a (ROW . COL) cons. SETF of it writes the
value."
  (aref grid (car cell) (cdr cell)))

(defun (setf cell-value) (value grid cell)
  (setf (aref grid (car cell) (cdr cell)) value))

(defun cells-matching (grid predicate)
  "Return a list of the (ROW . COL) conses of the cells in GRID whose value satisfies
PREDICATE."
  (loop for row below (grid-rows grid)
        nconc (loop for col below (grid-cols grid)
                    when (funcall predicate (aref grid row col))
                      collect (cons row col))))

(defun print-grid (grid &optional (cell-char #'identity)
                          (stream *standard-output*))
  "Draw GRID on STREAM, one row per line. CELL-CHAR is called with the value of
each cell and returns the character to draw; the default draws a grid of
characters as it is."
  (dotimes (row (grid-rows grid))
    (dotimes (col (grid-cols grid))
      (write-char (funcall cell-char (aref grid row col)) stream))
    (terpri stream)))
