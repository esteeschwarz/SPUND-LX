#!/usr/bin/env Rscript
# xlfg_lint.R: a small linter / type checker for XLFG-style lexicons (base R).
# Usage: Rscript xlfg_lint.R lexicon.txt [macro_definitions.txt]
#
# Syntax accepted (inferred; a subset of XLFG, not the official grammar):
#   file     := { macrodef | entry }
#   macrodef := MACRO ':' pairs ';'
#   entry    := ['#'] FORM reading { '|' reading } ';'
#   reading  := CAT '[' [ item {',' item} ] ']'
#   item     := MACRO | NAME ':' value
#   value    := alt { '|' alt }
#   alt      := atom | 'string' | MACRO | '[' items ']' | '{' values '}'
#   comments := // line     /* block */
#   PRED     := 'lemma' or 'lemma <arg, ...>';  arg := GF['.'role], (arg), [GF|GF]
# Not supported: local constraints after a feature structure.

CATS <- c("det", "cn", "v", "adj", "prep", "cj", "pr")
GFS  <- "^(SUBJ|OBJ|OBJ2|OBL[A-Za-z_-]*|COMP|XCOMP|SCOMP|VCOMP|ACOMP|NCOMP)$"

# German function words: a lowercase 'cn' gloss found here gets a suggested category
SUGGEST <- c(mit = "prep", zu = "prep", von = "prep", vom = "prep", beim = "prep",
             zum = "prep", in_ = "prep", war = "v", wenige = "det/adj",
             kein = "det", ihr = "pr/det", ein = "det", sogenannt = "adj")

# German verbs that take no direct object
INTRANS <- c("ist", "sein", "kommt", "sterben", "aussterben", "gehen", "wächst",
             "liegt", "schauen", "wurden")

issues <- list()
report <- function(level, line, code, msg)
  issues[[length(issues) + 1]] <<- data.frame(level, line, code, msg)

# ---- lexer ------------------------------------------------------------
lex <- function(text) {
  pat <- paste0("(?s)/\\*.*?\\*/|//[^\n]*|'(?:\\\\.|[^'\\\\\n])*'|\n|[ \t\r]+|",
                "@[\\p{L}\\p{M}\\p{N}_]+|[\\p{L}\\p{M}\\p{N}_+-]+|.")
  tk <- regmatches(text, gregexpr(pat, text, perl = TRUE))[[1]]
  nl <- nchar(tk) - nchar(gsub("\n", "", tk, fixed = TRUE))
  line <- 1 + cumsum(c(0, head(nl, -1)))
  keep <- !grepl("^([ \t\r\n]+$|//|/\\*.*\\*/)", tk)
  list(tk = tk[keep], line = line[keep])
}

# ---- parser -----------------------------------------------------------
parse_lexicon <- function(text) {
  x <- lex(text); i <- 1; n <- length(x$tk)
  entries <- list(); macros <- list()

  peek <- function(k = 0) if (i + k <= n) x$tk[i + k] else "<EOF>"
  ln   <- function() if (n == 0) 1 else x$line[min(i, n)]
  take <- function() { t <- peek(); i <<- i + 1; t }
  fail <- function(msg) stop(structure(class = c("syn", "error", "condition"),
                     list(message = msg, line = ln(), call = NULL)))
  expect <- function(t) if (peek() != t)
    fail(sprintf("expected '%s', found '%s'", t, peek())) else take()
  is_word <- function(t) grepl("^[\\p{L}\\p{M}\\p{N}_+-]+$", t, perl = TRUE)
  word <- function(what) if (is_word(peek())) take() else
    fail(sprintf("expected %s, found '%s'", what, peek()))

  alt <- function() {
    t <- peek()
    if (t == "[") { take(); v <- items("]"); expect("]"); return(list(struct = v)) }
    if (t == "{") {
      take(); v <- list()
      repeat { v <- c(v, list(value())); if (peek() != ",") break; take() }
      expect("}"); return(list(set = v))
    }
    if (t == "'") fail("unterminated string")
    if (grepl("^'", t)) return(list(string = substr(take(), 2, nchar(t) - 1)))
    if (grepl("^@.", t)) return(list(macro = take()))
    list(atom = word("a value"))
  }
  value <- function() {
    v <- list(alt())
    while (peek() == "|") { take(); v <- c(v, list(alt())) }
    v
  }
  items <- function(close) {
    out <- list()
    if (peek() == close) return(out)
    repeat {
      line <- ln()
      it <- if (grepl("^@.", peek())) list(macro = take(), line = line) else {
        name <- word("a feature name"); expect(":")
        list(name = name, value = value(), line = line)
      }
      out <- c(out, list(it))
      if (peek() != ",") break
      take()
    }
    out
  }

  while (i <= n) {
    start <- i
    tryCatch({
      line <- ln()
      if (grepl("^@.", peek()) && peek(1) == ":") {
        name <- take(); take()
        if (!is.null(macros[[name]]))
          report("ERROR", line, "dup-macro", paste(name, "defined twice"))
        if (peek() == "[") macros[[name]] <- list(body = value(), line = line)
        else macros[[name]] <- list(body = items(";"), line = line)
        expect(";")
      } else {
        if (peek() == "#") take()
        form <- word("a word form")
        repeat {
          cline <- ln(); cat <- word("a category")
          expect("["); fs <- items("]"); expect("]")
          entries <- c(entries, list(list(form = form, cat = cat, fs = fs, line = cline)))
          if (peek() != "|") break
          take()
        }
        if (peek() == ";") take() else {
          report("ERROR", x$line[i - 1], "syntax",
                 sprintf("missing ';' after entry '%s'", form))
          if (!is_word(peek()) && peek() != "#") fail(sprintf("unexpected '%s'", peek()))
        }
      }
    }, syn = function(e) {
      report("ERROR", e$line, "syntax", conditionMessage(e))
      # recover: skip past the next ';', or stop at the next line starting an entry
      bad <- e$line
      while (i <= n) {
        if (x$tk[i] == ";") { i <<- i + 1; break }
        if (i > start && x$line[i] > bad && is_word(x$tk[i]) &&
            is_word(peek(1)) && peek(2) == "[") break
        i <<- i + 1
      }
    })
  }
  list(entries = entries, macros = macros)
}

