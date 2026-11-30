# Groups log records by day, or by conventional commit scope when isGroupedByScope is set, and aligns columns within each group.
# Expects RS-separated records of tab-separated "date weekday day month abbreviated-month", hash, decoration, subject, author and body.
# Prints author initials and body only when isLong is set, leaving initials out for userName.
BEGIN {
    RS = sprintf("%c", 30)
    n = 0
    # awk may count bytes rather than characters; these bytes continue a UTF-8 character.
    for (i = 128; i < 192; i++) {
        continuationBytes = continuationBytes sprintf("%c", i)
    }
}

{
    sub(/\n+$/, "")
}

NF < 5 {
    next
}

{
    parseSubject($4)
    split($1, date, " ")
    if (!isGroupedByScope) {
        if (date[1] != day) {
            printDay()
            day = date[1]
            header = (day == today ? "Today" : day == yesterday ? "Yesterday" : date[2]) ", " (date[3] + 0) " " date[4]
            if (substr(day, 1, 4) != substr(today, 1, 4)) {
                header = header " " substr(day, 1, 4)
            }
        }
    }
    hashes[n] = $2
    dates[n] = date[3] " " date[5] (substr(date[1], 1, 4) != substr(today, 1, 4) ? " " substr(date[1], 1, 4) : "")
    decorations[n] = isGroupedByScope ? "" : $3
    types[n] = commitType
    scopes[n] = commitScope
    subjects[n] = commitText
    authors[n] = isLong && $5 != userName ? initials($5) : ""
    bodies[n] = isLong ? body() : ""
    n++
}

END {
    if (isGroupedByScope) {
        printScopes()
    } else {
        printDay()
    }
}

function printDay(    i) {
    for (i = 0; i < n; i++) {
        members[i] = i
    }
    printGroup(header, n)
    n = 0
}

# Prints scopes alphabetically, then commits without a scope.
function printScopes(    scopeNames, scopeCount, seen, g, i, count) {
    scopeCount = 0
    for (i = 0; i < n; i++) {
        if (scopes[i] != "" && !(scopes[i] in seen)) {
            seen[scopes[i]] = 1
            scopeNames[++scopeCount] = scopes[i]
        }
    }
    sortStrings(scopeNames, scopeCount)
    scopeNames[++scopeCount] = ""
    for (g = 1; g <= scopeCount; g++) {
        count = 0
        for (i = 0; i < n; i++) {
            if (scopes[i] == scopeNames[g]) {
                members[count++] = i
            }
        }
        printGroup(scopeNames[g] == "" ? "(no scope)" : scopeNames[g], count)
    }
}

function sortStrings(items, count,    i, j, item) {
    for (i = 2; i <= count; i++) {
        item = items[i]
        for (j = i - 1; j >= 1 && items[j] > item; j--) {
            items[j + 1] = items[j]
        }
        items[j + 1] = item
    }
}

# Prints the commits listed in members; shows dates instead of hashes and leaves out scopes when grouped by scope.
function printGroup(header, count,    k, i, dateWidth, typeWidth, scopeWidth, authorWidth, prefix) {
    if (!count) {
        return
    }
    if (printed) {
        print ""
    }
    print isGroupedByScope ? header : dim header reset
    printed = 1
    dateWidth = 0
    typeWidth = 0
    scopeWidth = 0
    authorWidth = 0
    for (k = 0; k < count; k++) {
        i = members[k]
        if (isGroupedByScope) {
            dateWidth = max(dateWidth, charCount(dates[i]))
        }
        typeWidth = max(typeWidth, charCount(types[i]))
        if (!isGroupedByScope) {
            scopeWidth = max(scopeWidth, charCount(scopes[i]))
        }
        authorWidth = max(authorWidth, charCount(authors[i]))
    }
    for (k = 0; k < count; k++) {
        i = members[k]
        prefix = isGroupedByScope ? "  " dim pad(dates[i], dateWidth) reset "  " : dim hashes[i] reset " "
        if (authorWidth) {
            prefix = prefix dim pad(authors[i], authorWidth) reset "  "
        }
        if (typeWidth) {
            prefix = prefix typeColor(types[i]) pad(types[i], typeWidth) reset "  "
        }
        if (scopeWidth) {
            prefix = prefix pad(scopes[i], scopeWidth) "  "
        }
        print prefix subjects[i] decorations[i]
        if (bodies[i] != "") {
            printBody(bodies[i], visibleWidth(prefix))
        }
    }
}

# Joins the fields from the body onwards, since a body may contain tabs.
function body(    i, text) {
    text = $6
    for (i = 7; i <= NF; i++) {
        text = text "\t" $i
    }
    sub(/^\n+/, "", text)
    return text
}

function initials(name,    words, count, i, text) {
    count = split(name, words, " ")
    for (i = 1; i <= count; i++) {
        text = text firstChar(words[i])
    }
    return text
}

function firstChar(word,    end) {
    end = 1
    while (end < length(word) && index(continuationBytes, substr(word, end + 1, 1))) {
        end++
    }
    return substr(word, 1, end)
}

function max(a, b) {
    return a > b ? a : b
}

# Pads by characters rather than bytes, which printf counts.
function pad(text, width) {
    return sprintf("%s%*s", text, width - charCount(text), "")
}

function visibleWidth(text) {
    gsub(esc "\\[[0-9;]*m", "", text)
    return charCount(text)
}

function charCount(text,    i, count) {
    count = 0
    for (i = 1; i <= length(text); i++) {
        if (!index(continuationBytes, substr(text, i, 1))) {
            count++
        }
    }
    return count
}

function printBody(text, indent,    lines, count, i) {
    count = split(text, lines, "\n")
    for (i = 1; i <= count; i++) {
        if (lines[i] == "") {
            print ""
            continue
        }
        printf "%*s%s%s%s\n", indent, "", dim, lines[i], reset
    }
}
