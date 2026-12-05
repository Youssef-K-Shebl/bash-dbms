
format_table() {
    awk -F: '
    {
        for (i = 1; i <= NF; i++) {
            if (length($i) > width[i])
                width[i] = length($i)
        }

        rows[NR] = $0
        if (NF > max_fields)
            max_fields = NF
    }

    END {
        for (i = 1; i <= max_fields; i++) {
            separator = separator "+"
            for (j = 1; j <= width[i] + 2; j++)
                separator = separator "-"
        }
        separator = separator "+"

        print separator

        for (r = 1; r <= NR; r++) {
            printf "|"
            fields_count = split(rows[r], fields, ":")

            for (i = 1; i <= max_fields; i++) {
                printf " %-*s |", width[i], fields[i]
            }

            print ""

            if (r == 1)
                print separator
        }

        print separator
    }'
}
