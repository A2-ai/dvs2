# ---- AUTO-GENERATED FILE - DO NOT EDIT ----
# miniextendr-api 0.1.0 | fnv1a-64 of the normalized lines below: e6b54673d5016f73
# Rebuild the package to regenerate these wrappers.
# nolint start
# nocov start

.miniextendr_namespace <- base::environment()

# Internal helper for signalling a tagged Rust condition in R.
.miniextendr_raise_condition <- function(.val, .call_default) {
  .cond <- function(.v) {
    if (inherits(.v$error, "condition")) return(.v$error)
    .msg <- .v$error
    .call <- if (isFALSE(.v$call)) NULL else if (is.null(.v$call)) .call_default else .v$call
    if (is.environment(.call)) .call <- .miniextendr_frame_call(.call)
    if (identical(.v$kind, "none_err") && is.call(.call) && isTRUE(attr(.v, ".mx_method_none", exact = TRUE))) {
      .method <- sys.parent(2L)
      if (.method > 0L && inherits(sys.function(.method), "S7_method") && identical(.call, sys.call(.method))) {
        .generic <- sys.parents()[[.method]]
        if (.generic > 0L && inherits(sys.function(.generic), "S7_generic")) .call <- sys.call(.generic)
      }
      .entry <- .call[[1L]]
      if (identical(.entry, quote(`<-`)) && length(.call) == 3L && is.call(.call[[2L]]) && is.symbol(.call[[2L]][[1L]])) {
        .entry <- paste0(as.character(.call[[2L]][[1L]]), "<-")
      }
      if (is.call(.entry) && length(.entry) == 3L && is.symbol(.entry[[1L]]) &&
          as.character(.entry[[1L]]) %in% c("$", "::", ":::")) .entry <- .entry[[3L]]
      if ((is.symbol(.entry) || is.character(.entry) && length(.entry) == 1L) && !identical(.entry, quote(.Call))) {
        .msg <- paste0("`", as.character(.entry), "()` returned no value")
      }
    }
    .class <- .v$class
    .at <- match(".miniextendr_conversion_error_class", .class)
    if (!is.na(.at)) {
      .class <- unique(append(.class[-.at], get0(".miniextendr_conversion_error_class", ifnotfound = NULL), after = .at - 1L))
    }
    .data <- .v$data
    if (is.list(.data) && !is.null(.data[[".mx_parent", exact = TRUE]])) {
      .parent <- .cond(.data[[".mx_parent", exact = TRUE]])
      .data[[".mx_parent"]] <- NULL
      .data[["parent"]] <- .parent
    }
    if (is.list(.data) && !is.null(.data[[".mx_errors", exact = TRUE]])) {
      .errors <- lapply(.data[[".mx_errors", exact = TRUE]], function(.e) {
        .e$condition <- .cond(.e$condition)
        .e
      })
      .data[[".mx_errors"]] <- NULL
      .data[["errors"]] <- .errors
    }
    .cond_fields <- function(base) {
      if (is.null(.data) || !is.list(.data) || is.null(names(.data))) {
        base
      } else {
        utils::modifyList(base, .data, keep.null = TRUE)
      }
    }
    switch(.v$kind,
      warning = structure(.cond_fields(list(message = .msg, call = .call, kind = "warning")),
        class = c(.class, "rust_warning", "simpleWarning", "warning", "condition")),
      message = structure(.cond_fields(list(message = paste0(.msg, "\n"), call = NULL, kind = "message")),
        class = c(.class, "rust_message", "simpleMessage", "message", "condition")),
      condition = structure(.cond_fields(list(message = .msg, call = .call, kind = "condition")),
        class = c(.class, "rust_condition", "simpleCondition", "condition")),
      panic = structure(list(message = .msg, call = .call, kind = "panic"),
        class = c("rust_error", "simpleError", "error", "condition")),
      structure(.cond_fields(list(message = .msg, call = .call, kind = .v$kind)),
        class = c(.class, "rust_error", "simpleError", "error", "condition")))
  }
  .c <- .cond(.val)
  switch(.val$kind,
    warning = warning(.c),
    message = message(.c),
    condition = signalCondition(.c),
    stop(.c)
  )
  invisible(NULL)
}

# Internal helper for recovering the generic call from an S3 method frame.
.miniextendr_frame_call <- function(env) {
  frames <- sys.frames()
  i <- length(frames)
  while (i > 0L && !identical(frames[[i]], env)) i <- i - 1L
  if (i == 0L) return(NULL)
  call <- sys.call(i)
  generic <- env[[".Generic"]]
  if (is.null(generic) && length(call) == 3L && identical(call[[2L]], quote(deparse.level)) && identical(call[[3L]], quote(...))) {
    bind <- if (identical(call[[1L]], quote(rbind))) base::rbind else if (identical(call[[1L]], quote(cbind))) base::cbind
    p <- sys.parents()[[i]]
    if (!is.null(bind) && p > 0L && identical(sys.function(p), bind)) {
      user <- sys.call(p)
      user[[1L]] <- call[[1L]]
      return(user)
    }
  }
  if (!is.character(generic) || length(generic) != 1L) return(call)
  if (length(call) > 1L && identical(call[[2L]], quote(`*tmp*`))) {
    call[[2L]] <- as.name(names(formals(sys.function(i)))[[1L]])
  }
  if (!endsWith(generic, "<-")) {
    call[[1L]] <- as.name(generic)
    return(call)
  }
  call$value <- NULL
  call[[1L]] <- as.name(substr(generic, 1L, nchar(generic) - 2L))
  call("<-", call, quote(value))
}

