(load (merge-pathnames "lib.lisp" *load-truename*) :verbose nil :print nil)

;; Direction bits: north, east, south, west. Column stride matches print cost.
(defparameter d09-shapes #(5 10 6 12 3 9))
(defparameter d09-deltas #(-1 1000 1 -1000))
(defparameter d09-costs #(2 3 5 7 11 13))

(defun d09-read-board (d09-input)
  (let ((d09-rows (loop for d09-line = (read-line d09-input nil nil)
                        while d09-line collect d09-line)))
    (assert (and d09-rows (< (length d09-rows) 1000)
                 (plusp (length (first d09-rows)))
                 (every (lambda (d09-row)
                          (and (= (length d09-row) (length (first d09-rows)))
                               (every (lambda (d09-cell)
                                        (find d09-cell "#.|-F7LJ"))
                                      d09-row)))
                        d09-rows)))
    ;; The forest function has been turned ninety degrees.
    (let* ((d09-columns
             (loop for d09-x below (length (first d09-rows))
                   collect (map 'string (lambda (d09-row) (char d09-row d09-x))
                                d09-rows)))
           (d09-masks
             (map 'vector
                  (lambda (d09-character)
                    (loop for d09-column in d09-columns
                          for d09-x from 0
                          sum (ash (d03-row-mask d09-column d09-character)
                                   (* 1000 d09-x))))
                  "|-F7LJ."))
           (d09-damaged (aref d09-masks 6)))
      (map 'vector (lambda (d09-mask) (logior d09-mask d09-damaged))
           (subseq d09-masks 0 6)))))

(defun d09-neighbours (d09-domains d09-board d09-direction)
  (let ((d09-yes 0) (d09-no 0)
        (d09-opposite (mod (+ d09-direction 2) 4))
        (d09-shift (- (aref d09-deltas d09-direction))))
    (loop for d09-shape across d09-shapes
          for d09-mask across d09-domains
          do (if (logbitp d09-opposite d09-shape)
                 (setf d09-yes (logior d09-yes d09-mask))
                 (setf d09-no (logior d09-no d09-mask))))
    ;; An obstruction or missing neighbour permits only no connection.
    (values (logand d09-board (ash d09-yes d09-shift))
            (logand d09-board
                    (logior (ash d09-no d09-shift)
                            (lognot (ash d09-board d09-shift)))))))

(defun d09-repair (d09-domains)
  (let ((d09-board (reduce #'logior d09-domains :initial-value 0)))
    (loop
      (let ((d09-yes (make-array 4)) (d09-no (make-array 4)))
        (dotimes (d09-direction 4)
          (multiple-value-bind (d09-connected d09-disconnected)
              (d09-neighbours d09-domains d09-board d09-direction)
            (setf (aref d09-yes d09-direction) d09-connected
                  (aref d09-no d09-direction) d09-disconnected)))
        (let ((d09-next
                (map 'vector
                     (lambda (d09-shape d09-mask)
                       (dotimes (d09-direction 4 d09-mask)
                         (setf d09-mask
                               (logand d09-mask
                                       (aref (if (logbitp d09-direction d09-shape)
                                                 d09-yes d09-no)
                                             d09-direction)))))
                     d09-shapes d09-domains)))
          (assert (= d09-board (reduce #'logior d09-next :initial-value 0)))
          (when (equalp d09-next d09-domains)
            (return d09-next))
          (setf d09-domains d09-next))))))

(defun d09-print-time (d09-domains)
  (let ((d09-seen 0) (d09-multiple 0))
    (loop for d09-mask across d09-domains
          do (setf d09-multiple (logior d09-multiple (logand d09-seen d09-mask))
                   d09-seen (logior d09-seen d09-mask)))
    ;; Day 05's microwave is now involved in PCB printing.
    (loop for d09-mask across d09-domains
          for d09-cost across d09-costs
          for d09-unique = (logandc2 d09-mask d09-multiple)
          sum (* d09-cost (+ (d05-mask-sum d09-unique)
                             (logcount d09-unique))))))

(with-open-file (d09-input (merge-pathnames "main09.txt" *load-truename*))
  (format t "Part 1: ~d~%" (d09-print-time (d09-repair (d09-read-board d09-input)))))
(finish-output *standard-output*)
