(load (merge-pathnames "lib.lisp" *load-truename*) :verbose nil :print nil)

;; RLDU: a blocked instruction is a self-transition, including at a shelter.
;; Each independently enclosed maze is a finite automaton.
(defun d10-machines (d10-rows)
  (let* ((d10-width (length (first d10-rows)))
         (d10-stride (1+ d10-width))
         (d10-robots (d10-region-mask d10-rows #\@ d10-stride))
         (d10-shelters (d10-region-mask d10-rows #\S d10-stride))
         (d10-open (logior d10-robots d10-shelters
                           (d10-region-mask d10-rows #\. d10-stride)))
         (d10-shifts (vector 1 -1 d10-stride (- d10-stride)))
         (d10-covered 0))
    (prog1
        (coerce
         (loop for d10-start in (d05-bit-indices d10-robots)
               collect
               (let ((d10-ids (make-hash-table))
                     (d10-cells (make-array 0 :adjustable t :fill-pointer 0))
                     (d10-transitions (make-array 0 :adjustable t :fill-pointer 0))
                     (d10-goal nil))
                 (setf (gethash d10-start d10-ids) 0)
                 (vector-push-extend d10-start d10-cells)
                 (loop for d10-i from 0 while (< d10-i (length d10-cells))
                       do (let ((d10-cell (aref d10-cells d10-i)))
                          (assert (not (logbitp d10-cell d10-covered)))
                          (setf d10-covered (logior d10-covered (ash 1 d10-cell)))
                          (when (logbitp d10-cell d10-shelters)
                            (assert (null d10-goal))
                            (setf d10-goal d10-i))
                          (when (logbitp d10-cell d10-robots)
                            (assert (= d10-cell d10-start)))
                          (let ((d10-next (make-array 4)))
                            (dotimes (d10-d 4)
                              (let ((d10-p (+ d10-cell (aref d10-shifts d10-d))))
                                (setf (aref d10-next d10-d)
                                      (if (and (>= d10-p 0) (logbitp d10-p d10-open))
                                          (multiple-value-bind (d10-id d10-found)
                                              (gethash d10-p d10-ids)
                                            (if d10-found d10-id
                                                (setf (gethash d10-p d10-ids)
                                                      (vector-push-extend d10-p d10-cells))))
                                          d10-i))))
                            (vector-push-extend d10-next d10-transitions))))
                 (assert d10-goal)
                 (let ((d10-reverse (make-array (* 4 (length d10-cells))
                                                :initial-element nil)))
                   (dotimes (d10-i (length d10-cells))
                     (dotimes (d10-d 4)
                       (push d10-i (aref d10-reverse
                                        (+ (* 4 (aref (aref d10-transitions d10-i) d10-d))
                                           d10-d)))))
                   (vector d10-transitions d10-reverse d10-goal))))
         'vector)
      (assert (= d10-covered d10-open)))))

;; A projected joint state is a single mixed-radix integer.
;; The reverse transition is a Cartesian product of predecessor sets.
(defun d10-enqueue (d10-k d10-n d10-code d10-choices d10-multipliers
                    d10-dist d10-queue d10-tail d10-depth)
  (declare (type fixnum d10-k d10-n d10-code d10-tail d10-depth)
           (optimize (speed 3) (safety 1)))
  (if (= d10-k d10-n)
      (progn
        (when (zerop (aref d10-dist d10-code))
          (setf (aref d10-dist d10-code) d10-depth
                (aref d10-queue d10-tail) d10-code)
          (incf d10-tail))
        d10-tail)
      (dolist (d10-p (aref d10-choices d10-k) d10-tail)
        (setf d10-tail
              (d10-enqueue (1+ d10-k) d10-n
                           (+ d10-code (* d10-p (aref d10-multipliers d10-k)))
                           d10-choices d10-multipliers d10-dist d10-queue
                           d10-tail d10-depth)))))

(defun d10-projection (d10-machines &optional d10-all-distances)
  (declare (optimize (speed 3) (safety 1)))
  (let* ((d10-n (length d10-machines))
         (d10-sizes (map 'vector (lambda (d10-m) (length (aref d10-m 0))) d10-machines))
         (d10-multipliers (make-array d10-n))
         (d10-size 1) (d10-goal 0))
    (dotimes (d10-k d10-n)
      (setf (aref d10-multipliers d10-k) d10-size)
      (incf d10-goal (* d10-size (aref (aref d10-machines d10-k) 2)))
      (setf d10-size (* d10-size (aref d10-sizes d10-k))))
    (assert (and (typep d10-size 'fixnum) (< d10-size array-dimension-limit)
                 (< d10-size array-total-size-limit) (< d10-size (ash 1 32))))
    (let ((d10-dist (make-array d10-size :element-type '(unsigned-byte 32) :initial-element 0))
          (d10-queue (make-array d10-size :element-type '(unsigned-byte 32)))
          (d10-coordinates (make-array d10-n))
          (d10-choices (make-array d10-n))
          (d10-head 0) (d10-tail 1))
      ;; Zero is unseen; stored distances are actual distances plus one.
      (setf (aref d10-dist d10-goal) 1 (aref d10-queue 0) d10-goal)
      (loop while (and (< d10-head d10-tail)
                       (or d10-all-distances (zerop (aref d10-dist 0))))
            do (let* ((d10-code (aref d10-queue d10-head))
                      (d10-depth (1+ (aref d10-dist d10-code))))
                 (incf d10-head)
                 (dotimes (d10-k d10-n)
                   (multiple-value-bind (d10-q d10-r)
                       (floor d10-code (aref d10-sizes d10-k))
                     (setf (aref d10-coordinates d10-k) d10-r d10-code d10-q)))
                 (dotimes (d10-d 4)
                   (dotimes (d10-k d10-n)
                     (setf (aref d10-choices d10-k)
                           (aref (aref (aref d10-machines d10-k) 1)
                                 (+ (* 4 (aref d10-coordinates d10-k)) d10-d))))
                   (setf d10-tail
                         (d10-enqueue 0 d10-n 0 d10-choices d10-multipliers
                                      d10-dist d10-queue d10-tail d10-depth)))))
      (assert (plusp (aref d10-dist 0)) () "No common broadcast for this subset.")
      (if d10-all-distances
          d10-dist
          ;; Follow decreasing distances from the all-start state.
          (loop with d10-state = 0
                while (> (aref d10-dist d10-state) 1)
                collect
                (let ((d10-next-state nil) (d10-direction nil))
                  (dotimes (d10-d 4)
                    (let ((d10-next
                            (loop for d10-k below d10-n
                                  for d10-p = (mod (floor d10-state (aref d10-multipliers d10-k))
                                                   (aref d10-sizes d10-k))
                                  sum (* (aref d10-multipliers d10-k)
                                         (aref (aref (aref (aref d10-machines d10-k) 0) d10-p)
                                               d10-d)))))
                      (when (= (aref d10-dist d10-next) (1- (aref d10-dist d10-state)))
                        (setf d10-next-state d10-next d10-direction d10-d)
                        (return))))
                  (assert d10-next-state)
                  (setf d10-state d10-next-state)
                  d10-direction))))))

(defun d10-broadcast (d10-rows)
  (let* ((d10-machines (d10-machines d10-rows))
         (d10-distances (map 'vector (lambda (d10-m) (d10-projection (vector d10-m) t))
                             d10-machines))
         (d10-hardest 0))
    (dotimes (d10-i (length d10-machines))
      (when (> (aref (aref d10-distances d10-i) 0)
               (aref (aref d10-distances d10-hardest) 0))
        (setf d10-hardest d10-i)))
    ;; Solve only enough robots to certify the minimum for all of them.
    (loop with d10-subset = (list d10-hardest)
          do (let* ((d10-word (d10-projection
                               (map 'vector (lambda (d10-i) (aref d10-machines d10-i))
                                    d10-subset)))
                    (d10-failed nil) (d10-worst 0))
               (dotimes (d10-i (length d10-machines))
                 (let ((d10-position 0) (d10-m (aref d10-machines d10-i)))
                   (dolist (d10-d d10-word)
                     (setf d10-position (aref (aref (aref d10-m 0) d10-position) d10-d)))
                   (unless (= d10-position (aref d10-m 2))
                     (let ((d10-error (aref (aref d10-distances d10-i) d10-position)))
                       (when (>= d10-error d10-worst)
                         (setf d10-worst d10-error d10-failed d10-i))))))
               (unless d10-failed (return (length d10-word)))
               (assert (not (member d10-failed d10-subset)))
               (setf d10-subset (append d10-subset (list d10-failed)))))))

;; CLISP's byte-code compiler is helpful for the dense search loops.
(compile 'd10-enqueue)
(compile 'd10-projection)
(compile 'd10-broadcast)

(with-open-file (d10-input (merge-pathnames "main10.txt" *load-truename*))
  (let ((d10-regions (d10-read-regions d10-input)))
    (format t "Part 1: ~D~%" (reduce #'* d10-regions :key #'d10-minimum-moves))
    (finish-output)
    (format t "Part 2: ~D~%" (reduce #'* d10-regions :key #'d10-broadcast))))
