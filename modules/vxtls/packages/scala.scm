;; Scala compiler packages sourced from the scala-guix submodule.

(define-module (vxtls packages scala)
  #:declarative? #f
  #:use-module (ice-9 ftw)
  #:use-module (guix packages)
  #:export (scala-2.11.0
            scala-2.11.1
            scala-2.11.2
            scala-2.11.3
            scala-2.11.4
            scala-2.11.5
            scala-2.11.6
            scala-2.11.7
            scala-2.11.8))

(define %scala-source-directory
  (string-append (dirname (current-filename)) "/scala/scala"))

(add-to-load-path %scala-source-directory)
(load (string-append %scala-source-directory "/scala-bootstrap.scm"))

(define-public scala-2.11.0
  (module-ref (resolve-interface '(scala-bootstrap)) 'scala-2.11.0))

(define-public scala-2.11.1
  (module-ref (resolve-interface '(scala-bootstrap)) 'scala-2.11.1))

(define-public scala-2.11.2
  (module-ref (resolve-interface '(scala-bootstrap)) 'scala-2.11.2))

(define-public scala-2.11.3
  (module-ref (resolve-interface '(scala-bootstrap)) 'scala-2.11.3))

(define-public scala-2.11.4
  (module-ref (resolve-interface '(scala-bootstrap)) 'scala-2.11.4))

(define-public scala-2.11.5
  (module-ref (resolve-interface '(scala-bootstrap)) 'scala-2.11.5))

(define-public scala-2.11.6
  (module-ref (resolve-interface '(scala-bootstrap)) 'scala-2.11.6))

(define-public scala-2.11.7
  (module-ref (resolve-interface '(scala-bootstrap)) 'scala-2.11.7))

(define-public scala-2.11.8
  (module-ref (resolve-interface '(scala-bootstrap)) 'scala-2.11.8))