.miniextendr_value <- function(.val, .call_default) {
  if (isTRUE(attr(.val, "__rust_condition__"))) .miniextendr_raise_condition(.val, .call_default) else .val
}

# Internal helper for resolving the call supplied to a wrapper.
.miniextendr_caller_call <- function(call = NULL, own = FALSE) {
  wrapper <- sys.parent(1L)
  if (is.environment(call)) {
    frames <- sys.frames()
    i <- match(TRUE, vapply(frames, identical, NA, call))
    if (!is.na(i) && typeof(sys.function(i)) == "closure") return(sys.call(i))
  } else if (is.call(call)) {
    return(call)
  } else if (!is.null(call)) {
    .miniextendr_arg_error(".call", "must be NULL, an environment or a call", sys.call(wrapper))
  }
  if (!own) {
    parent <- sys.parent(2L)
    if (parent > 0L && typeof(sys.function(parent)) == "closure") return(sys.call(parent))
  }
  call <- sys.call(wrapper)
  call$.call <- NULL
  call
}

# Internal helper for binding a method to its receiver.
.miniextendr_env_method <- function(self, name, methods) {
  obj <- methods[[name]]
  if (is.environment(obj)) {
    bound <- new.env(parent = emptyenv())
    for (method_name in names(obj)) {
      method <- obj[[method_name]]
      if (is.function(method)) {
        if (isTRUE(attr(method, ".__mx_instance__"))) {
          local({
            m <- method
            bound[[method_name]] <<- function(...) m(self, ...)
          })
        } else {
          bound[[method_name]] <- method
        }
      }
    }
    bound
  } else if (is.null(obj)) {
    matches <- list()
    for (ns_name in names(methods)) {
      ns <- methods[[ns_name]]
      if (is.environment(ns) && exists(name, envir = ns, inherits = FALSE)) {
        method <- ns[[name]]
        if (is.function(method)) matches[[ns_name]] <- method
      }
    }
    if (!length(matches)) return(NULL)
    if (length(matches) > 1L) {
      traits <- sort(names(matches))
      stop(errorCondition(
        sprintf("Method '%s' is provided by multiple traits (%s). Use obj$Trait to select a trait explicitly.", name, paste(traits, collapse = ", ")),
        class = "miniextendr_ambiguous_method", method = name, traits = traits,
        call = .miniextendr_frame_call(parent.frame())
      ))
    }
    m <- matches[[1L]]
    if (isTRUE(attr(m, ".__mx_instance__"))) {
      s <- self
      function(...) m(s, ...)
    } else {
      m
    }
  } else {
    environment(obj) <- list2env(list(.mx_self = self), parent = environment(obj))
    obj
  }
}

# Internal helper for reporting unused arguments in `...` without forcing them.
.miniextendr_check_dots <- function(names, n, formals, allow = character(), forward = FALSE, class = character(), call = sys.call(-1L)) {
  if (is.null(names)) names <- character(n)
  names[is.na(names)] <- ""
  unnamed <- !nzchar(names)
  bad <- !unnamed & !(names %in% allow)
  if (!forward) bad <- bad | (unnamed & cumsum(unnamed) > length(setdiff(allow, names)))
  bad <- which(bad)
  if (!length(bad)) return(invisible())
  if (is.environment(call)) call <- .miniextendr_frame_call(call)
  candidates <- c(formals, allow)
  distance <- function(a, b) {
    a <- strsplit(a, "", fixed = TRUE)[[1L]]
    b <- strsplit(b, "", fixed = TRUE)[[1L]]
    d <- matrix(0L, length(a) + 1L, length(b) + 1L)
    d[, 1L] <- seq.int(0L, length(a))
    d[1L, ] <- seq.int(0L, length(b))
    for (i in seq_along(a)) for (j in seq_along(b)) {
      d[i + 1L, j + 1L] <- min(d[i, j + 1L] + 1L, d[i + 1L, j] + 1L, d[i, j] + (a[[i]] != b[[j]]))
      if (i > 1L && j > 1L && a[[i]] == b[[j - 1L]] && a[[i - 1L]] == b[[j]]) {
        d[i + 1L, j + 1L] <- min(d[i + 1L, j + 1L], d[i - 1L, j - 1L] + 1L)
      }
    }
    d[[length(a) + 1L, length(b) + 1L]]
  }
  suggest <- function(name) {
    if (!nzchar(name) || !length(candidates)) return(NA_character_)
    prefixed <- candidates[startsWith(candidates, name)]
    if (length(prefixed) == 1L) return(prefixed)
    edits <- vapply(candidates, distance, 0L, b = name, USE.NAMES = FALSE)
    best <- which(edits == min(edits) & edits <= max(1L, nchar(name) %/% 3L) & edits < nchar(name))
    if (length(best)) candidates[[best[[1L]]]] else NA_character_
  }
  unnamed <- !nzchar(names[bad])
  argument <- ifelse(unnamed, paste0("..", bad), names[bad])
  suggestion <- vapply(names[bad], suggest, "", USE.NAMES = FALSE)
  what <- sprintf("'%s'%s", argument, ifelse(unnamed, " (unnamed)", ""))
  hint <- !is.na(suggestion)
  what[hint] <- sprintf("%s (did you mean '%s'?)", what[hint], suggestion[hint])
  message <- sprintf("unused argument%s %s", if (length(bad) > 1L) "s" else "", paste(what, collapse = ", "))
  stop(structure(
    list(message = message, call = call, kind = "conversion", param = "...", argument = argument, suggestion = suggestion),
    class = unique(c(class, "miniextendr_error_unused_argument", .miniextendr_conversion_error_class, "rust_error", "simpleError", "error", "condition"))
  ))
}

