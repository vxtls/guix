# Guix Channel, Unofficial

An unofficial GNU Guix channel maintained primarily for personal use.

## Purpose

Some software projects involve complex build procedures, specialized toolchains, extensive dependency chains, and environment-specific configurations. These procedures are often documented as a series of manual build instructions.

This repository aims to express such build procedures as code using GNU Guix, following its principles of declarative package management, full source builds, and reproducibility.

The primary goal is to provide software that is not currently available in upstream Guix or may remain outside its official package collection.

## Principles and Maintenance

All packages are built entirely from source, with reproducibility pursued wherever possible. Buildability is the primary maintenance requirement, and package definitions and build logic are reviewed and tested on a best-effort basis, with AI assistance where appropriate. AI assistance may be used in developing package definitions and build infrastructure. Packages with particularly complex build logic, substantial AI-generated code, or code that has not yet been fully reviewed and refactored will be explicitly marked.

## License

This repository contains code under GPL-3.0-or-later and MITNC-1.0. Individual licensing terms are specified in the corresponding source files.

Third-party code and packaged software remain subject to their respective upstream licenses.
