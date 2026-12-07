(load (merge-pathnames "lib.lisp" *load-truename*)
      :verbose nil :print nil)

;; *--o--*--o--*--o--*

(defun d06-distances (d06-wires d06-start d06-targets)
  (let ((d06-seen (ash 1 d06-start))
        (d06-frontier (ash 1 d06-start))
        (d06-pending (reduce #'logior d06-targets
                             :key (lambda (d06-id) (ash 1 d06-id))
                             :initial-value 0))
        (d06-distances (make-hash-table)))
    (loop for d06-depth from 0
          while (plusp d06-pending)
          do (assert (plusp d06-frontier))
             (dolist (d06-id (d05-bit-indices
                               (logand d06-frontier d06-pending)))
               (setf (gethash d06-id d06-distances) d06-depth))
             (setf d06-pending (logandc2 d06-pending d06-frontier))
             (when (plusp d06-pending)
               (setf d06-frontier
                     (logandc2
                      (reduce #'logior (d05-bit-indices d06-frontier)
                              :key (lambda (d06-id)
                                     (gethash d06-id d06-wires))
                              :initial-value 0)
                      d06-seen)
                     d06-seen (logior d06-seen d06-frontier))))
    d06-distances))

(defun d06-locate (d06-wires &optional
                    (d06-anchors '(#c(47 30) #c(29 59) #c(56 35)))
                    (d06-target 2026))
  (let* ((d06-side (1- (isqrt (hash-table-count d06-wires))))
         (d06-corners (sort (loop for d06-id being the hash-keys of d06-wires
                                  using (hash-value d06-neighbours)
                                  when (= 2 (logcount d06-neighbours))
                                    collect d06-id) #'<))
         (d06-targets (list 1 2 3 d06-target))
         (d06-a (first d06-corners))
         (d06-da (d06-distances d06-wires d06-a
                                 (append d06-corners d06-targets)))
         (d06-b (find d06-side d06-corners
                      :key (lambda (d06-id) (gethash d06-id d06-da))))
         (d06-db (d06-distances d06-wires d06-b d06-targets))
         (d06-points
           (loop for d06-id in d06-targets
                 for d06-u = (gethash d06-id d06-da)
                 for d06-v = (gethash d06-id d06-db)
                 collect (complex (/ (+ (- d06-u d06-v) d06-side) 2)
                                  (/ (- (+ d06-u d06-v) d06-side) 2)))))
    (destructuring-bind (d06-p d06-q d06-r d06-tgt) d06-points
      (destructuring-bind (d06-x d06-y d06-z) d06-anchors
        (let ((d06-solutions
                (loop for d06-reflect in (list #'identity #'conjugate)
                      for d06-scale = (/ (- d06-y d06-x)
                                         (funcall d06-reflect (- d06-q d06-p)))
                      when (and (member d06-scale '(1 -1 #c(0 1) #c(0 -1))
                                        :test #'=)
                                (= d06-z (+ d06-x (* d06-scale
                                           (funcall d06-reflect (- d06-r d06-p))))))
                        collect (+ d06-x (* d06-scale
                                     (funcall d06-reflect (- d06-tgt d06-p)))))))
          (assert (= 1 (length d06-solutions)))
          (first d06-solutions))))))

(with-open-file (d06-input
                 (merge-pathnames "main06.txt" *load-truename*))
  (let* ((d06-wires (d06-read-wires d06-input))
         (d06-position (d06-locate d06-wires)))
    (format t "Part 1: ~a~%Part 2: ~a,~a~%"
            (d06-centre d06-wires)
            (realpart d06-position) (imagpart d06-position))))

(finish-output *standard-output*)
