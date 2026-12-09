(load (merge-pathnames "lib.lisp" *load-truename*) :verbose nil :print nil)

(defun d09-edges (d09-domains d09-direction)
  (let ((d09-yes 0) (d09-no 0))
    (loop for d09-shape across d09-shapes
          for d09-mask across d09-domains
          do (if (logbitp d09-direction d09-shape)
                 (setf d09-yes (logior d09-yes d09-mask))
                 (setf d09-no (logior d09-no d09-mask))))
    (values d09-yes (logandc2 d09-yes d09-no))))

;; Give the microwave one column at a time, not the entire circuit board.
(defun d09-column-indices (d09-mask)
  (loop for d09-base from 0 below (integer-length d09-mask) by 1000
        for d09-column = (ldb (byte 1000 d09-base) d09-mask)
        nconc (mapcar (lambda (d09-offset) (+ d09-base d09-offset))
                      (d05-bit-indices d09-column))))

(defun d09-root (d09-parent d09-id)
  (loop until (= d09-id (aref d09-parent d09-id))
        do (setf (aref d09-parent d09-id)
                 (aref d09-parent (aref d09-parent d09-id))
                 d09-id (aref d09-parent d09-id))
        finally (return d09-id)))

;; Required paths are contracted once. Their interiors need not be revisited.
(defun d09-connect (d09-parent d09-sizes d09-id d09-other d09-total)
  (let ((d09-a (d09-root d09-parent d09-id))
        (d09-b (d09-root d09-parent d09-other)))
    (if (= d09-a d09-b)
        (assert (= d09-total (aref d09-sizes d09-a)) ()
                "Premature compulsory circuit.")
        (progn
          (when (< (aref d09-sizes d09-a) (aref d09-sizes d09-b))
            (rotatef d09-a d09-b))
          (setf (aref d09-parent d09-b) d09-a)
          (incf (aref d09-sizes d09-a) (aref d09-sizes d09-b))))))

(defun d09-forbid-loops (d09-domains d09-parent d09-sizes d09-seen d09-total)
  (let ((d09-optional (make-array 4 :initial-element 0))
        (d09-blocked (make-array 4 :initial-element 0)))
    ;; Only newly compulsory edges can change the contracted graph.
    (dolist (d09-direction '(1 2))
      (multiple-value-bind (d09-yes d09-must)
          (d09-edges d09-domains d09-direction)
        (assert (= (aref d09-seen d09-direction)
                   (logand d09-must (aref d09-seen d09-direction))))
        (dolist (d09-id (d09-column-indices
                         (logandc2 d09-must (aref d09-seen d09-direction))))
          (d09-connect d09-parent d09-sizes d09-id
                       (+ d09-id (aref d09-deltas d09-direction)) d09-total))
        (setf (aref d09-seen d09-direction) d09-must
              (aref d09-optional d09-direction) (logandc2 d09-yes d09-must))))
    ;; Only undecided edges are candidates for exclusion.
    (dolist (d09-direction '(1 2))
      (let ((d09-opposite (mod (+ d09-direction 2) 4))
            (d09-delta (aref d09-deltas d09-direction)))
        (dolist (d09-id (d09-column-indices (aref d09-optional d09-direction)))
          (let* ((d09-other (+ d09-id d09-delta))
                 (d09-a (d09-root d09-parent d09-id))
                 (d09-b (d09-root d09-parent d09-other)))
            (when (and (= d09-a d09-b) (< (aref d09-sizes d09-a) d09-total))
              (setf (aref d09-blocked d09-direction)
                    (logior (aref d09-blocked d09-direction) (ash 1 d09-id))))))
        (setf (aref d09-blocked d09-opposite)
              (ash (aref d09-blocked d09-direction) d09-delta))))
    (map 'vector
         (lambda (d09-shape d09-mask)
           (dotimes (d09-direction 4 d09-mask)
             (when (logbitp d09-direction d09-shape)
               (setf d09-mask (logandc2 d09-mask (aref d09-blocked d09-direction))))))
         d09-shapes d09-domains)))

(defun d09-complete (d09-domains)
  (let* ((d09-board (reduce #'logior d09-domains :initial-value 0))
         (d09-total (logcount d09-board))
         (d09-length (integer-length d09-board))
         (d09-parent (make-array d09-length :element-type 'fixnum))
         (d09-sizes (make-array d09-length :element-type 'fixnum :initial-element 1))
         (d09-seen (make-array 4 :initial-element 0)))
    (dotimes (d09-id d09-length)
      (setf (aref d09-parent d09-id) d09-id))
    (loop
      (assert (= d09-board (reduce #'logior d09-domains :initial-value 0)))
      (setf d09-domains (d09-repair d09-domains))
      (let ((d09-next (d09-forbid-loops d09-domains d09-parent d09-sizes
                                       d09-seen d09-total)))
        (when (equalp d09-next d09-domains)
          (assert (= d09-total (reduce #'+ d09-domains :key #'logcount)) ()
                  "Deduction stalled before the board was fully repaired.")
          (assert (= d09-total
                     (aref d09-sizes
                           (d09-root d09-parent
                                     (1- (integer-length d09-board))))))
          (return d09-domains))
        (setf d09-domains d09-next)))))

;; The first printing estimate is already paid for. Sum only the new traces.
(defun d09-added-time (d09-part1 d09-full)
  (let ((d09-seen 0) (d09-multiple 0))
    (loop for d09-mask across d09-part1
          do (setf d09-multiple (logior d09-multiple (logand d09-seen d09-mask))
                   d09-seen (logior d09-seen d09-mask)))
    (loop for d09-mask across d09-full
          for d09-cost across d09-costs
          for d09-new = (logand d09-mask d09-multiple)
          sum (* d09-cost
                 (+ (logcount d09-new)
                    (loop for d09-base from 0 below (integer-length d09-new) by 1000
                          for d09-column = (ldb (byte 1000 d09-base) d09-new)
                          sum (+ (* d09-base (logcount d09-column))
                                 (d05-mask-sum d09-column))))))))

(with-open-file (d09-input (merge-pathnames "main09.txt" *load-truename*))
  (let* ((d09-part1 (d09-repair (d09-read-board d09-input)))
         (d09-time (d09-print-time d09-part1)))
    (format t "Part 1: ~d~%" d09-time)
    (finish-output *standard-output*)
    (format t "Part 2: ~d~%"
            (+ d09-time (d09-added-time d09-part1 (d09-complete d09-part1))))))
(finish-output *standard-output*)
