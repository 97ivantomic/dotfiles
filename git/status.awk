# Lists short status entries by path, or when isTree is set draws them as a directory tree, keeping siblings in order of
# first appearance.
# Expects "XY path" lines, with or without colour codes around XY.
# The status of each entry goes in a gutter on the left. A renamed entry goes under the directory of its new path.
# Puts dirColor on the directories of the tree, and in the list on the slashes of each path.
# When hasIcons is set, shows Nerd Font Octicons instead of status letters: one in stagedColor for a staged change and
# one in unstagedColor for an unstaged change, or for an untracked or conflicted entry. The list has them in a staged
# and an unstaged gutter column, leaving out a column no entry uses; the tree has no gutter and puts them after the
# name.
BEGIN {
    colorCode = sprintf("%c", 27) "\\[[0-9;]*m"
    # Node 0 is the root, which is not drawn.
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
    path = substr(plain, 4)
    status = substr($0, 1, length($0) - length(path))
    origin = ""
    arrow = index(path, " -> ")
    if (arrow) {
        origin = substr(path, 1, arrow + 3)
        path = substr(path, arrow + 4)
    }
    path = unquoted(path)
    # A directory entry ends in a slash, which stays on its name.
    trailingSlash = ""
    if (sub(/\/$/, "", path)) {
        trailingSlash = "/"
    }
    partCount = split(path, parts, "/")
    parent = 0
    name = parts[partCount] trailingSlash
    if (isTree) {
        for (i = 1; i < partCount; i++) {
            parent = dirNode(parent, parts[i])
        }
    } else {
        name = path trailingSlash
        gsub(/\//, dirColor "/" reset, name)
    }
    entry = addChild(parent, origin name)
    statuses[entry] = status
    setIcons(entry, code)
}

END {
    printChildren(0, "")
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
