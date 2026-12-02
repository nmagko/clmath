;; -*- mode: common-lisp -*-
;;
;; Copyright (C) 2026  Victor C. Salas P.
;;
;; Author: Victor C. Salas P. <nmagko@gmail.com>

;; DESCARTES' THEOREM
;; Signed curvature is b = 1/r; an enclosing circle/sphere has b = -1/r.
;; In dimension d, d+2 mutually tangent spheres satisfy
;;     (sum b)^2 = d * (sum b^2).

(in-package "CLMATH")

;; -- CIRCLES 2D --
(defun descartes (b1 b2 b3)
  "Solve for the two possible 4th curvatures in 2D.
   Returns: b4a, b4b"
  (let* ((sum (+ b1 b2 b3))
         (sum-sq (expt sum 2))
         (sum-sq-squares (+ (expt b1 2) (expt b2 2) (expt b3 2)))
         ;; b4^2 - 2*sum*b4 + (2*sum_squares - sum^2) = 0
         (a 1.0)
         (b (* -2.0 sum))
         (c (- (* 2.0 sum-sq-squares) sum-sq)))
    (let ((discriminant (- (* b b) (* 4 a c))))
      (if (>= discriminant 0)
          (let ((sqrt-disc (sqrt (max 0 discriminant))))
            (values (/ (- (- b) sqrt-disc) (* 2 a))
                    (/ (+ (- b) sqrt-disc) (* 2 a))))
          (values nil nil)))))

(setf (fdefinition 'descartes-2d) #'descartes)

;; -- SPHERES 3D --
;; Five mutually tangent spheres satisfy (sum b)^2 = 3 * sum(b^2).
;; Given four curvatures, let S = sum b, Q = sum(b^2). Then
;;     2*b5^2 - 2*S*b5 + (3*Q - S^2) = 0.
(defun descartes-3d-5th (b1 b2 b3 b4)
  "Solve for the two possible 5th curvatures in 3D.
   Returns: b5a, b5b; NIL, NIL if there is no real solution."
  (let* ((sum (+ b1 b2 b3 b4))
         (sum-sq (expt sum 2))
         (sum-sq-squares (+ (expt b1 2) (expt b2 2)
                            (expt b3 2) (expt b4 2)))
         (a 2)
         (b (* -2 sum))
         (c (- (* 3 sum-sq-squares) sum-sq))
         (discriminant (- (* b b) (* 4 a c))))
    (if (>= discriminant 0)
        (let ((sqrt-disc (sqrt discriminant)))
          (values (/ (- (- b) sqrt-disc) (* 2 a))
                  (/ (+ (- b) sqrt-disc) (* 2 a))))
        (values nil nil))))

(setf (fdefinition 'descartes-3d) #'descartes-3d-5th)

(defun descartes-3d-6th (b1 b2 b3 b4 b5)
  "Deprecated: Descartes' theorem in 3D has five spheres, not six.
   Use DESCARTES-3D-5TH with four curvatures, or reflect a known sphere."
  (declare (ignore b1 b2 b3 b4 b5))
  (error "No sixth-sphere Descartes formula in 3D. Use DESCARTES-3D-5TH."))
