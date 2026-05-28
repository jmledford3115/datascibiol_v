render_lab_sections <- function(sections, heading_level = 2, envir = parent.frame()) {
  strip_yaml_front_matter_local <- function(lines) {
    if (length(lines) < 2 || !identical(trimws(lines[[1]]), "---")) {
      return(lines)
    }

    end_idx <- which(trimws(lines[-1]) == "---")[1]
    if (is.na(end_idx)) {
      return(lines)
    }

    lines[-seq_len(end_idx + 1)]
  }

  rewrite_include_graphics_path_local <- function(line, week_dir) {
    for (asset_dir in c("images", "data", "resources")) {
      line <- gsub(
        paste0('include_graphics\\("', asset_dir, "/"),
        sprintf('include_graphics("../%s/%s/', week_dir, asset_dir),
        line
      )
      line <- gsub(
        paste0("include_graphics\\('", asset_dir, "/"),
        sprintf("include_graphics('../%s/%s/", week_dir, asset_dir),
        line
      )
    }

    line
  }

  rewrite_markdown_asset_paths_local <- function(line, week_dir) {
    for (asset_dir in c("images", "data", "resources")) {
      line <- gsub(
        paste0("\\]\\(", asset_dir, "/"),
        sprintf('](../%s/%s/', week_dir, asset_dir),
        line
      )
      line <- gsub(
        paste0('src="', asset_dir, "/"),
        sprintf('src="../%s/%s/', week_dir, asset_dir),
        line
      )
      line <- gsub(
        paste0('href="', asset_dir, "/"),
        sprintf('href="../%s/%s/', week_dir, asset_dir),
        line
      )
    }

    line
  }

  shift_markdown_heading_local <- function(line, heading_shift) {
    if (!grepl("^#{1,5}\\s+", line)) {
      return(line)
    }

    sub(
      "^(#{1,5})(\\s+)",
      paste0("\\1", strrep("#", heading_shift), "\\2"),
      line
    )
  }

  transform_lab_lines_local <- function(lines, week_dir, heading_shift = 1) {
    lines <- strip_yaml_front_matter_local(lines)

    while (length(lines) > 0 && trimws(lines[[1]]) == "") {
      lines <- lines[-1]
    }

    in_code_block <- FALSE

    vapply(lines, function(line) {
      if (grepl("^```", line)) {
        in_code_block <<- !in_code_block
        return(line)
      }

      line <- rewrite_include_graphics_path_local(line, week_dir)

      if (!in_code_block) {
        line <- rewrite_markdown_asset_paths_local(line, week_dir)
        line <- shift_markdown_heading_local(line, heading_shift)
      }

      line
    }, character(1))
  }

  render_lab_source_local <- function(path, heading_shift = 1) {
    abs_path <- normalizePath(path, mustWork = TRUE)
    week_dir <- basename(dirname(abs_path))
    lines <- readLines(abs_path, warn = FALSE)
    transformed <- transform_lab_lines_local(lines, week_dir, heading_shift = heading_shift)
    old_root_dir <- knitr::opts_knit$get("root.dir")
    knitr::opts_knit$set(root.dir = dirname(abs_path))
    on.exit(knitr::opts_knit$set(root.dir = old_root_dir), add = TRUE)

    output <- withr::with_dir(
      dirname(abs_path),
      knitr::knit_child(text = transformed, envir = envir, quiet = TRUE)
    )

    paste(output, collapse = "\n")
  }

  prefix <- strrep("#", heading_level)

  for (title in names(sections)) {
    cat("\n", prefix, " ", title, "\n\n", sep = "")
    cat(render_lab_source_local(sections[[title]]), sep = "\n")
    cat("\n")
  }
}
