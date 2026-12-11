(load (merge-pathnames "lib.lisp" *load-truename*) :verbose nil :print nil)
;; *--o--*--o--*--o--*

;; An instruction is (sign offset guard threshold).
;; Its active branch is sign*x + offset; its inactive branch is x.
(defun d11-read-program (d11-input)
  (loop for d11-line = (read-line d11-input nil nil)
        while d11-line
        unless (zerop (length d11-line))
          collect
          (let* ((d11-tokens (d07-words d11-line))
                 (d11-addition (string= (third d11-tokens) "acc"))
                 (d11-guard (eighth d11-tokens)))
            (assert (member (length d11-tokens) '(5 9)))
            (list (if d11-addition 1 -1)
                  (parse-integer (if d11-addition
                                     (fifth d11-tokens)
                                     (third d11-tokens)))
                  (cond ((null d11-guard) nil)
                        ((string= d11-guard "<") :lt)
                        ((string= d11-guard ">") :gt)
                        (t (error "Invalid accumulator comparison.")))
                  (if d11-guard (parse-integer (ninth d11-tokens)) 0)))))

;; Reduce one execution path to an affine function, with an inclusive
;; integer interval on which all its branch choices remain unchanged.
;; NIL bounds mean unbounded. Values: result, sign, offset, low, high.
(defun d11-affine-path (d11-program d11-start)
  (let ((d11-a 1) (d11-b 0) (d11-low nil) (d11-high nil))
    (dolist (d11-instruction d11-program)
      (destructuring-bind (d11-sign d11-offset d11-guard d11-threshold)
          d11-instruction
        (let* ((d11-value (+ (* d11-a d11-start) d11-b))
               (d11-take (case d11-guard
                           (:lt (< d11-value d11-threshold))
                           (:gt (> d11-value d11-threshold))
                           (otherwise t))))
          (when d11-guard
            (let* ((d11-lower (if (eq d11-guard :gt) d11-take (not d11-take)))
                   (d11-edge (+ d11-threshold
                               (cond ((not d11-take) 0)
                                     ((eq d11-guard :lt) -1)
                                     (t 1))))
                   (d11-bound (* d11-a (- d11-edge d11-b))))
              (if (eq d11-lower (= d11-a 1))
                  (setf d11-low (if d11-low (max d11-low d11-bound) d11-bound))
                  (setf d11-high (if d11-high (min d11-high d11-bound) d11-bound)))))
          (when d11-take
            (setf d11-a (* d11-sign d11-a)
                  d11-b (+ (* d11-sign d11-b) d11-offset))))))
    (values (+ (* d11-a d11-start) d11-b)
            d11-a d11-b d11-low d11-high)))
(with-open-file (d11-input (merge-pathnames "main11.txt" *load-truename*))
  (format t "Part 1: ~D~%" (d11-affine-path (d11-read-program d11-input) 2026)))
