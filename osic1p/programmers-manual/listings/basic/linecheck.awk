# linecheck.awk -- every BASIC line at most 60 characters, numbers going up.
length > 60 {
    print FILENAME ": line too long: " $0
    bad = 1
}
{
    n = $1 + 0
    if (FNR > 1 && n <= last) {
        print FILENAME ": out of order: " $0
        bad = 1
    }
    last = n
}
END { exit bad }
