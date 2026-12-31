BEGIN { printf "["; first = 1 }
{
    gsub(/^[ \t]+|[ \t]+$/, "");
    if ($0 == "" || $0 ~ /^#/) next;
    col1 = $1;
    sub(/^[^ \t]+[ \t]*/, "");
    title = $0;
    n = length(col1);
    best_pos = 0;
    best_dist = n + 1;
    for (k = 1; k <= n; k++) {
        if (substr(col1, k, 1) == ".") {
            dist = k - (n + 1) / 2;
            if (dist < 0) dist = -dist;
            if (dist < best_dist) {
                best_dist = dist;
                best_pos = k;
            }
        }
    }
    if (best_pos > 0) {
        inst = substr(col1, 1, best_pos - 1);
        cls  = substr(col1, best_pos + 1);
    } else {
        inst = col1;
        cls  = col1;
    }
    gsub(/\\/, "\\\\", inst); gsub(/"/, "\\\"", inst);
    gsub(/\\/, "\\\\", cls);  gsub(/"/, "\\\"", cls);
    gsub(/\\/, "\\\\", title); gsub(/"/, "\\\"", title);
    if (!first) printf ",";
    first = 0;
    printf "{\"inst\":\"%s\",\"cls\":\"%s\",\"title\":\"%s\"}", inst, cls, title;
}
END { printf "]" }
