# Prints how often each conventional commit type and scope occurs in the subjects it reads.
BEGIN {
    noneLabel = "(none)"
}

{
    parseSubject($0)
    if (commitType == "") {
        untypedCount++
        next
    }
    sub(/!$/, "", commitType)
    typeCounts[commitType]++
    if (commitScope == "") {
        unscopedCount++
        next
    }
    scopeCounts[commitScope]++
}

END {
    isAnyPrinted = printSection("Types", typeCounts, untypedCount, 1, 0)
    printSection("Scopes", scopeCounts, unscopedCount, 0, isAnyPrinted)
}

function printSection(title, counts, noneCount, isTypeList, isSeparated,    names, total, nameWidth, countWidth, i, name, color) {
    total = sortNames(counts, names, isTypeList)
    if (!total && !noneCount) {
        return 0
    }
    if (isSeparated) {
        print ""
    }
    print dim title reset
    nameWidth = noneCount ? length(noneLabel) : 0
    countWidth = length(noneCount + 0)
    for (i = 1; i <= total; i++) {
        name = names[i]
        if (length(name) > nameWidth) {
            nameWidth = length(name)
        }
        if (length(counts[name]) > countWidth) {
            countWidth = length(counts[name])
        }
    }
    for (i = 1; i <= total; i++) {
        name = names[i]
        color = isTypeList ? typeColor(name) : ""
        printf "%s%-*s%s  %s%*d%s\n", color, nameWidth, name, (color == "" ? "" : reset), dim, countWidth, counts[name], reset
    }
    if (noneCount) {
        printf "%s%-*s  %*d%s\n", dim, nameWidth, noneLabel, countWidth, noneCount, reset
    }
    return 1
}

function sortNames(counts, names, isByCount,    name, total, i, j, held) {
    total = 0
    for (name in counts) {
        names[++total] = name
    }
    for (i = 2; i <= total; i++) {
        held = names[i]
        for (j = i - 1; j >= 1 && isOrderedBefore(counts, held, names[j], isByCount); j--) {
            names[j + 1] = names[j]
        }
        names[j + 1] = held
    }
    return total
}

function isOrderedBefore(counts, first, second, isByCount) {
    if (isByCount && counts[first] != counts[second]) {
        return counts[first] > counts[second]
    }
    return first < second
}
