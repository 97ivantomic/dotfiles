# Replaces the first tab-separated field, a Unix timestamp, with the time since then in minutes, hours, days, months or
# years, e.g. "5m", "3h", "2d", "4mo", "1y", right-aligned and wrapped in dim and reset when given.
# Expects now as a Unix timestamp.
BEGIN {
    FS = OFS = "\t"
}

{
    ages[NR] = age(now - $1)
    $1 = ""
    lines[NR] = substr($0, 2)
    width = length(ages[NR]) > width ? length(ages[NR]) : width
}

END {
    for (i = 1; i <= NR; i++) {
        printf "%s%*s%s\t%s\n", dim, width, ages[i], reset, lines[i]
    }
}

function age(seconds,    minutes, days) {
    minutes = int(seconds / 60)
    days = int(minutes / 1440)
    if (minutes < 60) {
        return minutes "m"
    }
    if (minutes < 1440) {
        return int(minutes / 60) "h"
    }
    if (days < 30) {
        return days "d"
    }
    if (days < 365) {
        return int(days / 30) "mo"
    }
    return int(days / 365) "y"
}