# Internal helper for raising a type or value error on a named argument.
.miniextendr_arg_error <- function(param, what, call = sys.call(-1L), message = sprintf("'%s' %s", param, what), index = NULL) {
  if (is.environment(call)) call <- .miniextendr_frame_call(call)
  fields <- list(message = message, call = call, kind = "conversion", param = param)
  if (length(index)) fields$index <- unname(index)
  stop(structure(
    fields,
    class = c(.miniextendr_conversion_error_class, "rust_error", "simpleError", "error", "condition")
  ))
}

# Internal helper for matching every choice and reporting the first invalid element.
.miniextendr_match_arg_several <- function(arg, choices, arg_name, call = sys.call(-1L), aliases = NULL, listed = "") {
  if (is.null(arg)) return(choices)
  if (is.factor(arg)) arg <- as.character(arg)
  if (!is.character(arg)) .miniextendr_arg_error(arg_name, if (is.atomic(arg) && anyNA(arg)) "must not be NA" else "must be NULL or a character vector", call)
  if (length(arg) == 0L) .miniextendr_arg_error(arg_name, "must be of length >= 1", call)
  if (!is.null(aliases)) {
    a <- match(arg, names(aliases))
    arg[!is.na(a)] <- aliases[a[!is.na(a)]]
  }
  i <- pmatch(arg, choices, nomatch = 0L, duplicates.ok = TRUE)
  bad <- which(is.na(i) | i == 0L)
  if (anyNA(arg[bad])) .miniextendr_arg_error(arg_name, "must not be NA", call, index = bad)
  if (length(bad)) {
    .miniextendr_arg_error(arg_name, sprintf("element %d (\"%s\") should be one of %s%s", bad[[1L]], arg[[bad[[1L]]]], paste(dQuote(choices, FALSE), collapse = ", "), listed), call, index = bad)
  }
  choices[i]
}

# Internal helper for matching one choice and attributing errors to the wrapper.
.miniextendr_match_arg <- function(arg, choices, arg_name, call = sys.call(-1L), aliases = NULL, listed = "") {
  if (is.null(arg)) return(choices[[1L]])
  if (is.factor(arg)) arg <- as.character(arg)
  if (!is.character(arg)) .miniextendr_arg_error(arg_name, if (is.atomic(arg) && anyNA(arg)) "must not be NA" else "must be NULL or a character vector", call)
  if (identical(arg, choices)) return(arg[[1L]])
  if (length(arg) != 1L) .miniextendr_arg_error(arg_name, if (anyNA(arg) && !pmatch(NA_character_, choices, nomatch = 0L)) "must not be NA" else "must be of length 1", call)
  if (!is.null(aliases) && !is.na(a <- match(arg, names(aliases)))) return(aliases[[a]])
  i <- pmatch(arg, choices, nomatch = 0L, duplicates.ok = TRUE)
  if (is.na(i) || i == 0L) {
    if (is.na(arg)) .miniextendr_arg_error(arg_name, "must not be NA", call)
    .miniextendr_arg_error(arg_name, sprintf("should be one of %s%s", paste(dQuote(choices, FALSE), collapse = ", "), listed), call)
  }
  choices[[i]]
}

# Package classes prepended to argument errors.
.miniextendr_conversion_error_class <- c("dvs_error_argument", "dvs_error")

# Generated from Rust impl `ProgressBarCallback` (lib.rs:115:6)
#' @title ProgressBarCallback Class
#' @name ProgressBarCallback
#' @rdname ProgressBarCallback
#' @keywords internal
ProgressBarCallback <- new.env(parent = emptyenv())

# ProgressBarCallback::new (lib.rs:117:12)
#' @description \code{ProgressBarCallback$new()}: Create a progress callback handle (signals that progress should be shown).
#' @name ProgressBarCallback$new
#' @rdname ProgressBarCallback
ProgressBarCallback$new <- function() {
  .val <- .Call(C_dvs_ProgressBarCallback__new, .call = sys.call())
  if (inherits(.val, "rust_condition_value") && isTRUE(attr(.val, "__rust_condition__"))) return(.miniextendr_raise_condition(.val, sys.call()))
  self <- .val
  class(self) <- "ProgressBarCallback"
  self
}

#' @export
`$.ProgressBarCallback` <- function(self, name) {
  .miniextendr_env_method(self, name, ProgressBarCallback)
}
#' @export
`[[.ProgressBarCallback` <- function(self, name, ..., exact = TRUE) {
  if (...length()) .miniextendr_check_dots(...names(), ...length(), c("self", "name", "exact"), call = environment())
  .miniextendr_env_method(self, name, ProgressBarCallback)
}

