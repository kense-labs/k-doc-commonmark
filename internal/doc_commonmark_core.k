namespace doc_commonmark_core;

import std;

fn append_escaped(dst: u8[>..]&, s: const u8[:]) {
    for i in s.len {
        let b = s[i];
        if b == 60 {
            dst.append("&lt;");
        } else if b == 62 {
            dst.append("&gt;");
        } else if b == 38 {
            dst.append("&amp;");
        } else {
            dst.push(b);
        }
    }
}

fn count_hashes(line: const u8[:]) -> i64 {
    var n: i64 = 0;
    while n < line.len && line[n] == 35 {
        n += 1;
    }
    return n;
}
