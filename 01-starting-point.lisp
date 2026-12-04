(defun top-three-product (ids)
  (let ((counts (make-hash-table))
        (ranked nil))
    (dolist (id ids)
      (incf (gethash id counts 0)))
    (maphash (lambda (id count)
               (push (cons id count) ranked))
             counts)
    (setf ranked (sort ranked #'> :key #'cdr))
    (reduce #'* (mapcar #'car (subseq ranked 0 3)))))

;(top-three-product
; '(57 57 55 57 76 78 57 45 43 78 43
;   76 43 78 57 45 57 76 43 43 76))

(format t "~a~%"
        (top-three-product
         '(57 57 55 57 76 78 57 45 43 78 43
           76 43 78 57 45 57 76 43 43 76)))