# Generated from Rust fn `dvs_init` (lib.rs:161:15)
#' @title Initialize a DVS repository in the given directory
#' @description
#' Creates the `.dvs` metadata folder and configures storage for versioned files.
#' @param storage_path Path to the storage directory where file contents are kept.
#' @param root_dir Repository root directory. Defaults to the current working directory.
#' @param group Unix group name to set on stored files for shared access.
#'   `NULL` uses your primary group.
#' @param metadata_folder_name Name of the metadata folder. Defaults to `.dvs`.
#' @param compression Compression method for stored files. One of `"zstd"`
#'   (default) or `"none"`.
#' @return A single-row data frame describing the resulting configuration:
#'   `compression`, `metadata_folder_name`, `backend_path`, `backend_group`.
#'   An optional config field that was not set comes back as `NA`.
#' @keywords internal
#' @param .call The call conditions from this function report: \code{NULL} (the default) for the calling function's call, a frame such as \code{parent.frame()} for the call of the function owning that frame, or a call object. Pass it by name.
dvs_init_impl <- function(storage_path, root_dir = NULL, group = NULL, metadata_folder_name = NULL, compression = c("zstd", "none"), .call = NULL) {
  .mx_call <- .miniextendr_caller_call(.call)
  if (!isTRUE(!anyNA(storage_path))) .miniextendr_arg_error("storage_path", "must not be NA", .mx_call)
  if (!is.character(storage_path)) .miniextendr_arg_error("storage_path", "must be character", .mx_call)
  if (!isTRUE(length(storage_path) == 1L)) .miniextendr_arg_error("storage_path", "must have length 1", .mx_call)
  if (!is.null(root_dir)) {
    if (!isTRUE(!anyNA(root_dir))) .miniextendr_arg_error("root_dir", "must not be NA", .mx_call)
    if (!isTRUE((is.logical(root_dir) && length(root_dir) == 1L && is.na(root_dir)) || is.character(root_dir))) .miniextendr_arg_error("root_dir", "must be NULL or character", .mx_call)
    if (!isTRUE((is.logical(root_dir) && length(root_dir) == 1L && is.na(root_dir)) || length(root_dir) == 1L)) .miniextendr_arg_error("root_dir", "must be NULL or have length 1", .mx_call)
  }
  if (!is.null(group)) {
    if (!isTRUE(!anyNA(group))) .miniextendr_arg_error("group", "must not be NA", .mx_call)
    if (!isTRUE((is.logical(group) && length(group) == 1L && is.na(group)) || is.character(group))) .miniextendr_arg_error("group", "must be NULL or character", .mx_call)
    if (!isTRUE((is.logical(group) && length(group) == 1L && is.na(group)) || length(group) == 1L)) .miniextendr_arg_error("group", "must be NULL or have length 1", .mx_call)
  }
  if (!is.null(metadata_folder_name)) {
    if (!isTRUE(!anyNA(metadata_folder_name))) .miniextendr_arg_error("metadata_folder_name", "must not be NA", .mx_call)
    if (!isTRUE((is.logical(metadata_folder_name) && length(metadata_folder_name) == 1L && is.na(metadata_folder_name)) || is.character(metadata_folder_name))) .miniextendr_arg_error("metadata_folder_name", "must be NULL or character", .mx_call)
    if (!isTRUE((is.logical(metadata_folder_name) && length(metadata_folder_name) == 1L && is.na(metadata_folder_name)) || length(metadata_folder_name) == 1L)) .miniextendr_arg_error("metadata_folder_name", "must be NULL or have length 1", .mx_call)
  }
  compression <- .miniextendr_match_arg(compression, c("zstd", "none"), "compression", .mx_call)
  .val <- .Call(C_dvs_dvs_init, .call = .mx_call, storage_path, root_dir, group, metadata_folder_name, compression)
  if (inherits(.val, "rust_condition_value")) .miniextendr_value(.val, .mx_call) else .val
}

# Generated from Rust fn `dvs_add` (lib.rs:214:15)
#' @title Add files to DVS-managed storage
#' @description
#' Hashes and copies the specified files into DVS storage.
#' @param paths Files to add, or directories to search with `glob`,
#'   relative to the working directory. `NULL` is the same as
#'   `character(0)`. `paths` or `glob` is required, and a directory needs
#'   `glob`.
#' @param message A message stored with the files' metadata, such as why
#'   they were added.
#' @param glob A glob that selects the files to add, such as `"*.csv"`. It
#'   runs from the working directory, or from each directory in `paths`. A
#'   file named in `paths` is added whether or not it matches. `*` does not
#'   cross a path separator, so `*.csv` matches `a.csv` but not
#'   `sub/a.csv`. Use `**/*.csv` to match at any depth.
#' @param dry_run If `TRUE`, report what would be added without modifying anything.
#' @param progress_callback Optional handle to enable progress bar display.
#' @keywords internal
#' @param .call The call conditions from this function report: \code{NULL} (the default) for the calling function's call, a frame such as \code{parent.frame()} for the call of the function owning that frame, or a call object. Pass it by name.
dvs_add_impl <- function(paths = character(0), message = NULL, glob = NULL, dry_run = NULL, progress_callback = NULL, .call = NULL) {
  .mx_call <- .miniextendr_caller_call(.call)
  if (!is.null(paths)) {
    if (!isTRUE(!anyNA(paths))) .miniextendr_arg_error("paths", "must not contain NA", .mx_call)
  }
  if (!is.null(message)) {
    if (!isTRUE(!anyNA(message))) .miniextendr_arg_error("message", "must not be NA", .mx_call)
    if (!isTRUE((is.logical(message) && length(message) == 1L && is.na(message)) || is.character(message))) .miniextendr_arg_error("message", "must be NULL or character", .mx_call)
    if (!isTRUE((is.logical(message) && length(message) == 1L && is.na(message)) || length(message) == 1L)) .miniextendr_arg_error("message", "must be NULL or have length 1", .mx_call)
  }
  if (!is.null(glob)) {
    if (!isTRUE(!anyNA(glob))) .miniextendr_arg_error("glob", "must not be NA", .mx_call)
    if (!isTRUE((is.logical(glob) && length(glob) == 1L && is.na(glob)) || is.character(glob))) .miniextendr_arg_error("glob", "must be NULL or character", .mx_call)
    if (!isTRUE((is.logical(glob) && length(glob) == 1L && is.na(glob)) || length(glob) == 1L)) .miniextendr_arg_error("glob", "must be NULL or have length 1", .mx_call)
  }
  if (!is.null(dry_run)) {
    if (!isTRUE(!anyNA(dry_run))) .miniextendr_arg_error("dry_run", "must not be NA", .mx_call)
    if (!isTRUE((is.logical(dry_run) && length(dry_run) == 1L && is.na(dry_run)) || is.logical(dry_run))) .miniextendr_arg_error("dry_run", "must be NULL or logical", .mx_call)
    if (!isTRUE((is.logical(dry_run) && length(dry_run) == 1L && is.na(dry_run)) || length(dry_run) == 1L)) .miniextendr_arg_error("dry_run", "must be NULL or have length 1", .mx_call)
  }
  .val <- .Call(C_dvs_dvs_add, .call = .mx_call, paths, message, glob, dry_run, progress_callback)
  if (inherits(.val, "rust_condition_value")) .miniextendr_value(.val, .mx_call) else .val
}