# ---- checks -----------------------------------------------------------
macro_refs <- function(node) {
  if (!is.list(node)) return(character())
  c(node[["macro"]], unlist(lapply(node, macro_refs)))
}

check_pred <- function(e, raw) {
  at <- function(level, code, msg)
    report(level, e$line, code, sprintf("%s [%s]: %s", e$form, e$cat, msg))
  m <- regmatches(raw, regexec("^\\s*([^<>]*[^<>\\s])?\\s*(<(.*)>\\s*([^<>]*))?$", raw, perl = TRUE))[[1]]
  if (!length(m)) { at("ERROR", "pred-syntax", paste("malformed PRED", raw)); return(NULL) }
  lemma <- m[2]; framed <- nzchar(m[3]); inside <- m[4]; outside <- trimws(m[5])
  if (!nzchar(lemma)) at("ERROR", "pred-syntax", "empty lemma")
  args <- if (framed && nzchar(trimws(inside))) trimws(strsplit(inside, ",")[[1]]) else character()
  roles <- c(args, if (nzchar(outside)) outside)
  gfs <- character()
  for (a in roles) {
    for (p in strsplit(gsub("[][()]", "", a), "|", fixed = TRUE)[[1]]) {
      gf <- sub("\\..*$", "", trimws(p))
      if (!grepl(GFS, gf)) at("ERROR", "bad-gf", sprintf("unknown grammatical function '%s'", gf))
      gfs <- c(gfs, gf)
    }
  }
  if (anyDuplicated(gfs)) at("ERROR", "dup-gf", "grammatical function listed twice")
  list(lemma = lemma, framed = framed, gfs = gfs)
}

singular_of <- function(plural, nouns) {
  deumlaut <- function(s) chartr("\u00e4\u00f6\u00fc", "aou", s)
  stems <- c(plural, vapply(c("en$", "er$", "e$", "n$", "s$"), sub, "", replacement = "", x = plural))
  stems <- c(stems, deumlaut(stems))
  hit <- intersect(stems, nouns)
  hit <- hit[nchar(hit) < nchar(plural)]
  if (length(hit)) hit[1] else NA
}

