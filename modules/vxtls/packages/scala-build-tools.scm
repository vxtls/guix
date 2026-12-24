;; Scala build tools sourced from the scala-guix submodule.

(define-module (vxtls packages scala-build-tools)
  #:declarative? #f
  #:use-module (ice-9 ftw)
  #:use-module (guix packages))

(define %scala-source-directory
  (string-append (dirname (current-filename)) "/scala/scala"))

(add-to-load-path %scala-source-directory)
(load (string-append %scala-source-directory "/sbt.scm"))
(load (string-append %scala-source-directory "/scala-build.scm"))

(define-public sbt-0.13.18
  (module-ref (resolve-interface '(sbt)) 'sbt-0.13.18))

(define-public zinc-0.3.15
  (module-ref (resolve-interface '(scala-build)) 'zinc-0.3.15))
