# Splits conventional commit subjects and colours their types when isColored is set.
BEGIN {
    esc = sprintf("%c", 27)
    reset = esc "[0m"
    dim = esc "[2m"
    typeColors["feat"] = esc "[32m"
    typeColors["fix"] = esc "[31m"
    typeColors["refactor"] = typeColors["perf"] = esc "[34m"
    typeColors["build"] = typeColors["chore"] = typeColors["ci"] = esc "[35m"
    typeColors["docs"] = typeColors["test"] = esc "[33m"
    if (!isColored) {
        reset = dim = ""
        delete typeColors
    }
}

# Sets commitType, commitScope and commitText; breaking changes keep "!" on the type; subjects that aren't conventional keep their whole text.
function parseSubject(subject,    prefix, open, bang) {
    commitType = ""
    commitScope = ""
    commitText = subject
    if (!match(subject, /^[a-z]+(\([^)]*\))?!?: /)) {
        return
    }
    prefix = substr(subject, 1, RLENGTH - 2)
    commitText = substr(subject, RLENGTH + 1)
    bang = sub(/!$/, "", prefix) ? "!" : ""
    open = index(prefix, "(")
    if (!open) {
        commitType = prefix bang
        return
    }
    commitType = substr(prefix, 1, open - 1) bang
    commitScope = substr(prefix, open + 1, length(prefix) - open - 1)
}

function typeColor(type) {
    sub(/!$/, "", type)
    return (type in typeColors) ? typeColors[type] : dim
}
