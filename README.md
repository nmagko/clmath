## CLMATH

**Package:** src/e/clmath-main/

**Name:** CLMATH

**Author(s):**
  - **Original Author:** Gerald Roylance
  - **Current Author:** Victor "nmagko" C

**Adapted for:** SBCL 2.4.4 and later

### Brief:

   Common Lisp Library for Mathematical Functions by Gerald Roylance,
   adapted to work with modern SBCL versions.

### Important:

   Gerald Roylance holds the copyright of the original. Packaged file by
   Scott Brown.

### Changes:

   **./functions/gamma.lisp:** double-float compatibility for new SBCL
   versions

   **./number/mod.lisp‎:** updating the old LSH dialect function to the
   standard ASH

### Adaptations:

   **./quad-ga.lisp:** Gaussian Quadrature with Legendre polynomials by
   Richard Fateman.

### Implementations:

   **./gnuplot.lisp:** Common Lisp GNUPLOT Interface by Victor C

   **./lwm.lisp:** Linear Algebra Lightweight Matrices by Victor C. It
   complements the matrix.lisp
   
   **./ltstats.lisp:** Lightweight Statistics by Victor C. It complements
   the statis/statis.lisp

   **./number/descartes.lisp:** Descartes' Theorem by Victor C

   **./gauss.lisp:** Gauss-Jordan Elimination by Victor C

### Goals:

   - This repository brings a Mathematical Modern Library for LISP
     coders to spread this excellent, stable, and mature programming
     language.
   
   - The only changes over the original code will be about types and
     subtypes when the new version of the compiler requires it.
   
   - New adaptations and implementations will be remarked on the
     README.md file.

### Compiling and Loading in SBCL:

   Unpacking the zip file will create a folder called clmath-main.
   E.g., /home/science/src/e/clmath-main/

```
(require :asdf)
(asdf:load-asd (merge-pathnames "clmath.asd" #P"/home/science/src/e/clmath-main/"))
(asdf:load-system :clmath)
```

### Examples:

   **1.** Simple Legendre 4th degree Polynomials Regressor. For data
      completion and predictions.

```
(let*
    ((N 50)
     (x (clmath:linspace -1 1 N))
     (a (list -0.001 0.01 0.55 1.5 1.2))
     ;; Random signal
     (y (map 'list
	     #'(lambda(s)
		 (+ (* (nth 0 a) (clmath:legendre_p 0 s)) (* (nth 1 a) (clmath:legendre_p 1 s))
		    (* (nth 2 a) (clmath:legendre_p 2 s)) (* (nth 3 a) (clmath:legendre_p 3 s))
		    (* (nth 4 a) (clmath:legendre_p 4 s)) (* 0.2 (nth 0 (clmath:rndn 0 1 1))) )) x))
     ;; Making Legendre Linear
     (Xm (map 'list
	      #'(lambda(s)
		  (list 
		   (clmath:legendre_p 0 s) (clmath:legendre_p 1 s)
		   (clmath:legendre_p 2 s) (clmath:legendre_p 3 s)
		   (clmath:legendre_p 4 s) )) x))
     ;; Training and Getting the Coefficients
     (c (nth 0 (clmath:transpose-lmat
		(clmath:mat-to-cspl
		 (clmath:lstsq (clmath:cspl-to-mat Xm) (clmath:cspl-to-mat (clmath:transpose-lmat (list y))))
		 )) ))
     ;; Predictions
     (w (clmath:linspace -1 1 N))
     (yhat (map 'list
		#'(lambda(s)
		    (+ (* (nth 0 c) (clmath:legendre_p 0 s)) (* (nth 1 c) (clmath:legendre_p 1 s))
		       (* (nth 2 c) (clmath:legendre_p 2 s)) (* (nth 3 c) (clmath:legendre_p 3 s))
		       (* (nth 4 c) (clmath:legendre_p 4 s)) )) w)) )
  ;; Ploting results
  (clmath:setplot x y (clmath:gppal 0 "circles title \"observed\"")
		  "set style circle radius 0.01; set style fill solid 1.0")
  (clmath:setplot w yhat (clmath:gppal 5 "lines smooth csplines title \"predicted\" ls 1")
		  "set style line 1 linewidth 3; set style fill solid 1.0")
  (clmath:showplots)
  )
```

   Output **1.**

