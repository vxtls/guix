# Scala

The `scala/` directory is the pinned `scala-guix` Git submodule.

Package entry points are kept beside this directory:

- `../scala.scm` exports the complete Scala 2.11.0 through 2.11.8 compiler packages.
- `../scala-build-tools.scm` exports sbt and Zinc.
- Other ecosystem components use the `scala-xyz.scm` naming pattern.

## Why the patch set is large

Bootstrapping the early Scala compiler requires an unusually large patch set. The bootstrap chain is intended to compile the early Pico-written compiler sources with the Java 7 toolchain supplied by Guix IcedTea 7. Those compiler sources are not open source, so the original bootstrap environment cannot be reproduced as a normal source dependency. The patches reconstruct the missing build path, replace unavailable bootstrap inputs with source-built stages, and make each stage compile the next compiler.

The current `patches/` directory contains 504 patches. They were generated with LLM assistance and require human review. The current validation claim is limited to the documented packages completing their builds. It does not establish that the generated patches are free of compiler, runtime, or semantic bugs.

The earliest compiler stages have one narrow responsibility. They must produce the next compiler stage. A defect that does not prevent that self-hosting transition can remain in an early bootstrap artifact without being treated as a defect in the final compiler release.

## What the patches do

### Early bootstrap and compiler compatibility

The first numbered patches change the bootstrap mechanism itself. `0001` introduces a self-hosted JDK 7 toolchain, rewrites the bootstrap build flow, cleans generated outputs, and changes a large set of compiler and tool sources. `0002` adjusts constructor access, class-file foundation types, type-checker accessibility, and bootstrap test expectations.

The first compiler-source changes belong to the 1.1.0.x chain, not to the later 2.8 through 2.10 transitions. The chain is `1.0.0-b6 -> 1.1.0-b4 -> 1.1.0.5 -> 1.1.1.2 -> 1.1.1.3`. The `1.0.0-b6` recipe replaces the Pico Java compiler path with a self-hosting javac path. The `v1.1.1.3-bootstrap.patch` subject states the same transition explicitly by removing Pico and using the local Scala bootstrap compiler.

Those 1.1.0.x source changes are needed because the previous bootstrap compiler is the compiler that must parse and compile the next source tree. The early compiler rejects some comma-separated local definitions, cannot reliably access a package-private Java helper, and needs explicit visibility and constructor handling. JDK 7 also rejects `HashMap.Entry` because that nested type is not public. The patches split declarations, add a public `SearchResult.java`, use `java.util.Map.Entry`, and keep runtime type classes public. These edits make the next compiler buildable. They are not general semantic fixes for later Scala releases.

The following early patches make the old tool layout usable by the bootstrap compiler. They order library and tool builds, make tool sources use the already-built `scalac`, load bootstrap sources and libraries into the boot wrapper, and compile the old `scala4ant` tool with the correct compiler stage. Other patches split source constructs that the historical compiler or Java 7 compiler cannot parse safely, expose classes that later stages require, preserve runtime type classes, and guard optional tool moves.

### Scala 0.x through 2.7 bootstrap stages

The `way2scala` patches turn each historical stage into an explicit transition. They select the previous local compiler and libraries, target Java 7, use the configured shell, and keep the stage-specific Ant layout working. The `v2.0` through `v2.7` patches repeat that work for each incompatible build layout and compiler snapshot. They update boot classpaths, STARR libraries, generated sources, bridge builds, lazy code generation, pre-initialization, varargs, collection operations, and other compiler internals that changed between releases.

Several patches in this range are compatibility changes rather than packaging changes. The JDK 7 collection stubs use generic signatures expected by later sources. The deterministic timestamp patch removes build-clock values from generated metadata. The many `v2.7.7` and `v2.8-diverged` patches follow individual upstream transition commits because those commits change the bootstrap inputs and build graph independently.

### Scala 2.8 through 2.10 transition stages

The 2.8 and 2.9 patches keep the divergent bootstrap histories connected by replacing precompiled STARR inputs with the local compiler and by changing Ant classpaths and generated metadata for each transition. The 2.10 patch series is even more granular because the milestone and transition snapshots have different compiler, library, reflection, and tool layouts.

The 2.10 patches therefore cover local STARR selection, compiler and library compatibility, transition build files, Partest arguments, JDK 7 reflection ordering, and classloader re-entry. They are stage-specific changes that let one source-built snapshot compile the next one. They do not represent a single general compatibility layer.

### Scala 2.11 bootstrap and release stages

The 2.11 patches connect the M1 through RC1 stages and the later release stages to source-built local inputs. They stage Scala XML, parser combinators, Partest, ScalaCheck, test-interface, Scalap, JLine, and related jars into the Ant build instead of relying on binary bootstrap files. The check phases compare quick and strap class files for the compiler, library, and reflection components where the recipe enables that stability check.

The 2.11 release patches also adapt the release build metadata, JDK 7 compiler arguments, module staging, and test harness behavior for each release. The exported Scala 2.11.0 through 2.11.8 packages are assembled from these successive bootstrap definitions.

### Tests and supporting Java dependencies

Partest patches repair jar discovery, JDK 7 compiler arguments, output comparison, stale presentation files, classloader re-entry, and instrumentation behavior. Some historical tests are disabled when they assert an obsolete compiler contract, depend on JDK-specific reflection order, or require unavailable release-only artifacts. The known sbt test exceptions are recorded in `sbt-test-failures.md`.

The dependency patches apply the same approach to Ant, Maven, JUnit, ASM, Hamcrest, Plexus, OSGi, ScalaCheck, Specs2, Scalaz, and sbt. They fix JDK 7 API differences, restore source-generated descriptors, stage exact POMs and jars at local coordinates, replace release-only plugins, and keep test fixtures tied to the source-built dependency versions.

### Offline and reproducible builds

The source definitions use `url-fetch` and `git-fetch` for fixed inputs before the build starts. The build phases contain no direct `curl`, `wget`, or Git network command. Offline patches remove remote resolvers, release uploads, documentation deployment, signing, remote Javadoc work, and release plugins from the build paths. Maven is replaced with an offline variant, sbt tests use staged local Ivy or Maven repositories, and local publication remains available for downstream bootstrap stages.

This is a static audit of the current recipes and patches. Builds should run in the standard Guix build sandbox without `--network`. Missing inputs are expected to fail the build rather than trigger an undeclared fetch. The audit does not claim that arbitrary upstream test code can never attempt a network operation outside the patched build paths.

The submodule is kept at its recorded Git revision so updates remain explicit and reviewable.
