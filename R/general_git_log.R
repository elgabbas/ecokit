## |------------------------------------------------------------------------| #
# git_log ----
## |------------------------------------------------------------------------| #

#' Print or return a detailed Git log of a repository
#'
#' Checks if the specified directory is a Git repository and, if so, executes a
#' `git log` command to either print the log to the console or return it as a
#' character vector. The log is displayed in a visually appealing graph format,
#' showing commit hashes, references, messages, relative dates, and authors.
#'
#' @param path Character. Path to the directory to check. Defaults to the
#'   current working directory `"."`. If the path does not exist, the function
#'   stops with an error. If the path is not a Git repository, a warning is
#'   issued.
#' @param n_commits Integer. Number of recent commits to display. If `NULL`
#'   (default), the complete log is shown. Ignored if `return_log = TRUE`.
#' @param return_log Logical. If `TRUE`, returns the log as a character vector.
#'   If `FALSE` (default), prints the log to the console.
#' @return If `return_log = TRUE`, returns a character vector of log lines. If
#'   `return_log = FALSE`, the function is called for its side effect of
#'   printing to the console and returns `invisible(NULL)`.
#' @note The function stops with an error if the path does not exist, Git is
#'   not installed, or `n_commits` is invalid.
#' @name git_log
#' @author Ahmed El-Gabbas
#' @export
#' @examples
#' # Show the most recent commit
#' git_log(n_commits = 1)
#'
#' # Show the most recent 5 commits
#' git_log(n_commits = 5)
#'
#' # by default, the log is only printed, not returned
#' log_example <- git_log(n_commits = 1)
#' print(log_example)
#'
#' # Return the complete log as a character vector
#' log_example <- git_log(return_log = TRUE)
#' length(log_example)
#' head(log_example, 8)
#'
#' # not a git repo
#' non_git_dir <- fs::path_temp("test_dir")
#' fs::dir_create(non_git_dir)
#' git_log(path = non_git_dir)
#'
#' # clean up
#' fs::dir_delete(non_git_dir)

git_log <- function(path = ".", n_commits = NULL, return_log = FALSE) {

  # Check if Git is installed
  if (!ecokit::check_system_command("git")) {
    ecokit::stop_ctx("The system command 'git' is not available")
  }

  # Validate path
  if (!dir.exists(path)) {
    ecokit::stop_ctx("The provided path does not exist", path = path)
  }

  # `git -C <path>` runs git in `path` on all platforms; the path is quoted as
  # it may contain spaces
  git_dir <- shQuote(ecokit::normalize_path(path))

  # Check if the directory is a Git repository
  is_git <- tryCatch(
    suppressWarnings(
      system2(
        "git", c("-C", git_dir, "rev-parse", "--is-inside-work-tree"),
        stdout = TRUE, stderr = FALSE)),
    error = \(e) NULL)

  if (!identical(as.vector(is_git), "true")) {
    message(crayon::red(" ! The provided directory is not a Git repository"))
    return(invisible(NULL))
  }

  # Execute Git log command
  log_format <- paste0(
    "--pretty=format:%Cred%h%Creset -%C(yellow)%d%Creset %s %Cgreen(%cr) ",
    "%C(bold blue)<%an>%Creset")
  log_output <- tryCatch(
    system2(
      "git",
      c(
        "-C", git_dir, "log", "--graph", shQuote(log_format),
        "--abbrev-commit"),
      stdout = TRUE),
    error = function(e) {
      message("Failed to retrieve Git log: ", e$message)
      NULL
    }
  )

  if (is.null(log_output)) {
    return(invisible(NULL))
  }

  # Handle output based on return_log and n_commits
  if (return_log) {
    return(log_output)
  } else {
    if (!is.null(n_commits)) {
      if (!is.numeric(n_commits) || n_commits <= 0L) {
        ecokit::stop_ctx(
          "`n_commits` must be a positive integer", n_commits = n_commits)
      }
      log_output <- utils::head(log_output, n = n_commits)
    }
    cat(log_output, sep = "\n")
    return(invisible(NULL))
  }

}
