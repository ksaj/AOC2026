(load (merge-pathnames "lib.lisp" *load-truename*)
      :verbose nil :print nil)

;; *--o--*--o--*--o--*

(defun d06-read-wires (d06-input)
  (let ((d06-wires (make-hash-table))
        (*read-eval* nil))
    (loop for d06-line = (read-line d06-input nil nil)
          while d06-line
          do (with-input-from-string
                 (d06-stream (substitute #\Space #\,
                               (substitute #\Space #\- d06-line)))
               (let ((d06-a (read d06-stream nil nil)))
                 (when d06-a
                   (setf (gethash d06-a d06-wires)
                         (gethash d06-a d06-wires 0))
                   (loop for d06-b = (read d06-stream nil nil)
                         while d06-b
                         do (setf (gethash d06-a d06-wires)
                                  (logior (gethash d06-a d06-wires 0)
                                          (ash 1 d06-b))
                                  (gethash d06-b d06-wires)
                                  (logior (gethash d06-b d06-wires 0)
                                          (ash 1 d06-a))))))))
    d06-wires))

(defun d06-centre (d06-wires)
  (let ((d06-survivors 0))
    (maphash (lambda (d06-id d06-neighbours)
               (declare (ignore d06-neighbours))
               (setf d06-survivors (logior d06-survivors (ash 1 d06-id))))
             d06-wires)
    (loop while (> (logcount d06-survivors) 1)
          do (let ((d06-inner
                     (loop for d06-id in (d05-bit-indices d06-survivors)
                           when (= 4 (logcount
                                      (logand d06-survivors
                                              (gethash d06-id d06-wires))))
                             sum (ash 1 d06-id))))
               (assert (and (plusp d06-inner) (/= d06-inner d06-survivors)))
               (setf d06-survivors d06-inner)))
    (assert (= 1 (logcount d06-survivors)))
    (first (d05-bit-indices d06-survivors))))

(with-open-file (d06-input
                 (merge-pathnames "main06.txt" *load-truename*))
  (format t "Part 1: ~a~%" (d06-centre (d06-read-wires d06-input))))

(finish-output *standard-output*)
