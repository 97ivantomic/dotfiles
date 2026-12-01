# Groups reflog entries by ref and day, naming the ref in the header unless it's HEAD, and aligns actions within each
# group; brackets messages git writes itself rather than commit subjects and custom messages, and colours the hashes of
# lost commits.
# Expects full hashes of lost commits, one per line, then an RS line, then tab-separated dated selector, hash, full hash
# and reflog message, with the selector's date as "date weekday day month abbreviated-month time".
BEGIN {
    n = 0
    # Red for actions that discard or rewrite commits, dim for those that only move HEAD.
    rewriteColor = esc "[31m"
    actionColors["reset"] = actionColors["amend"] = actionColors["rebase"] = rewriteColor
    actionColors["checkout"] = dim
    lostColor = esc "[33m"
    if (!isColored) {
        delete actionColors
        rewriteColor = lostColor = ""
    }
    split("reset checkout merge pull fetch rebase branch clone", words, " ")
    for (i in words) {
        gitActions[words[i]] = 1
    }
    # Steps that replay a commit carry its subject, even within git's actions.
    split("pick reword edit squash fixup continue", words, " ")
    for (i in words) {
        commitSteps[words[i]] = 1
    }
}

$0 == sprintf("%c", 30) {
    section++
    next
}

!section {
    lostCommits[$0] = 1
    next
}

NF < 4 {
    next
}

{
    ref = $1
    sub(/@\{[^@]*$/, "", ref)
    dated = substr($1, length(ref) + 3, length($1) - length(ref) - 3)
    split(dated, date, " ")
    if (date[1] != day || ref != groupRef) {
        printDay()
        day = date[1]
        groupRef = ref
        header = (ref == "HEAD" ? "" : ref " · ") dayHeader(day, date[2], date[3], date[4])
    }
    parseAction($4)
    hashes[n] = $2
    times[n] = date[6]
    actions[n] = action
    texts[n] = actionArguments == "" ? actionText : actionArguments ": " actionText
    isGitText[n] = isGitMessage
    isLost[n] = $3 in lostCommits
    n++
}

END {
    printDay()
}

# Sets action, actionArguments, actionText and isGitMessage from "action arguments (step): text"; commit steps replace
# "commit", as in "amend", and other steps follow their action, as in "rebase pick". Options such as "-i" are left out
# of the arguments. Messages without an action keep their whole text.
function parseAction(message,    colon, prefix, step, words, count, i) {
    action = ""
    actionArguments = ""
    actionText = message
    # Pushes write a message without an action.
    isGitMessage = message == "update by push"
    colon = index(message, ": ")
    if (!colon) {
        return
    }
    prefix = substr(message, 1, colon - 1)
    actionText = substr(message, colon + 2)
    step = ""
    if (match(prefix, / \([^)]*\)$/)) {
        step = substr(prefix, RSTART + 2, RLENGTH - 3)
        prefix = substr(prefix, 1, RSTART - 1)
    }
    count = split(prefix, words, " ")
    action = words[1]
    isGitMessage = (action in gitActions) && !(step in commitSteps)
    if (step != "") {
        action = action == "commit" ? (step == "initial" ? action : step) : action " " step
    }
    for (i = 2; i <= count; i++) {
        if (words[i] !~ /^-/) {
            actionArguments = actionArguments (actionArguments == "" ? "" : " ") words[i]
        }
    }
}

function printDay(    i, actionWidth, prefix) {
    if (!n) {
        return
    }
    if (printed) {
        print ""
    }
    print dim header reset
    printed = 1
    actionWidth = 0
    for (i = 0; i < n; i++) {
        actionWidth = max(actionWidth, charCount(actions[i]))
    }
    for (i = 0; i < n; i++) {
        prefix = (isLost[i] ? lostColor : dim) hashes[i] reset dim " " times[i] reset "  "
        if (actionWidth) {
            prefix = prefix actionColor(actions[i]) pad(actions[i], actionWidth) reset "  "
        }
        print prefix (isGitText[i] ? "[" texts[i] "]" : texts[i])
    }
    n = 0
}

function actionColor(action) {
    # Pulls with a step rebase local commits.
    if (action ~ /^pull /) {
        return rewriteColor
    }
    sub(/ .*/, "", action)
    return (action in actionColors) ? actionColors[action] : ""
}