check_lexicon <- function(lx) {
  es <- lx$entries
  if (!length(es)) return(invisible())
  preds <- lapply(es, function(e) {
    at <- function(level, code, msg)
      report(level, e$line, code, sprintf("%s [%s]: %s", e$form, e$cat, msg))
    if (!e$cat %in% CATS) at("ERROR", "unknown-cat", "unknown category")
    names_ <- unlist(lapply(e$fs, function(it) it[["name"]]))
    if (anyDuplicated(names_)) at("ERROR", "dup-feature", "feature given twice")
    p <- Filter(function(it) identical(it[["name"]], "PRED"), e$fs)
    if (!length(p)) {
      if (e$cat %in% c("v", "cn", "adj", "prep")) at("ERROR", "no-pred", "content word without PRED")
      return(NULL)
    }
    s <- p[[1]]$value[[1]][["string"]]
    if (is.null(s)) { at("ERROR", "pred-type", "PRED must be a quoted string"); return(NULL) }
    check_pred(e, s)
  })

  nouns <- unlist(Map(function(e, p) if (e$cat == "cn") p$lemma, es, preds))
  for (k in seq_along(es)) {
    e <- es[[k]]; p <- preds[[k]]
    at <- function(level, code, msg)
      report(level, e$line, code, sprintf("%s [%s]: %s", e$form, e$cat, msg))
    if (is.null(p)) next
    obj <- "OBJ" %in% p$gfs
    if (e$cat == "v" && !p$framed) at("ERROR", "frame", "verb has no <...> frame")
    if (e$cat == "v" && p$lemma %in% INTRANS && obj)
      at("WARN", "frame", sprintf("'%s' takes no direct object, but frame has OBJ", p$lemma))
    if (e$cat == "prep" && !obj) at("ERROR", "frame", "preposition without OBJ")
    if (!e$cat %in% c("v", "prep") && p$framed)
      at("WARN", "frame", "unexpected argument frame for this category")
    if (grepl("_$", p$lemma)) at("WARN", "gloss", sprintf("trailing '_' in '%s'", p$lemma))

    lower <- grepl("^\\p{Ll}", p$lemma, perl = TRUE)
    if (e$cat == "cn" && lower) {
      s <- SUGGEST[p$lemma]
      at("WARN", "cat-gloss", sprintf("noun has lowercase German gloss '%s'%s", p$lemma,
         if (is.na(s)) "" else paste0("; should it be ", s, "?")))
    }
    if (e$cat %in% c("v", "adj", "prep", "cj") && !lower)
      at("WARN", "cat-gloss", sprintf("capitalised (noun-like) gloss '%s'", p$lemma))

    if (e$cat == "cn" && "@s" %in% macro_refs(e$fs)) {
      sg <- singular_of(p$lemma, nouns)
      if (!is.na(sg)) at("WARN", "number",
        sprintf("'%s' looks like the plural of '%s' but is marked @s", p$lemma, sg))
    }
  }

  # cross-entry checks
  key <- vapply(es, function(e) paste(e$form, e$cat), "")
  for (k in which(duplicated(key)))
    report("WARN", es[[k]]$line, "dup-entry", paste("repeated form + category:", key[k]))

  d <- do.call(rbind, Map(function(e, p) if (!is.null(p))
         data.frame(form = e$form, cat = e$cat, lemma = p$lemma, line = e$line), es, preds))
  for (g in split(d, d$lemma)) if (length(unique(g$cat)) > 1)
    report("WARN", min(g$line), "cat-conflict", sprintf("gloss '%s' has several categories: %s",
           g$lemma[1], paste0(g$form, "/", g$cat, " (l.", g$line, ")", collapse = ", ")))

  numbered <- Filter(function(e) e$cat %in% c("v", "cj", "adj") &&
                                 any(c("@s", "@p") %in% macro_refs(e$fs)), es)
  if (length(numbered)) report("NOTE", numbered[[1]]$line, "number",
    sprintf("%d v/cj/adj entries carry @s/@p; check that number is intended there", length(numbered)))

  used <- unlist(lapply(es, function(e) macro_refs(e$fs)))
  used <- c(used, unlist(lapply(lx$macros, function(m) macro_refs(m$body))))
  for (m in setdiff(used, names(lx$macros)))
    report(if (length(lx$macros)) "ERROR" else "NOTE", NA, "undef-macro",
           sprintf("%s is used but not defined in the file(s) given", m))
}

lint <- function(path, macro_path = NULL) {
  issues <<- list()
  read <- function(p) {
    s <- paste(readLines(p, encoding = "UTF-8", warn = FALSE), collapse = "\n")
    if (!validUTF8(s)) stop(p, " is not valid UTF-8")
    sub("^\ufeff", "", s)
  }
  lx <- parse_lexicon(read(path))
  if (!is.null(macro_path)) lx$macros <- c(parse_lexicon(read(macro_path))$macros, lx$macros)
  check_lexicon(lx)
  out <- if (length(issues)) do.call(rbind, issues) else
    data.frame(level = character(), line = integer(), code = character(), msg = character())
  out <- out[order(match(out$level, c("ERROR", "WARN", "NOTE")), out$line), ]
  attr(out, "n_entries") <- length(lx$entries)
  out
}

if (sys.nframe() == 0) {
  if (!l10n_info()$`UTF-8`) invisible(Sys.setlocale("LC_CTYPE", "C.UTF-8"))
  args <- commandArgs(trailingOnly = TRUE)
  if (!length(args)) stop("usage: Rscript xlfg_lint.R lexicon.txt [macros.txt]")
  res <- lint(args[1], if (length(args) > 1) args[2])
  if (nrow(res)) cat(sprintf("%-5s %-5s %-13s %s", res$level,
      ifelse(is.na(res$line), "-", res$line), res$code, res$msg), sep = "\n")
  cat(sprintf("\n%d readings: %d errors, %d warnings, %d notes\n", attr(res, "n_entries"),
      sum(res$level == "ERROR"), sum(res$level == "WARN"), sum(res$level == "NOTE")))
  quit(status = as.integer(any(res$level == "ERROR")))
}