# Generated from Rust fn `dvs_status` (lib.rs:334:15)
#' @title Report the sync status of DVS-managed files
#' @description
#' Reports the sync status of DVS-managed files. By default all statuses
#' are shown. Pass a character vector of status names, such as
#' `c("current", "absent")`, to show only those.
#' A file whose status cannot be read is always kept, with status `"error"`,
#' the kind of failure in `code` and the reason in `error`.
#' @param paths Files or directories to report, relative to the working
#'   directory. `NULL` is the same as `character(0)`.
#' @param recursive If `TRUE`, directory inputs include all descendants.
#'   If `FALSE` or `NULL`, only direct children of the directory are
#'   returned. The flag only constrains descendants of paths passed
#'   explicitly. When `paths` is empty, every tracked file is returned
#'   regardless of nesting depth, and `recursive` has no effect.
#' @param glob A glob that selects tracked files, such as `"*.csv"`. It
#'   runs from the working directory, or from each directory in `paths`. `*`
#'   does not cross a path separator, so `*.csv` matches `a.csv` but not
#'   `sub/a.csv`. Use `**/*.csv` to match at any depth. Mutually exclusive
#'   with `recursive`.
#' @param status The statuses to include, any of:
#'   * `"current"`: the local file matches the tracked version.
#'   * `"absent"`: the file is tracked but missing locally.
#'   * `"stale"`: the local file is what dvs last wrote or added there, and
#'     the tracked version has changed since, for example after a git pull.
#'     [dvs_get()] updates it.
#'   * `"modified"`: the local file differs from the tracked version and from
#'     what dvs last wrote or added there.
#'   * `"unsynced"`: the local file differs from the tracked version, and dvs
#'     has no record of what it last wrote there.
#'
#'   `NULL`, `character(0)` and the default show every status.
#' @keywords internal
#' @param .call The call conditions from this function report: \code{NULL} (the default) for the calling function's call, a frame such as \code{parent.frame()} for the call of the function owning that frame, or a call object. Pass it by name.
dvs_status_impl <- function(paths = character(0), recursive = NULL, glob = NULL, status = c("current", "absent", "stale", "modified", "unsynced"), .call = NULL) {
  .mx_call <- .miniextendr_caller_call(.call)
  if (!is.null(paths)) {
    if (!isTRUE(!anyNA(paths))) .miniextendr_arg_error("paths", "must not contain NA", .mx_call)
  }
  if (!is.null(recursive)) {
    if (!isTRUE(!anyNA(recursive))) .miniextendr_arg_error("recursive", "must not be NA", .mx_call)
    if (!isTRUE((is.logical(recursive) && length(recursive) == 1L && is.na(recursive)) || is.logical(recursive))) .miniextendr_arg_error("recursive", "must be NULL or logical", .mx_call)
    if (!isTRUE((is.logical(recursive) && length(recursive) == 1L && is.na(recursive)) || length(recursive) == 1L)) .miniextendr_arg_error("recursive", "must be NULL or have length 1", .mx_call)
  }
  if (!is.null(glob)) {
    if (!isTRUE(!anyNA(glob))) .miniextendr_arg_error("glob", "must not be NA", .mx_call)
    if (!isTRUE((is.logical(glob) && length(glob) == 1L && is.na(glob)) || is.character(glob))) .miniextendr_arg_error("glob", "must be NULL or character", .mx_call)
    if (!isTRUE((is.logical(glob) && length(glob) == 1L && is.na(glob)) || length(glob) == 1L)) .miniextendr_arg_error("glob", "must be NULL or have length 1", .mx_call)
  }
  status <- .miniextendr_match_arg_several(status, c("current", "absent", "stale", "modified", "unsynced"), "status", .mx_call)
  .val <- .Call(C_dvs_dvs_status, .call = .mx_call, paths, recursive, glob, status)
  if (inherits(.val, "rust_condition_value")) .miniextendr_value(.val, .mx_call) else .val
}

