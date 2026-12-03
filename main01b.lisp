;; *--o--*--o--*--o--*

(defun d01-top-three-product (d01-input)
  (let ((d01-counts (make-hash-table))
        (d01-top (make-array 3 :initial-element '(nil . 0)))
        (*read-eval* nil))
    (loop for d01-id = (read d01-input nil nil)
          while d01-id
          do (incf (gethash d01-id d01-counts 0)))
    (assert (>= (hash-table-count d01-counts) 3))
    (maphash
     (lambda (d01-id d01-count)
       (let ((d01-entry (cons d01-id d01-count)))
         (dotimes (d01-i 3)
           (when (> (cdr d01-entry)
                    (cdr (aref d01-top d01-i)))
             (rotatef d01-entry (aref d01-top d01-i))))))
     d01-counts)
    (reduce #'* d01-top :key #'car)))

(with-open-file (d01-input
                 (merge-pathnames "main01.txt"
                                  (or *load-truename*
                                      *default-pathname-defaults*)))
  (format t "~a~%" (d01-top-three-product d01-input))
  (finish-output *standard-output*))
