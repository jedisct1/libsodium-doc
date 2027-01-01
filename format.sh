#! /bin/sh

set -eu

tmp1="${1}.cmark.tmp"
tmp2="${1}.tmp"
trap 'rm -f "$tmp1" "$tmp2"' EXIT

cmark-gfm --to commonmark --nobreaks --smart --validate-utf8 \
          --extension table \
          --extension strikethrough \
          --extension autolink \
          --extension tagfilter \
          "$1" \
          > "$tmp1"

awk '
function spaces(n,    s) {
    s = ""
    while (n > 0) { s = s " "; n-- }
    return s
}
function leading_spaces(s) {
    match(s, /^ */)
    return RLENGTH
}
function count_gt(s,    n) {
    n = gsub(/>/, ">", s)
    return n
}
BEGIN {
    depth = 0
    in_fence = 0
    prev_bq_level = 0
}
{
    line = $0

    bq = ""
    if (match(line, /^([ ]{0,3}> ?)+/)) {
        bq = substr(line, 1, RLENGTH)
        line = substr(line, RLENGTH + 1)
    }
    bq_level = count_gt(bq)
    if (bq_level != prev_bq_level) {
        if (!in_fence) {
            depth = 0
        }
        prev_bq_level = bq_level
    }

    if (in_fence) {
        lead = leading_spaces(line)
        if (lead >= fence_in_col) {
            inner = substr(line, fence_in_col + 1)
            out_line = (inner == "") ? "" : spaces(fence_out_col) inner
        } else if (line ~ /^[ ]*$/) {
            out_line = ""
        } else {
            out_line = line
        }
        inner_check = (lead >= fence_in_col) ? substr(line, fence_in_col + 1) : line
        if (match(inner_check, /^[ ]{0,3}(`{3,}|~{3,})[ ]*$/)) {
            fc = substr(inner_check, RSTART, RLENGTH)
            gsub(/ /, "", fc)
            if (substr(fc, 1, 1) == fence_char && length(fc) >= fence_len) {
                in_fence = 0
            }
        }
        if (out_line == "" && bq != "") {
            sub(/ +$/, "", bq)
        }
        print bq out_line
        next
    }

    if (line ~ /^[ ]*$/) {
        if (bq != "") {
            sub(/ +$/, "", bq)
        }
        print bq
        next
    }

    lead = leading_spaces(line)
    rest = substr(line, lead + 1)

    while (depth > 0 && lead < in_col[depth]) {
        depth--
    }
    parent_in = (depth > 0) ? in_col[depth] : 0
    parent_out = (depth > 0) ? out_col[depth] : 0

    if (lead == parent_in + 2 && (rest ~ /^- / || rest == "-")) {
        depth++
        in_col[depth] = parent_in + 4
        out_col[depth] = parent_out + 2
        print bq spaces(parent_out) rest
        next
    }

    if (lead == parent_in && match(rest, /^[0-9]+[.)] +/)) {
        w = RLENGTH
        depth++
        in_col[depth] = parent_in + w
        out_col[depth] = parent_out + w
        print bq spaces(parent_out) rest
        next
    }

    if (lead >= parent_in && lead <= parent_in + 3 && match(rest, /^(`{3,}|~{3,})/)) {
        fence_char = substr(rest, 1, 1)
        fence_len = RLENGTH
        info = substr(rest, fence_len + 1)
        if (fence_char == "~" || index(info, "`") == 0) {
            in_fence = 1
            fence_in_col = parent_in
            fence_out_col = parent_out
        }
    }

    if (depth > 0) {
        print bq spaces(parent_out + (lead - parent_in)) rest
    } else {
        print bq line
    }
}
' "$tmp1" > "$tmp2" && mv -f "$tmp2" "$1"