# Generated from Rust fn `dvs_audit_log` (lib.rs:398:15)
#' @title Materialize the audit log as a data frame
#' @description
#' Reads the audit log of the DVS repository containing the working
#' directory and returns one row per entry, newest first as `dvs history`
#' lists them: `operation_id`, `timestamp` (POSIXct, UTC) and `user`, then
#' the entry's action flattened into columns. `action_variant` is `"init"` or `"add"`. The other `action_`
#' columns hold that action's fields, for an add `action_file_path`,
#' `action_file_hashes_blake3`, `action_compression` and `action_message`,
#' and are `NA` where the action has no such field. The columns follow
#' `dvs::audit::AuditEntry`'s serde representation, so the rpkg never
#' reaches into the dvs crate's internal types.
#' @param paths Character vector of repo-root-relative file paths recorded at
#'   add time. The filter keeps only `add` entries for those files. An empty
#'   vector (the default) or `NULL` returns the whole log, including `init`
#'   entries. A non-empty filter drops all `init` entries.
#' @keywords internal
#' @param .call The call conditions from this function report: \code{NULL} (the default) for the calling function's call, a frame such as \code{parent.frame()} for the call of the function owning that frame, or a call object. Pass it by name.
dvs_audit_log_impl <- function(paths = character(0), .call = NULL) {
  .mx_call <- .miniextendr_caller_call(.call)
  if (!is.null(paths)) {
    if (!isTRUE(!anyNA(paths))) .miniextendr_arg_error("paths", "must not contain NA", .mx_call)
  }
  .val <- .Call(C_dvs_dvs_audit_log, .call = .mx_call, paths)
  if (inherits(.val, "rust_condition_value")) .miniextendr_value(.val, .mx_call) else .val
}

# Generated from Rust fn `dvs_get` (lib.rs:557:15)
#' @title Retrieve files from DVS storage into the working directory
#' @description
#' Fetches the specified files from DVS storage and writes them
#' to their original paths in the working directory. With no `paths`
#' or `glob`, `dvs_get()` scopes to the working directory: it restores
#' the files directly under it, and `dvs_get(recursive = TRUE)` restores
#' every tracked file beneath it at any depth.
#'
#' A working file that differs from the tracked version is replaced without
#' asking only when dvs itself put it there (for example after switching git
#' branches). Otherwise it is a conflict, handled by `on_conflict`.
#' @param paths Tracked files or directories to retrieve, relative to the
#'   working directory. `NULL` is the same as `character(0)`.
#' @param glob A glob that selects tracked files, such as `"*.csv"`. It
#'   runs from the working directory, or from each directory in `paths`. `*`
#'   does not cross a path separator, so `*.csv` matches `a.csv` but not
#'   `sub/a.csv`. Use `**/*.csv` to match at any depth. Mutually exclusive
#'   with `recursive`.
#' @param recursive If `TRUE`, directory inputs include all descendants.
#'   If `FALSE` or `NULL`, only direct children of the directory are
#'   returned. With no explicit `paths` the directory is the working
#'   directory. Mutually exclusive with `glob`.
#' @param dry_run If `TRUE`, report what would be retrieved without writing files.
#' @param on_conflict `NULL` (use `DVS_GET_ON_CONFLICT`, then `[get] on_conflict`
#'   in dvs.toml, then `"abort"`), or one of `"abort"` (change no files if any
#'   requested file has local changes or another problem), `"skip"` (leave those
#'   files and get the rest) or `"overwrite"` (replace them, and lose the
#'   local changes).
#' @param on_error What `dvs_get()` does when get did not do as asked:
#'   `"return"`, `"warn"` or `"error"`. The result carries the matched choice
#'   back to R, which acts on it.
#' @param progress_callback Optional handle to enable progress bar display.
#' @keywords internal
#' @param .call The call conditions from this function report: \code{NULL} (the default) for the calling function's call, a frame such as \code{parent.frame()} for the call of the function owning that frame, or a call object. Pass it by name.
dvs_get_impl <- function(paths = character(0), glob = NULL, recursive = NULL, dry_run = NULL, on_conflict = NULL, on_error = c("return", "warn", "error"), progress_callback = NULL, .call = NULL) {
  .mx_call <- .miniextendr_caller_call(.call)
  if (!is.null(paths)) {
    if (!isTRUE(!anyNA(paths))) .miniextendr_arg_error("paths", "must not contain NA", .mx_call)
  }
  if (!is.null(glob)) {
    if (!isTRUE(!anyNA(glob))) .miniextendr_arg_error("glob", "must not be NA", .mx_call)
    if (!isTRUE((is.logical(glob) && length(glob) == 1L && is.na(glob)) || is.character(glob))) .miniextendr_arg_error("glob", "must be NULL or character", .mx_call)
    if (!isTRUE((is.logical(glob) && length(glob) == 1L && is.na(glob)) || length(glob) == 1L)) .miniextendr_arg_error("glob", "must be NULL or have length 1", .mx_call)
  }
  if (!is.null(recursive)) {
    if (!isTRUE(!anyNA(recursive))) .miniextendr_arg_error("recursive", "must not be NA", .mx_call)
    if (!isTRUE((is.logical(recursive) && length(recursive) == 1L && is.na(recursive)) || is.logical(recursive))) .miniextendr_arg_error("recursive", "must be NULL or logical", .mx_call)
    if (!isTRUE((is.logical(recursive) && length(recursive) == 1L && is.na(recursive)) || length(recursive) == 1L)) .miniextendr_arg_error("recursive", "must be NULL or have length 1", .mx_call)
  }
  if (!is.null(dry_run)) {
    if (!isTRUE(!anyNA(dry_run))) .miniextendr_arg_error("dry_run", "must not be NA", .mx_call)
    if (!isTRUE((is.logical(dry_run) && length(dry_run) == 1L && is.na(dry_run)) || is.logical(dry_run))) .miniextendr_arg_error("dry_run", "must be NULL or logical", .mx_call)
    if (!isTRUE((is.logical(dry_run) && length(dry_run) == 1L && is.na(dry_run)) || length(dry_run) == 1L)) .miniextendr_arg_error("dry_run", "must be NULL or have length 1", .mx_call)
  }
  if (!is.null(on_conflict)) {
    if (!isTRUE(!anyNA(on_conflict))) .miniextendr_arg_error("on_conflict", "must not be NA", .mx_call)
  }
  if (!is.null(on_conflict) && !(is.logical(on_conflict) && length(on_conflict) == 1L && is.na(on_conflict))) on_conflict <- .miniextendr_match_arg(on_conflict, c("abort", "skip", "overwrite"), "on_conflict", .mx_call)
  on_error <- .miniextendr_match_arg(on_error, c("return", "warn", "error"), "on_error", .mx_call)
  .val <- .Call(C_dvs_dvs_get, .call = .mx_call, paths, glob, recursive, dry_run, on_conflict, on_error, progress_callback)
  if (inherits(.val, "rust_condition_value")) .miniextendr_value(.val, .mx_call) else .val
}

