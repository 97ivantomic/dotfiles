# Groups log lines by day and aligns types and scopes within each day.
# Expects tab-separated "date weekday day month", hash, decoration and subject.
BEGIN {
    n = 0
}

{
    split($1, date, " ")
    if (date[1] != day) {
        flush()
        day = date[1]
        header = (day == today ? "Today" : day == yesterday ? "Yesterday" : date[2]) ", " (date[3] + 0) " " date[4]
        if (substr(day, 1, 4) != substr(today, 1, 4)) {
            header = header " " substr(day, 1, 4)
        }
    }
    parseSubject($4)
    starts[n] = dim $2 reset
    decorations[n] = $3
    types[n] = commitType
    scopes[n] = commitScope
    subjects[n] = commitText
    n++
}

END {
    flush()
}

function flush(    i, typeWidth, scopeWidth, type, scope) {
    if (!n) {
        return
    }
    if (printed) {
        print ""
    }
    print dim header reset
    printed = 1
    typeWidth = 0
    scopeWidth = 0
    for (i = 0; i < n; i++) {
        if (length(types[i]) > typeWidth) {
            typeWidth = length(types[i])
        }
        if (length(scopes[i]) > scopeWidth) {
            scopeWidth = length(scopes[i])
        }
    }
    for (i = 0; i < n; i++) {
        type = typeWidth ? sprintf("%s%-*s%s  ", typeColor(types[i]), typeWidth, types[i], reset) : ""
        scope = scopeWidth ? sprintf("%-*s  ", scopeWidth, scopes[i]) : ""
        printf "%s %s%s%s%s\n", starts[i], type, scope, subjects[i], decorations[i]
    }
    n = 0
}
