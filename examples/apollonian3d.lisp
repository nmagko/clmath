;; -*- mode: common-lisp -*-
;;
;; Copyright (C) 2022,2023,2026  Victor C. Salas P.
;;
;; Author: Victor C. Salas P. <nmagko@gmail.com>

;;; 3D Apollonian sphere packing. Load CLMATH first. SIZE is the
;;; diameter of each initial inner sphere.

(defstruct sphere
  (x 0d0 :type double-float)
  (y 0d0 :type double-float)
  (z 0d0 :type double-float)
  (b 0d0 :type double-float))

(defun sphere-radius (s)
  (abs (/ 1d0 (sphere-b s))))

(defun sphere-distance (a b)
  (sqrt (+ (expt (- (sphere-x a) (sphere-x b)) 2)
           (expt (- (sphere-y a) (sphere-y b)) 2)
           (expt (- (sphere-z a) (sphere-z b)) 2))))

(defun initialize-5-spheres (&optional (size 4d0))
  "Four equal tangent spheres on a regular tetrahedron, and their
enclosure."
  (let* ((side (coerce size 'double-float))
         (a (/ side (* 2d0 (sqrt 2d0))))
         (b (/ 2d0 side)))
    (multiple-value-bind (ba bb) (clmath:descartes-3d b b b b)
      (unless (and ba bb (minusp (min ba bb)))
        (error "No enclosing sphere for the initial seed."))
      (list (make-sphere :x a :y a :z a :b b)
            (make-sphere :x a :y (- a) :z (- a) :b b)
            (make-sphere :x (- a) :y a :z (- a) :b b)
            (make-sphere :x (- a) :y (- a) :z a :b b)
            (make-sphere :b (coerce (min ba bb) 'double-float))))))

(defun reflect-sphere (old others)
  "Replace OLD in a five-sphere Descartes configuration. In 3D,
b_new=sum(other four bends)-b_old. The same reflection holds for each
coordinate multiplied by curvature."
  (let ((b (- (reduce #'+ others :key #'sphere-b) (sphere-b old))))
    (labels ((coordinate (accessor)
               (/ (- (loop for s in others
                           sum (* (sphere-b s) (funcall accessor s)))
                     (* (sphere-b old) (funcall accessor old)))
                  b)))
      (make-sphere :x (coordinate #'sphere-x)
                   :y (coordinate #'sphere-y)
                   :z (coordinate #'sphere-z) :b b))))

(defun generate-apollonian-packing-3d (size max-depth)
  "Generate distinct spheres through MAX-DEPTH reflection steps. Depths
0, 1 and 2 contain 5, 10 and 30 spheres respectively. Unlike 2D,
different reflection paths can reach the same sphere. Deduplicate by
position AND radius, but continue traversing configurations. Intended
for modest depths (start with 2 or 3)."
  (check-type size (real (0) *))
  (check-type max-depth (integer 0 *))
  (let* ((seed (initialize-5-spheres size))
         (result (copy-list seed))
         (tolerance (* (coerce size 'double-float) 1d-9)))
    (labels ((visit (old others depth)
               (when (plusp depth)
                 (let* ((new (reflect-sphere old others))
                        (existing
                         (find-if
                          (lambda (s)
                            (and (plusp (* (sphere-b s) (sphere-b new)))
                                 (< (abs (- (sphere-radius s)
                                            (sphere-radius new))) tolerance)
                                 (< (sphere-distance s new) tolerance)))
                          result)))
                   (unless existing (push new result))
                   ;; Repeated spheres may occur in different configurations.
                   (dolist (next others)
                     (visit next
                            (cons new (remove next others :test #'eq))
                            (1- depth)))))))
      (dolist (old seed)
        (visit old (remove old seed :test #'eq) max-depth)))
    (nreverse result)))

(defun spheres-to-list (spheres)
  "Return (X Y Z RADIUS) rows for later rendering."
  (mapcar (lambda (s)
            (list (sphere-x s) (sphere-y s) (sphere-z s) (sphere-radius s)))
          spheres))

(defun spheres-to-csv (spheres filename)
  (with-open-file (out filename :direction :output :if-exists :supersede
                       :if-does-not-exist :create)
    (format out "x,y,z,radius~%")
    (dolist (row (spheres-to-list spheres))
      (format out "~{~F~^,~}~%" row))))

(defun spheres-are-tangent (a b tolerance)
  "Check external tangency, or internal tangency to an enclosing
sphere."
  (< (abs (- (sphere-distance a b)
             (abs (+ (/ 1d0 (sphere-b a)) (/ 1d0 (sphere-b b))))))
     tolerance))

(defun check-sphere-packing (spheres &optional (tolerance 1d-8))
  "Check non-overlap and containment; report tangent pairs. O(N^2). Not
every pair of spheres in a packing should touch."
  (let ((count 0) (valid t))
    (loop for tail on spheres
          for a = (first tail)
          do (dolist (b (rest tail))
               (when (spheres-are-tangent a b tolerance) (incf count))
               (let ((d (sphere-distance a b))
                     (ra (sphere-radius a)) (rb (sphere-radius b)))
                 (unless (cond
                           ((minusp (sphere-b a)) (<= (+ d rb) (+ ra tolerance)))
                           ((minusp (sphere-b b)) (<= (+ d ra) (+ rb tolerance)))
                           (t (>= d (- (+ ra rb) tolerance))))
                   (setf valid nil)))))
    (format t "~&Spheres: ~D; tangent pairs: ~D; non-overlap/containment: ~A~%"
            (length spheres) count (if valid "OK" "FAILED"))
    valid))

(defun spheres-to-plot (spheres &key (show-outer nil)
                                  (latitudes 16) (longitudes 24)
                                  (type "pm3d") (outer-type nil))
  "Draw sphere meshes using CLMATH:SETPLOT3DLL. Hide the enclosing
sphere unless SHOW-OUTER is true. TYPE controls the inner spheres.
OUTER-TYPE defaults to TYPE. Use OUTER-TYPE lines for a wireframe
enclosure around filled inner spheres. OUTER-TYPE alone does not show
it. Latitudes and longitudes control surface detail, not packing depth."
  (let* ((outer (remove-if-not (lambda (s) (minusp (sphere-b s))) spheres))
         (inner (remove-if (lambda (s) (minusp (sphere-b s))) spheres))
         (visible (if show-outer spheres inner)))
    (unless visible (error "No spheres to plot."))
    (let* ((bound (* 1.05d0
                     (loop for s in visible
                           maximize (+ (max (abs (sphere-x s))
                                            (abs (sphere-y s))
                                            (abs (sphere-z s)))
                                       (sphere-radius s)))))
           (script (format nil "set xrange [-~F:~F]; set yrange [-~F:~F]; set zrange [-~F:~F]; unset key; unset colorbox; set pm3d explicit; unset hidden3d"
                           bound bound bound bound bound bound)))
      ;; Explicit pm3d prevents the line-only enclosure being filled implicitly.
      ;; Leave hidden3d off so its wireframe does not act as an opaque surface.
      (labels ((queue (group style)
                 (when group
                   (clmath:setplot3Dll (mapcar #'sphere-x group)
                                       (mapcar #'sphere-y group)
                                       (mapcar #'sphere-z group)
                                       (mapcar #'sphere-radius group)
                                       style script latitudes longitudes))))
        (queue inner type)
        (when show-outer
          (queue outer (or outer-type type))))
      (clmath:showplots))))

;;; Example (not automatically run on load):
;; (let ((spheres (generate-apollonian-packing-3d 4d0 2)))
;;   (check-sphere-packing spheres)
;;   (spheres-to-plot spheres)
;;   (spheres-to-list spheres))

;;; Options:

;;; Smoother filled spheres.
;; (spheres-to-plot *spheres* :latitudes 24 :longitudes 36)

;;; Latitude-longitude wireframes.
;; (spheres-to-plot *spheres* :type "lines")

;;; Filled enclosure (hides the inner spheres).
;; (spheres-to-plot *spheres* :show-outer t)

;;; Wireframe enclosure, filled inner spheres.
;; (spheres-to-plot *spheres* :show-outer t :outer-type "lines")

;;; Exporting data for later rendering in another program:
;; (spheres-to-csv spheres "apollonian-3d.csv")
