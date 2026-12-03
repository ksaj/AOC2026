(defun d01-top-three-product (d01-ids)
  (let ((d01-counts (make-hash-table))
        (d01-ranked nil))
    (dolist (d01-id d01-ids)
      (incf (gethash d01-id d01-counts 0)))
    (maphash (lambda (d01-id d01-count)
               (push (cons d01-id d01-count) d01-ranked))
             d01-counts)
    (setf d01-ranked (sort d01-ranked #'> :key #'cdr))
    (reduce #'* (mapcar #'car (subseq d01-ranked 0 3)))))

(format t "~a~%"
        (d01-top-three-product
         '(57 57 55 57 76 78 57 45 43 78 43
           76 43 78 57 45 57 76 43 43 76)))

