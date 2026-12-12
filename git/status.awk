# Lists short status entries by path, or when isTree is set draws them as a directory tree, keeping siblings in order of
# first appearance. The list sorts entries into conflicted, staged, mixed (staged and unstaged), unstaged and untracked
# groups.
# Expects "XY path" lines, with or without colour codes around XY.
# The status of each entry goes in a gutter on the left. A renamed entry goes under the directory of its new path.
# Puts dirColor on the directories of the tree, and in the list on slashes and on the directories a path shares with the
# path above it.
# When hasIcons is set, shows Nerd Font Octicons instead of status letters: one in stagedColor for a staged change and
# one in unstagedColor for an unstaged change, or for an untracked or conflicted entry. The list puts a mixed entry's
# staged icon in an outer gutter column, left out when no entry is mixed, and every other icon next to the name; the
# tree has no gutter and puts them after the name.
BEGIN {
    colorCode = sprintf("%c", 27) "\\[[0-9;]*m"
    # Each group has a root node, which is not drawn.
    nodeCount = 0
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
    if (isTree) {
        queue(1, $0)
        next
    }
    if (code == "??") {
        queue(5, $0)
        next
    }
    if (isConflict(code)) {
        queue(1, $0)
        next
    }
    if (substr(code, 2, 1) == " ") {
        queue(2, $0)
        next
    }
    queue(substr(code, 1, 1) == " " ? 4 : 3, $0)
}

END {
    for (group = 1; group <= 5; group++) {
        if (isTree) {
            roots[group] = ++nodeCount
        }
        for (i = 1; i <= queuedCounts[group]; i++) {
            addEntry(group, queued[group, i])
        }
    }
    if (!isTree) {
        printList()
        exit
    }
    printChildren(roots[1], "")
}

function queue(group, line) {
    queued[group, ++queuedCounts[group]] = line
}

function addEntry(group, line,    plain, code, path, status, origin, arrow, trailingSlash, partCount, parts, parent,
                  i, entry) {
    plain = line
    gsub(colorCode, "", plain)
    code = substr(plain, 1, 2)
    path = substr(plain, 4)
    status = substr(line, 1, length(line) - length(path))
    origin = ""
    arrow = index(path, " -> ")
    if (arrow) {
        origin = unquoted(substr(path, 1, arrow - 1))
        path = substr(path, arrow + 4)
    }
    path = unquoted(path)
    # A directory entry ends in a slash, which stays on its name.
    trailingSlash = ""
    if (sub(/\/$/, "", path)) {
        trailingSlash = "/"
    }
    if (isTree) {
        partCount = split(path, parts, "/")
        parent = roots[group]
        for (i = 1; i < partCount; i++) {
            parent = dirNode(parent, parts[i])
        }
        entry = addChild(parent, (origin == "" ? "" : origin " -> ") parts[partCount] trailingSlash)
    } else {
        entry = ++nodeCount
        groups[entry] = group
        paths[entry] = path
        trailingSlashes[entry] = trailingSlash
        origins[entry] = origin
    }
    statuses[entry] = status
    setIcons(entry, code)
}

# Prints the entries one per line. A path shares directories only with the path above it in the same group.
function printList(    entry, parts, partCount, shared, previousParts, previousPartCount, label, i) {
    for (entry = 1; entry <= nodeCount; entry++) {
        if (groups[entry] != groups[entry - 1]) {
            previousPartCount = 0
        }
        partCount = split(paths[entry], parts, "/")
        shared = 0
        while (shared < partCount - 1 && shared < previousPartCount - 1 &&
               parts[shared + 1] == previousParts[shared + 1]) {
            shared++
        }
        label = ""
        for (i = 1; i < partCount; i++) {
            label = label (i <= shared ? dirColor parts[i] "/" reset : parts[i] dirColor "/" reset)
            previousParts[i] = parts[i]
        }
        previousPartCount = partCount
        label = label parts[partCount]
        if (trailingSlashes[entry] != "") {
            label = label dirColor trailingSlashes[entry] reset
        }
        if (origins[entry] != "") {
            label = origins[entry] " -> " label
        }
        print gutter(entry) label
    }
}

# Prints the nodes below a node, one per line. A directory holding only another directory shares its line.
function printChildren(node, indent,    i, child, label) {
    for (i = 1; i <= childCounts[node]; i++) {
        child = children[node, i]
        label = labels[child]
        while (childCounts[child] == 1 && childCounts[children[child, 1]] > 0) {
            child = children[child, 1]
            label = label labels[child]
        }
        if (!(child in statuses)) {
            label = dirColor label reset
        }
        print gutter(child) indent label (hasIcons && isTree ? trailingIcons(child) : "")
        printChildren(child, indent "    ")
    }
}

function dirNode(parent, name) {
    if (!((parent, name) in dirIds)) {
        dirIds[parent, name] = addChild(parent, name "/")
    }
    return dirIds[parent, name]
}

function addChild(parent, label) {
    nodeCount++
    children[parent, ++childCounts[parent]] = nodeCount
    labels[nodeCount] = label
    return nodeCount
}

# Returns the status letters or icon columns of an entry, or blanks of the same width for a directory; empty for a tree
# with icons.
function gutter(node) {
    if (hasIcons) {
        return isTree ? "" : iconColumns(node) " "
    }
    return node in statuses ? statuses[node] : "   "
}

function setIcons(entry, code,    staged, unstaged) {
    staged = substr(code, 1, 1)
    unstaged = substr(code, 2, 1)
    if (code == "??") {
        unstagedIcons[entry] = unstagedColor untrackedIcon reset
        return
    }
    if (isConflict(code)) {
        unstagedIcons[entry] = unstagedColor conflictIcon reset
        return
    }
    if (staged != " ") {
        stagedIcons[entry] = stagedColor icon(staged) reset
    }
    if (unstaged != " ") {
        unstagedIcons[entry] = unstagedColor icon(unstaged) reset
    }    if (staged != " " && unstaged != " ") {
        hasBoth = 1
    }
}

function isConflict(code) {
    return code ~ /U/ || code == "AA" || code == "DD"
}

function icon(letter) {
    return letter in icons ? icons[letter] : letter
}

# Follows each icon with a space; an icon is drawn wider than its column and needs the room.
function iconColumns(entry,    near, far) {
    near = groups[entry] == 2 ? stagedIcons[entry] : unstagedIcons[entry]
    far = groups[entry] == 3 ? stagedIcons[entry] : " "
    return (hasBoth ? far " " : "") near " "
}

# Returns the icons of an entry, staged first, each after a space; empty for a directory.
function trailingIcons(entry,    trailing) {
    if (entry in stagedIcons) {
        trailing = trailing " " stagedIcons[entry]
    }
    if (entry in unstagedIcons) {
        trailing = trailing " " unstagedIcons[entry]
    }
    return trailing
}

function unquoted(path) {
    if (path !~ /^".*"$/) {
        return path
    }
    return substr(path, 2, length(path) - 2)
}