# Generated from Rust fn `dvs_fetch` (lib.rs:753:8)
#' @title Fetch an earlier version of a file
#' @description
#' Writes an earlier version of a file to
#' `.dvs-scratchpad/<first 12 characters of the hash>/<path>` and returns
#' where it is. The working file and what dvs tracks are not changed.
#' @param path The file, relative to the working directory.
#' @param hash The hash of the version, or at least its first 12 characters.
#' @return The path of the version, relative to the working directory.
#' @examples
#' \dontrun{
#' old <- read.csv(dvs_fetch("data/derived.csv", "87b86a9f9e06"))
#' }
#' @export
dvs_fetch <- function(path, hash) {
  if (!isTRUE(!anyNA(path))) .miniextendr_arg_error("path", "must not be NA")
  if (!is.character(path)) .miniextendr_arg_error("path", "must be character")
  if (!isTRUE(length(path) == 1L)) .miniextendr_arg_error("path", "must have length 1")
  if (!isTRUE(!anyNA(hash))) .miniextendr_arg_error("hash", "must not be NA")
  if (!is.character(hash)) .miniextendr_arg_error("hash", "must be character")
  if (!isTRUE(length(hash) == 1L)) .miniextendr_arg_error("hash", "must have length 1")
  .val <- .Call(C_dvs_dvs_fetch, .call = sys.call(), path, hash)
  if (inherits(.val, "rust_condition_value")) .miniextendr_value(.val, sys.call()) else .val
}

# Generated from Rust fn `dvs_result_info` (lib.rs:784:8)
#' @title Operation information for a dvs result
#' @description
#' The rows of a [dvs_get()] result describe each file. This returns what
#' applies to the whole operation.
#' @param x A result returned by [dvs_get()]. Anything else raises a
#'   `dvs_error_argument` condition.
#' @return A list: `command`, `outcome` (`"complete"`, `"aborted"`,
#'   `"partial"` or `"failed"`), `did_as_asked` (`TRUE` unless a file failed
#'   or `on_conflict = "abort"` held files back), `dry_run`, `on_conflict` and
#'   its `source` (`"argument"`, `"env"`, `"config"` for dvs.toml, or
#'   `"default"`), `counts` (a named list of row counts: `total`, `succeeded`
#'   for the rows at their target, then one count per action, the same fields
#'   as the CLI's JSON `counts`), `problem` (an operation-level message, or
#'   `NA` when there is none) and `summary` (the summary the CLI prints, with
#'   a second line `on_conflict = <policy> (<source>)` when the policy acted
#'   on a file with local changes or no record, or the problem's message).
#' @export
dvs_result_info <- function(x) {
  .val <- .Call(C_dvs_dvs_result_info, .call = sys.call(), x)
  if (inherits(.val, "rust_condition_value")) .miniextendr_value(.val, sys.call()) else .val
}

