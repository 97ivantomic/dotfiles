# Groups short status entries under their parent directory, keeping directories in order of first appearance.
# Expects "XY path" lines, with or without colour codes around XY.
# A renamed entry goes under the directory of its new path.
# When hasIcons is set, replaces the status letters with a staged and an unstaged column of Nerd Font Octicons, leaving
# out a column no entry uses. Untracked and conflicted entries go in the unstaged column.
BEGIN {
    colorCode = sprintf("%c", 27) "\\[[0-9;]*m"
    dirCount = 0
    entryCount = 0
    # diff_modified, diff_added, diff_removed and diff_renamed; a type change counts as modified, a copy as added.
    icons["M"] = ""
    icons["T"] = ""
    icons["A"] = ""
    icons["C"] = ""
    icons["D"] = ""
    icons["R"] = ""
    # question
    untrackedIcon = ""
    # alert
    conflictIcon = ""
}

{
    plain = $0
    gsub(colorCode, "", plain)
    code = substr(plain, 1, 2)
    path = substr(plain, 4)
    status = substr($0, 1, length($0) - length(path))
    origin = ""
    arrow = index(path, " -> ")
    if (arrow) {
        origin = substr(path, 1, arrow + 3)
        path = substr(path, arrow + 4)
    }
    path = unquoted(path)
    dir = parentDir(path)
    if (!(dir in dirEntryCounts)) {
        dirs[++dirCount] = dir
    }
    entryCount++
    dirEntries[dir, ++dirEntryCounts[dir]] = entryCount
    statuses[entryCount] = status
    names[entryCount] = origin substr(path, length(dir) + 1)
    setIcons(entryCount, code)
}

END {
    for (i = 1; i <= dirCount; i++) {
        print (dirs[i] == "" ? "./" : dirs[i])
        for (j = 1; j <= dirEntryCounts[dirs[i]]; j++) {
            entry = dirEntries[dirs[i], j]
            print "  " (hasIcons ? iconColumns(entry) " " : statuses[entry]) names[entry]
        }
    }
}

function setIcons(entry, code,    staged, unstaged) {
    staged = substr(code, 1, 1)
    unstaged = substr(code, 2, 1)
    if (code == "??") {
        unstagedIcons[entry] = unstagedColor untrackedIcon reset
        hasUnstaged = 1
        return
    }
    if (staged == "U" || unstaged == "U" || code == "AA" || code == "DD") {
        unstagedIcons[entry] = unstagedColor conflictIcon reset
        hasUnstaged = 1
        return
    }
    if (staged != " ") {
        stagedIcons[entry] = stagedColor icon(staged) reset
        hasStaged = 1
    }
    if (unstaged != " ") {
        unstagedIcons[entry] = unstagedColor icon(unstaged) reset
        hasUnstaged = 1
    }
}

function icon(letter) {
    return letter in icons ? icons[letter] : letter
}

# Follows each icon with a space; an icon is drawn wider than its column and needs the room.
function iconColumns(entry,    columns) {
    if (hasStaged) {
        columns = columns (entry in stagedIcons ? stagedIcons[entry] : " ") " "
    }
    if (hasUnstaged) {
        columns = columns (entry in unstagedIcons ? unstagedIcons[entry] : " ") " "
    }
    return columns
}

function unquoted(path) {
    if (path !~ /^".*"$/) {
        return path
    }
    return substr(path, 2, length(path) - 2)
}

# Returns the path up to its last slash, ignoring the trailing slash of a directory entry; empty when there is none.
function parentDir(path,    parent) {
    parent = path
    sub(/\/$/, "", parent)
    if (!match(parent, /.*\//)) {
        return ""
    }
    return substr(parent, 1, RLENGTH)
}