![Alt Plots](img/showplots.png)

   **2.** Histogram.

```
(defvar ll (list 1.45	2.20	0.75	1.23	1.25
 		 1.25	3.09	1.99	2.00	0.78
 		 1.32	2.25	3.15	3.85	0.52
 		 0.99	1.38	1.75	1.22	1.75))

(clmath:hist ll)
```

   Output **2.**

![Alt Histogram](img/hist.png)

   **3.** Multiple plots. Based on [Logarithm approximation by John D. Cook.](https://www.johndcook.com/blog/2024/05/12/logarithm-approximation-error/)

$$Log_{10}(x) \approx \frac{(x-1)}{(x+1)}$$

$$Log_e(x) \approx \frac{2(x-1)}{(x+1)}$$

$$Log_2(x) \approx \frac{3(x-1)}{(x+1)}$$

```
(let*
    ((x (clmath:linspace 0.25 3.25 75))
     (xl (clmath:linspace 0.6 1.6 25))
     ;; Actual functions
     (yA (map 'list
	      #'(lambda(m)
		  (log m 10))
	      x))
     (yE (map 'list
	      #'(lambda(m)
		  (log m (exp 1.0d0)))
	      x))
     (y2 (map 'list
	      #'(lambda(m)
		  (log m 2))
	      x))
     ;; Approximate functions
     (yAa (map 'list
	       #'(lambda(m)
		   (/ (- m 1) (+ m 1)))
	       x))
     (yEa (map 'list
	       #'(lambda(m)
		   (/ (* 2 (- m 1)) (+ m 1)))
	       x))
     (y2a (map 'list
	       #'(lambda(m)
		   (/ (* 3 (- m 1)) (+ m 1)))
	       x))
     ;; We compute the error between actual and approximate functions
     (yAerr (map 'list
		 #'(lambda(m)
		     (- (log m 10) (/ (- m 1) (+ m 1))))
		 x))
     (yEerr (map 'list
		 #'(lambda(m)
		     (- (log m (exp 1.0d0)) (/ (* 2 (- m 1)) (+ m 1))))
		 x))
     (y2err (map 'list
		 #'(lambda(m)
		     (- (log m 2) (/ (* 3 (- m 1)) (+ m 1))))
		 x))
     ;; We limit just Logₑ(x) and Log₂(x) domains for graphical purposes
     (yElerr (map 'list
		  #'(lambda(m)
		      (- (log m (exp 1.0d0)) (/ (* 2 (- m 1)) (+ m 1))))
		  xl))
     (y2lerr (map 'list
		  #'(lambda(m)
		      (- (log m 2) (/ (* 3 (- m 1)) (+ m 1))))
		  xl))
     ;; We compute the relative error between actual and approximate functions
     (yArerr (map 'list
		  #'(lambda(m)
		      (/ (- (log m 10) (/ (- m 1) (+ m 1))) (log m 10)))
		  x))
     (yErerr (map 'list
		  #'(lambda(m)
		      (/ (- (log m (exp 1.0d0)) (/ (* 2 (- m 1)) (+ m 1))) (log m (exp 1.0d0))))
		  x))
     (y2rerr (map 'list
		  #'(lambda(m)
		      (/ (- (log m 2) (/ (* 3 (- m 1)) (+ m 1))) (log m 2)))
		  x))
     )
  ;; Plotting results
  ;; Actual vs Approximate
  (clmath:setplot x yA (clmath:gppal 0 "lines smooth csplines title \"log_{10}(x)\" ls 1")
		  "set style line 1 linewidth 2; set style fill solid 1.0")
  (clmath:setplot x yE (clmath:gppal 1 "lines smooth csplines title \"log_e(x)\" ls 1")
		  "set style line 1 linewidth 2; set style fill solid 1.0")
  (clmath:setplot x y2 (clmath:gppal 5 "lines smooth csplines title \"log_2(x)\" ls 1")
		  "set style line 1 linewidth 2; set style fill solid 1.0")
  (clmath:setplot x yAa (clmath:gppal 8 "points title \"(x-1)/(x+1)\" ls 1")
		  "set style line 1 pointtype 7 pointsize 0.5; set style fill solid 1.0")
  (clmath:setplot x yEa (clmath:gppal 9 "points title \"2(x-1)/(x+1)\" ls 1")
		  "set style line 1 pointtype 7 pointsize 0.5; set style fill solid 1.0")
  (clmath:setplot x y2a (clmath:gppal 7 "points title \"3(x-1)/(x+1)\" ls 1")
		  "set style line 1 pointtype 7 pointsize 0.5; set style fill solid 1.0")
  (clmath:showplots)
  ;; Logarithm approximation errors
  (clmath:setplot x yAerr (clmath:gppal 0 "lines smooth csplines title \"log_{10}(x) approx error\" ls 1")
		  "set style line 1 linewidth 2; set style fill solid 1.0")
  (clmath:setplot x yEerr (clmath:gppal 1 "lines smooth csplines title \"log_e(x) approx error\" ls 1")
		  "set style line 1 linewidth 2; set style fill solid 1.0")
  (clmath:setplot x y2err (clmath:gppal 5 "lines smooth csplines title \"log_2(x) approx error\" ls 1")
		  "set style line 1 linewidth 2; set style fill solid 1.0")
  (clmath:showplots)
  ;; Logarithm approximation errors w/limited domain for visualization purposes
  (clmath:setplot x yAerr (clmath:gppal 0 "lines smooth csplines title \"log_{10}(x) approx error\" ls 1")
		  "set style line 1 linewidth 2; set style fill solid 1.0")
  (clmath:setplot xl yElerr (clmath:gppal 1 "lines smooth csplines title \"log_e(x) lim dom approx error\" ls 1")
		  "set style line 1 linewidth 2; set style fill solid 1.0")
  (clmath:setplot xl y2lerr (clmath:gppal 5 "lines smooth csplines title \"log_2(x) lim dom approx error\" ls 1")
		  "set style line 1 linewidth 2; set style fill solid 1.0")
  (clmath:showplots)
  ;; Logarithm relative approximation errors
  (clmath:setplot x yArerr (clmath:gppal 0 "lines smooth csplines title \"relative log_{10}(x) approx error\" ls 1")
		  "set style line 1 linewidth 2; set style fill solid 1.0")
  (clmath:setplot x yErerr (clmath:gppal 1 "lines smooth csplines title \"relative log_e(x) approx error\" ls 1")
		  "set style line 1 linewidth 2; set style fill solid 1.0")
  (clmath:setplot x y2rerr (clmath:gppal 5 "lines smooth csplines title \"relative log_2(x) approx error\" ls 1")
		  "set style line 1 linewidth 2; set style fill solid 1.0")
  (clmath:showplots)
  )
```

   Output **3.1** Actual vs Approximate

![Alt Logarithm_approximation](img/logapprox.png)

   Output **3.2** Logarithm approximation errors

![Alt Logarithm_approximation_errors](img/logapperr.png)

   Output **3.3** Logarithm approximation errors w/limited domain for visualization purposes

![Alt Logarithm_approximation_errors_limdom](img/logalderr.png)

   Output **3.4** Logarithm relative approximation errors

![Alt Logarithm_relative_approximation_errors](img/logareerr.png)

   **4.** 3D Plot. The doughnut function (aka torus) is about spinning a circle around another circle. One loop goes around the hole (big circle), another loop goes around the tube (small circle)

Let cR be the distance from the center of the hole to the center of the tube, and r be the radius of the tube itself (R>r for a classic donut with a hole).

The coordinates (x, y, z) of any point on the surface are:

$$x(u,v) = (cR + r cos v) cos u$$
$$y(u,v) = (cR + r cos v) sin u$$
$$z(u,v) = r sin v$$

Where:

- u goes from 0 to 2π (this walks you around the big central hole).
- v goes from 0 to 2π (this walks you around the small circular tube).

```
(let*
    ((r 6)     ;; tube radius
     (cR 12)   ;; distance from the center
     (ni 80)   ;; n-iterations
     ;; (angle 0)         ;; no rotation
     (angle (/ pi 12)) ;; 15 degrees rotation
     ;; (angle (/ pi 6))  ;; 30 degrees rotation
     ;; (angle (/ pi 4))  ;; 45 degrees rotation
     ;; (angle (/ pi 2))  ;; 90 degrees rotation
     (ul (clmath:linspace 0 (* 2 pi) ni))
     (vl (clmath:linspace 0 (* 2 pi) ni))
     ;; (x (* (+ cR (* r (cos v))) (cos u)))
     (raw-x (loop for u in ul
              append (loop for v in vl
                           collect (* (+ cR (* r (cos v))) (cos u)))))
     ;; (y (* (+ cR (* r (cos v))) (sin u)))
     (raw-y (loop for u in ul
              append (loop for v in vl
                           collect (* (+ cR (* r (cos v))) (sin u)))))
     ;; (z (* r (sin v)))
     (raw-z (loop for u in ul
              append (loop for v in vl
                           collect (* r (sin v)))))
     ;; Apply rotation around X-axis
     (x raw-x)
     (y (map 'list
             (lambda (y z)
               (- (* (cos angle) y) (* (sin angle) z)))
             raw-y raw-z))
     (z (map 'list
             (lambda (y z)
               (+ (* (sin angle) y) (* (cos angle) z)))
             raw-y raw-z))
     )
  ;; Ploting results
  (clmath:setplot3D x y z (clmath:gppal 0 "points pt 7 ps 0.2")
		    "set style fill solid 1.0; set view equal xyz; set size ratio -1")
  (clmath:showplots)
  )
```

   Output **4.**

![Alt Torus](img/torus.png)

   **5.** In fractal geometry, we have a practical application of Descartes' theorem called the Apollonian gasket. I included Descartes' theorem for the 2D and 3D versions as part of the number section in CLMATH. Here are both examples of the Apollonian gasket in 2D and 3D. Here, it is just the code to load them. The full source code of each version has been included in the examples directory for learning purposes. Both programs has in the end of the files comments with the program to load them and their options of visualization.

```
;; Load the 2D version
(load "path/to/clmath-main/examples/apollonian.lisp")

(let ((circles (generate-apollonian-packing-2d 4d0 2)))
    (check-tangency circles)
    (circles-to-plot circles)
    (circles-to-list circles))
```

   Output **5.1**

```
Circles: 20; tangent pairs: 54; non-overlap/containment: OK
((0.0 0.0 4.309401076758505) (0.0 2.3094010767585034 2.0)
 (2.0 -1.1547005383792517 2.0) (-2.0 -1.1547005383792517 2.0)
 (2.896036950959183 1.6720277132193877 0.9653456503197276)
 (2.3722595694728765 3.0131743422502284 0.4744519138945753)
 (3.7956153111566024 0.5478498804091326 0.4744519138945753)
 (1.8588018874569654 1.0731797700934635 0.23235023593212067)
 (-2.896036950959183 1.6720277132193877 0.9653456503197276)
 (-2.3722595694728765 3.0131743422502284 0.4744519138945753)
 (-3.7956153111566024 0.5478498804091326 0.4744519138945753)
 (-1.8588018874569654 1.0731797700934635 0.23235023593212067)
 (0.0 -3.3440554264387754 0.9653456503197276)
 (1.423355741683726 -3.5610242226593614 0.4744519138945753)
 (-1.423355741683726 -3.5610242226593614 0.4744519138945753)
 (0.0 -2.146359540186927 0.23235023593212067) (0.0 0.0 0.3094010767585031)
 (0.3766903217680893 0.21748225867393314 0.12556344058936308)
 (-0.3766903217680893 0.21748225867393314 0.12556344058936308)
 (0.0 -0.4349645173478663 0.12556344058936308))
```

   Output **5.2**

![Alt Apollonian2D](img/apollonian2d.png)

```
;; Load the 3D version
(load "src/e/clmath-main/examples/apollonian3d.lisp")

(let ((spheres (generate-apollonian-packing-3d 4d0 2)))
    (check-sphere-packing spheres)
    (spheres-to-plot spheres :show-outer t :outer-type "lines")
    (spheres-to-list spheres))
```

   Output **5.3**

```
Spheres: 30; tangent pairs: 120; non-overlap/containment: OK
((0.0 0.0 0.0 4.4494897427831805)
 (-1.414213562373095 -1.414213562373095 1.414213562373095 2.0)
 (-1.414213562373095 1.414213562373095 -1.414213562373095 2.0)
 (1.414213562373095 -1.414213562373095 -1.414213562373095 2.0)
 (1.414213562373095 1.414213562373095 1.414213562373095 2.0)
 (-1.8241911729260265 -1.8241911729260265 -1.8241911729260265
  1.2898979485566355)
 (-3.365539633377434 -0.6731079266754868 -0.6731079266754868
  0.9519183588453083)
 (-0.6731079266754868 -3.365539633377434 -0.6731079266754868
  0.9519183588453083)
 (-0.6731079266754868 -0.6731079266754868 -3.365539633377434
  0.9519183588453083)
 (-0.8485281374238569 -0.8485281374238569 -0.8485281374238569 0.4)
 (-1.8241911729260265 1.8241911729260265 1.8241911729260265 1.2898979485566355)
 (-3.365539633377434 0.6731079266754868 0.6731079266754868 0.9519183588453083)
 (-0.6731079266754868 0.6731079266754868 3.365539633377434 0.9519183588453083)
 (-0.6731079266754868 3.365539633377434 0.6731079266754868 0.9519183588453083)
 (-0.8485281374238569 0.8485281374238569 0.8485281374238569 0.4)
 (1.8241911729260265 -1.8241911729260265 1.8241911729260265 1.2898979485566355)
 (0.6731079266754868 -3.365539633377434 0.6731079266754868 0.9519183588453083)
 (0.6731079266754868 -0.6731079266754868 3.365539633377434 0.9519183588453083)
 (3.365539633377434 -0.6731079266754868 0.6731079266754868 0.9519183588453083)
 (0.8485281374238569 -0.8485281374238569 0.8485281374238569 0.4)
 (1.8241911729260265 1.8241911729260265 -1.8241911729260265 1.2898979485566355)
 (0.6731079266754868 0.6731079266754868 -3.365539633377434 0.9519183588453083)
 (0.6731079266754868 3.365539633377434 -0.6731079266754868 0.9519183588453083)
 (3.365539633377434 0.6731079266754868 -0.6731079266754868 0.9519183588453083)
 (0.8485281374238569 0.8485281374238569 -0.8485281374238569 0.4)
 (0.0 0.0 0.0 0.4494897427831781)
 (-0.4385505268709251 -0.4385505268709251 -0.4385505268709251
  0.3101020514433644)
 (-0.4385505268709251 0.4385505268709251 0.4385505268709251 0.3101020514433644)
 (0.4385505268709251 -0.4385505268709251 0.4385505268709251 0.3101020514433644)
 (0.4385505268709251 0.4385505268709251 -0.4385505268709251 0.3101020514433644))
```

   Output **5.4**

![Alt Apollonian3D](img/apollonian3d.png)
