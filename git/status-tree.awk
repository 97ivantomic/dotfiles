# Groups short status entries under their parent directory, keeping directories in order of first appearance.
# Expects "XY path" lines, with or without colour codes around XY.
# A renamed entry goes under the directory of its new path.
BEGIN {
    colorCode = sprintf("%c", 27) "\\[[0-9;]*m"
    dirCount = 0
}

{
    plain = $0
    gsub(colorCode, "", plain)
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
    if (!(dir in entries)) {
        dirs[++dirCount] = dir
    }
    entries[dir] = entries[dir] "  " status origin substr(path, length(dir) + 1) "\n"
}

END {
    for (i = 1; i <= dirCount; i++) {
        print (dirs[i] == "" ? "./" : dirs[i])
        printf "%s", entries[dirs[i]]
    }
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
