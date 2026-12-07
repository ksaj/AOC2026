(load (merge-pathnames "lib.lisp" *load-truename*)
      :verbose nil :print nil)

;; *--o--*--o--*--o--*
;; The instructions are equations. X never needed an instruction of its own.

(defun d07-equations (d07-rules)
  (loop for d07-name in (sort (loop for d07-key being the hash-keys of d07-rules
                                   collect d07-key) #'string<)
        append
        (loop for (d07-kind d07-a d07-b) in (gethash d07-name d07-rules)
              collect
              (let ((d07-coeffs (make-hash-table :test #'equal))
                    (d07-rhs 0))
                (ecase d07-kind
                  (:at (setf (gethash d07-name d07-coeffs) 1
                             d07-rhs d07-a))
                  (:from (incf (gethash d07-name d07-coeffs 0))
                         (decf (gethash d07-b d07-coeffs 0))
                         (setf d07-rhs d07-a))
                  (:between (incf (gethash d07-name d07-coeffs 0) 2)
                            (decf (gethash d07-a d07-coeffs 0))
                            (decf (gethash d07-b d07-coeffs 0))))
                (dolist (d07-key (loop for d07-key being the hash-keys of d07-coeffs
                                      using (hash-value d07-value)
                                      when (zerop d07-value) collect d07-key))
                  (remhash d07-key d07-coeffs))
                (cons d07-rhs d07-coeffs)))))

(defun d07-isolate (d07-rules &optional (d07-target "X"))
  (let ((d07-rows (d07-equations d07-rules)))
    (loop
      ;; Discard tautologies; detect any contradiction encountered.
      (setf d07-rows
            (remove-if (lambda (d07-row)
                         (when (zerop (hash-table-count (cdr d07-row)))
                           (assert (zerop (car d07-row)))
                           t))
                       d07-rows))
      (assert d07-rows () "~a is not determined" d07-target)
      ;; Prefer the shortest remaining equation. Never eliminate X itself.
      (let* ((d07-pivot
               (reduce (lambda (d07-left d07-right)
                         (if (<= (hash-table-count (cdr d07-left))
                                 (hash-table-count (cdr d07-right)))
                             d07-left d07-right))
                       d07-rows))
             (d07-coeffs (cdr d07-pivot))
             (d07-variable
               (first (sort (loop for d07-key being the hash-keys of d07-coeffs
                                  unless (string= d07-key d07-target)
                                    collect d07-key) #'string<))))
        (unless d07-variable
          (return (/ (car d07-pivot) (gethash d07-target d07-coeffs))))
        (setf d07-rows (remove d07-pivot d07-rows :test #'eq :count 1))
        (dolist (d07-row d07-rows)
          (let* ((d07-other (cdr d07-row))
                 (d07-factor (/ (gethash d07-variable d07-other 0)
                                (gethash d07-variable d07-coeffs))))
            (unless (zerop d07-factor)
              (decf (car d07-row) (* d07-factor (car d07-pivot)))
              (maphash (lambda (d07-key d07-value)
                         (let ((d07-new (- (gethash d07-key d07-other 0)
                                           (* d07-factor d07-value))))
                           (if (zerop d07-new)
                               (remhash d07-key d07-other)
                               (setf (gethash d07-key d07-other) d07-new))))
                       d07-coeffs))))))))

(with-open-file (d07-input (merge-pathnames "main07.txt" *load-truename*))
  (let* ((d07-rules (d07-read-locations d07-input))
         (d07-shovel (d07-locate d07-rules))
         (d07-barrel (d07-isolate d07-rules)))
    (format t "Part 1: ~a,~a~%Part 2: ~a,~a~%"
            (realpart d07-shovel) (imagpart d07-shovel)
            (realpart d07-barrel) (imagpart d07-barrel))))

(finish-output *standard-output*)
