;; -*- mode: common-lisp -*-
;;
;; Copyright (C) 2022,2023,2026  Victor C. Salas P.
;;
;; Author: Victor C. Salas P. <nmagko@gmail.com>

;;; 2D Apollonian gasket. Load CLMATH before loading this file.
;;; SIZE is the diameter of each of the three initial inner circles.
;;; Depth 0 has 4 circles; each level fills every remaining gap.

(defstruct circle
  "A circle with signed curvature B (negative for the enclosing
circle)."
  (x 0d0 :type double-float)
  (y 0d0 :type double-float)
  (b 0d0 :type double-float))

(defun circle-radius (c)
  (abs (/ 1d0 (circle-b c))))

(defun circle-center (c)
  (complex (circle-x c) (circle-y c)))

(defun initialize-3-circles (size)
  "Create three equal, mutually tangent circles centered about the
origin."
  (let* ((side (coerce size 'double-float))
         (b (/ 2d0 side))
         (h (/ side (* 2d0 (sqrt 3d0)))))
    (list (make-circle :x (- (/ side 2d0)) :y (- h) :b b)
          (make-circle :x (/ side 2d0) :y (- h) :b b)
          (make-circle :x 0d0 :y (* 2d0 h) :b b))))

(defun add-outer-circle (circles)
  "For the centered equal-circle seed above, add its enclosing Soddy
circle."
  (multiple-value-bind (ba bb)
      (clmath:descartes-2d (circle-b (first circles))
                           (circle-b (second circles))
                           (circle-b (third circles)))
    (unless (and ba bb (minusp (min ba bb)))
      (error "The initial circles have no enclosing Descartes solution."))
    (append circles (list (make-circle :b (coerce (min ba bb)
                                                  'double-float))))))

(defun reflect-circle (old c1 c2 c3)
  "Replace OLD by the other circle tangent to C1, C2 and C3.
The four input circles must form a mutually tangent Descartes configuration.
Both curvature and curvature-times-center obey the reflection identity."
  (let* ((b (- (* 2d0 (+ (circle-b c1) (circle-b c2) (circle-b c3)))
               (circle-b old)))
         (w (- (* 2d0 (+ (* (circle-b c1) (circle-center c1))
                         (* (circle-b c2) (circle-center c2))
                         (* (circle-b c3) (circle-center c3))))
               (* (circle-b old) (circle-center old))))
         (z (/ w b)))
    (make-circle :x (realpart z) :y (imagpart z) :b b)))

(defun generate-apollonian-packing-2d (size max-depth)
  "Return the enclosing circle and all circles through MAX-DEPTH.
Counts for depths 0, 1, 2, 3 are 4, 8, 20, 56.  Only tangent gap triples
are visited. Distinct equal-radius circles are kept."
  (check-type size (real (0) *))
  (check-type max-depth (integer 0 *))
  (let* ((seed (add-outer-circle (initialize-3-circles size)))
         (result (copy-list seed)))
    (labels ((fill-gap (old c1 c2 c3 depth)
               (when (plusp depth)
                 (let ((new (reflect-circle old c1 c2 c3)))
                   (push new result)
                   ;; Three smaller gaps; do not reflect back to OLD.
                   (fill-gap c1 new c2 c3 (1- depth))
                   (fill-gap c2 c1 new c3 (1- depth))
                   (fill-gap c3 c1 c2 new (1- depth))))))
      ;; The initial Descartes configuration bounds four disjoint gaps.
      (loop for old in seed
            for others = (remove old seed :test #'eq)
            do (fill-gap old (first others) (second others) (third others)
                         max-depth)))
    (nreverse result)))

(defun circles-to-list (circles)
  "Return plotting data as (X Y RADIUS) rows."
  (mapcar (lambda (c)
            (list (circle-x c) (circle-y c) (circle-radius c)))
          circles))

(defun circles-are-tangent (c1 c2 tolerance)
  "Check external tangency, or internal tangency to an enclosing
circle."
  (< (abs (- (abs (- (circle-center c1) (circle-center c2)))
             (abs (+ (/ 1d0 (circle-b c1)) (/ 1d0 (circle-b c2))))))
     tolerance))

(defun check-tangency (circles &optional (tolerance 1d-8))
  "Report tangent pairs (not all packing pairs should be tangent).
Return T if inner disks do not overlap and stay within the enclosing
circle.  TOLERANCE is an absolute distance tolerance. This check is
O(N^2)."
  (let ((count 0)
        (valid t))
    (loop for tail on circles
          for a = (first tail)
          do (dolist (b (rest tail))
               (when (circles-are-tangent a b tolerance)
                 (incf count))
               (let ((distance (abs (- (circle-center a) (circle-center b))))
                     (ra (circle-radius a))
                     (rb (circle-radius b)))
                 (unless (cond
                           ((minusp (circle-b a))
                            (<= (+ distance rb) (+ ra tolerance)))
                           ((minusp (circle-b b))
                            (<= (+ distance ra) (+ rb tolerance)))
                           (t (>= distance (- (+ ra rb) tolerance))))
                   (setf valid nil)))))
    (format t "~&Circles: ~D; tangent pairs: ~D; non-overlap/containment: ~A~%"
            (length circles) count (if valid "OK" "FAILED"))
    valid))

(defun circles-to-plot (circles)
  "Use the existing SCRIPT parameter provided by the CLMATH gnuplot
interface."
  (let* ((bound (* 1.05d0
                   (reduce #'max circles
                           :key (lambda (c)
                                  (+ (abs (circle-center c))
                                     (circle-radius c))))))
         (script (format nil "set xrange [-~F:~F]; set yrange [-~F:~F]; set size ratio -1; set style fill empty border"
                         bound bound bound bound)))
    (clmath:setplotwr (mapcar #'circle-x circles)
                      (mapcar #'circle-y circles)
                      (mapcar #'circle-radius circles)
                      "circles" script)
    (clmath:showplots)))

;;; Example (not run automatically when loading):
;; (let ((circles (generate-apollonian-packing-2d 4d0 2)))
;;   (check-tangency circles)
;;   (circles-to-plot circles)
;;   (circles-to-list circles))
