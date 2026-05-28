# Student Lab Manual

This directory contains a standalone `bookdown` project that turns the repository into a student-facing lab manual without modifying the existing course files.

## Build

From this directory, run:

```r
bookdown::render_book("index.Rmd", "bookdown::bs4_book")
```

or:

```sh
Rscript render.R
```

The rendered website will be written to `../lab-manual-site/`.