# Generated from Rust fn `dvs_set_threads` (lib.rs:801:15)
#' @title Set the number of threads used by DVS parallel operations
#' @description
#' Controls the thread pool size for add, get, and status operations.
#' `NULL` or `0` sets no thread count. [set_dvs_threads()] gives the rule
#' that then applies.
#' @param threads A whole number of threads, or `0` or `NULL` for none.
#' @keywords internal
#' @param .call The call conditions from this function report: \code{NULL} (the default) for the calling function's call, a frame such as \code{parent.frame()} for the call of the function owning that frame, or a call object. Pass it by name.
dvs_set_threads_impl <- function(threads = NULL, .call = NULL) {
  .mx_call <- .miniextendr_caller_call(.call)
  if (!is.null(threads)) {
    if (!isTRUE(!anyNA(threads))) .miniextendr_arg_error("threads", "must not be NA", .mx_call)
    if (!isTRUE(!inherits(threads, "logical"))) .miniextendr_arg_error("threads", message = "`threads` must be a number, not TRUE, FALSE or NA", call = .mx_call)
    if (!isTRUE((is.logical(threads) && length(threads) == 1L && is.na(threads)) || is.numeric(threads) || is.logical(threads) || is.raw(threads))) .miniextendr_arg_error("threads", "must be NULL or numeric, logical, or raw", .mx_call)
    if (!isTRUE((is.logical(threads) && length(threads) == 1L && is.na(threads)) || length(threads) == 1L)) .miniextendr_arg_error("threads", "must be NULL or have length 1", .mx_call)
    if (!isTRUE((is.logical(threads) && length(threads) == 1L && is.na(threads)) || is.raw(threads) || threads >= 0)) .miniextendr_arg_error("threads", "must be NULL or non-negative", .mx_call)
  }
  .val <- .Call(C_dvs_dvs_set_threads, .call = .mx_call, threads)
  if (inherits(.val, "rust_condition_value") && isTRUE(attr(.val, "__rust_condition__"))) return(.miniextendr_raise_condition(.val, .mx_call))
  invisible(.val)
}

# Generated from Rust fn `format_byte_size` (lib.rs:829:8)
#' @title Format a byte count as a human-readable size string
#' @description
#' Formats a size the way the dvs CLI prints it. The size columns of
#' [dvs_add()], [dvs_status()] and [dvs_get()] print this way in a tibble.
#' @param size_bytes A size in bytes: one whole number, 0 or more. `TRUE`
#'   and `FALSE` are refused.
#' @return A string. Below 1024 bytes it is the count with `B`, as in
#'   `"512 B"`. From 1024 bytes up it has one decimal and the largest unit
#'   that fits: `KB`, `MB`, `GB` or `TB`. The units are powers of 1024, so
#'   `format_byte_size(1e6)` is `"976.6 KB"`.
#' @export
format_byte_size <- function(size_bytes) {
  if (!isTRUE(!anyNA(size_bytes))) .miniextendr_arg_error("size_bytes", "must not be NA")
  if (!isTRUE(!inherits(size_bytes, "logical"))) .miniextendr_arg_error("size_bytes", message = "`size_bytes` must be a number, not TRUE, FALSE or NA")
  if (!isTRUE(is.numeric(size_bytes) || is.logical(size_bytes) || is.raw(size_bytes))) .miniextendr_arg_error("size_bytes", "must be numeric, logical, or raw")
  if (!isTRUE(length(size_bytes) == 1L)) .miniextendr_arg_error("size_bytes", "must have length 1")
  if (!isTRUE(is.raw(size_bytes) || size_bytes >= 0)) .miniextendr_arg_error("size_bytes", "must be non-negative")
  .val <- .Call(C_dvs_format_byte_size, .call = sys.call(), size_bytes)
  if (inherits(.val, "rust_condition_value")) .miniextendr_value(.val, sys.call()) else .val
}

# Generated from Rust fn `dvs_version` (lib.rs:847:8)
#' @title Version of the bundled DVS Rust core crate
#' @return The version of the `dvs` Rust crate compiled into this package, as a
#'   string (e.g. `"0.3.0"`).
#' @export
dvs_version <- function() {
  .val <- .Call(C_dvs_dvs_version, .call = sys.call())
  if (inherits(.val, "rust_condition_value")) .miniextendr_value(.val, sys.call()) else .val
}

# Generated from Rust fn `set_dvs_log_level` (lib.rs:873:8)
#' @title Set the log level for DVS internals
#' @description
#' Controls which log messages from the DVS internals are routed to R's
#' console. `error` and `warn` go to [stderr()]. `info`, `debug` and `trace`
#' go to stdout.
#'
#' The R package does not consult the `RUST_LOG` environment variable.
#' `RUST_LOG=dvs=<level>` only affects the `dvs` CLI binary. In R, call
#' `set_dvs_log_level()`.
#'
#' The level is `"off"` when the package loads, so there is no log output
#' until this function is called.
#' @return `NULL`, invisibly. It is called for its side effect.
#' @examples
#' \dontrun{
#' set_dvs_log_level("info")    # opt in
#' set_dvs_log_level("debug")
#' set_dvs_log_level("off")     # restore default (silent)
#' }
#' @param level One of "off", "error", "warn", "info", "debug", "trace".
#' @export
set_dvs_log_level <- function(level = c("off", "error", "warn", "info", "debug", "trace")) {
  level <- .miniextendr_match_arg(level, c("off", "error", "warn", "info", "debug", "trace"), "level")
  .val <- .Call(C_dvs_set_dvs_log_level, .call = sys.call(), level)
  if (inherits(.val, "rust_condition_value") && isTRUE(attr(.val, "__rust_condition__"))) return(.miniextendr_raise_condition(.val, sys.call()))
  invisible(.val)
}

# Generated from Rust fn `dvs_test_2_5_gib_bytes` (test_support.rs:6:8)
#' @description Returns 2.5 GiB (2,684,354,560 bytes) as a `u64`.
#' Exercises the Rust → R boundary for large byte counts in testthat tests.
#' @noRd
dvs_test_2_5_gib_bytes <- function() {
  .val <- .Call(C_dvs_dvs_test_2_5_gib_bytes, .call = sys.call())
  if (inherits(.val, "rust_condition_value")) .miniextendr_value(.val, sys.call()) else .val
}

# nocov end
# nolint end
