;; Scala compiler packages sourced from the scala-guix submodule.

(define-module (vxtls packages scala)
  #:declarative? #f
  #:use-module (ice-9 ftw))

(define %scala-source-directory
  (let ((file (or (current-filename)
                  (search-path %load-path "vxtls/packages/scala.scm"))))
    (string-append (dirname file) "/scala/scala")))

(define %scala-bootstrap-module
  (let ((entry (string-append %scala-source-directory "/scala-bootstrap.scm")))
    ;; Guix pulls the channel without its private Git submodule.
    (and (file-exists? entry)
         (begin
           (add-to-load-path %scala-source-directory)
           (load entry)
           (resolve-interface '(scala-bootstrap))))))

(define (scala-compiler name)
  (and %scala-bootstrap-module (module-ref %scala-bootstrap-module name)))

(define-public scala-2.11.0 (scala-compiler 'scala-2.11.0))
(define-public scala-2.11.1 (scala-compiler 'scala-2.11.1))
(define-public scala-2.11.2 (scala-compiler 'scala-2.11.2))
(define-public scala-2.11.3 (scala-compiler 'scala-2.11.3))
(define-public scala-2.11.4 (scala-compiler 'scala-2.11.4))
(define-public scala-2.11.5 (scala-compiler 'scala-2.11.5))
(define-public scala-2.11.6 (scala-compiler 'scala-2.11.6))
(define-public scala-2.11.7 (scala-compiler 'scala-2.11.7))
(define-public scala-2.11.8 (scala-compiler 'scala-2.11.8))
