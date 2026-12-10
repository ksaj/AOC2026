(load (merge-pathnames "lib.lisp" *load-truename*) :verbose nil :print nil)

;; *--o--*--o--*--o--*

(defun d10-read-regions (d10-input)
  (let ((d10-regions nil) (d10-rows nil))
    (loop for d10-line = (read-line d10-input nil nil)
          while d10-line
          do (if (zerop (length d10-line))
                 (when d10-rows
                   (push (nreverse d10-rows) d10-regions)
                   (setf d10-rows nil))
                 (push d10-line d10-rows)))
    (when d10-rows (push (nreverse d10-rows) d10-regions))
    (nreverse d10-regions)))

(defun d10-region-mask (d10-rows d10-character d10-stride)
  (loop for d10-row in d10-rows for d10-y from 0
        sum (ash (d03-row-mask d10-row d10-character)
                 (* d10-y d10-stride))))

;; Tree components, exactly one robot and one shelter apiece.
;; The route is what remains after the labyrinth is demolished.
(defun d10-minimum-moves (d10-rows)
  (let* ((d10-width (length (first d10-rows)))
         (d10-stride (1+ d10-width))
         (d10-robots (d10-region-mask d10-rows #\@ d10-stride))
         (d10-shelters (d10-region-mask d10-rows #\S d10-stride))
         (d10-ends (logior d10-robots d10-shelters))
         (d10-survivors (logior d10-ends
                         (d10-region-mask d10-rows #\. d10-stride))))
    (assert (every (lambda (d10-row) (= (length d10-row) d10-width)) d10-rows))
    (assert (= (logcount d10-robots) (logcount d10-shelters)))
    (loop
      (let* ((d10-a (ash d10-survivors 1))
             (d10-b (ash d10-survivors -1))
             (d10-c (ash d10-survivors d10-stride))
             (d10-d (ash d10-survivors (- d10-stride)))
             (d10-inner (logior (logand d10-a d10-b)
                                (logand d10-c d10-d)
                                (logand (logior d10-a d10-b)
                                        (logior d10-c d10-d))))
             (d10-next (logand d10-survivors (logior d10-ends d10-inner))))
        (when (= d10-next d10-survivors)
          (return (- (logcount d10-next) (logcount d10-robots))))
        (setf d10-survivors d10-next)))))
(with-open-file (d10-input (merge-pathnames "main10.txt" *load-truename*))
  (format t "Part 1: ~D~%"
          (reduce #'* (d10-read-regions d10-input) :key #'d10-minimum-moves)))
