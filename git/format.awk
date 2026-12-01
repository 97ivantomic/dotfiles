# Measures and pads text by UTF-8 characters and names days relative to today and yesterday.
BEGIN {
    # awk may count bytes rather than characters; these bytes continue a UTF-8 character.
    for (i = 128; i < 192; i++) {
        continuationBytes = continuationBytes sprintf("%c", i)
    }
}

# Returns "Today", "Yesterday" or the weekday, then the day and month, and the year when it isn't this year.
function dayHeader(isoDate, weekday, dayOfMonth, month,    header) {
    header = (isoDate == today ? "Today" : isoDate == yesterday ? "Yesterday" : weekday) ", " (dayOfMonth + 0) " " month
    if (substr(isoDate, 1, 4) != substr(today, 1, 4)) {
        header = header " " substr(isoDate, 1, 4)
    }
    return header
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
