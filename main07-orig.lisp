;; *--o--*--o--*--o--*

(defun d07-words (d07-line)
  (loop with d07-start = 0
        for d07-end = (position #\Space d07-line :start d07-start)
        collect (subseq d07-line d07-start d07-end)
        while d07-end
        do (setf d07-start (1+ d07-end))))

(defun d07-complex (d07-pair)
  (let ((d07-comma (position #\, d07-pair)))
    (complex (parse-integer d07-pair :end d07-comma)
             (parse-integer d07-pair :start (1+ d07-comma)))))

(defun d07-read-locations (d07-input)
  (let ((d07-rules (make-hash-table :test #'equal)))
    (loop for d07-line = (read-line d07-input nil nil)
          while d07-line
          unless (zerop (length d07-line))
            do (destructuring-bind (d07-name d07-is &rest d07-parts)
                   (d07-words d07-line)
                 (assert (string= d07-is "is"))
                 (push (cond ((string= (first d07-parts) "at")
                              (list :at (d07-complex (second d07-parts))))
                             ((string= (first d07-parts) "between")
                              (list :between (second d07-parts)
                                    (fourth d07-parts)))
                             (t (list :from (d07-complex (first d07-parts))
                                      (third d07-parts))))
                       (gethash d07-name d07-rules))))
    d07-rules))

;; Why calculate a location when all you need is its weight?
(defun d07-affine (d07-rules d07-target)
  (let ((d07-weights (make-hash-table :test #'equal))
        (d07-offset 0))
    (labels ((d07-walk (d07-name d07-weight d07-path)
               (assert (not (member d07-name d07-path :test #'equal)))
               (let ((d07-definitions (gethash d07-name d07-rules)))
                 (assert (= 1 (length d07-definitions)) ()
                         "Expected one definition for ~a" d07-name)
                 (destructuring-bind (d07-kind d07-a &optional d07-b)
                     (first d07-definitions)
                   (ecase d07-kind
                     (:at (incf (gethash d07-name d07-weights 0)
                                d07-weight))
                     (:from (incf d07-offset (* d07-weight d07-a))
                            (d07-walk d07-b d07-weight
                                      (cons d07-name d07-path)))
                     (:between (d07-walk d07-a (/ d07-weight 2)
                                         (cons d07-name d07-path))
                               (d07-walk d07-b (/ d07-weight 2)
                                         (cons d07-name d07-path))))))))
      (d07-walk d07-target 1 nil))
    (values d07-weights d07-offset)))

(defun d07-locate (d07-rules &optional (d07-target "SHOVEL"))
  (multiple-value-bind (d07-weights d07-offset)
      (d07-affine d07-rules d07-target)
    (+ d07-offset
       (loop for d07-name being the hash-keys of d07-weights
             using (hash-value d07-weight)
             sum (* d07-weight
                    (second (first (gethash d07-name d07-rules))))))))

(with-open-file (d07-input (merge-pathnames "main07.txt" *load-truename*))
  (let ((d07-position (d07-locate (d07-read-locations d07-input))))
    (format t "Part 1: ~a,~a~%"
            (realpart d07-position) (imagpart d07-position))))

(finish-output *standard-output*)
