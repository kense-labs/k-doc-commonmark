namespace doc_commonmark_core;

import std;

inline fn _k_sub(b: const u8[:], a: i64, c: i64) -> const u8[:] {
    let lo = if a < 0 { 0 } else if a > b.len { b.len } else { a };
    let hi = if c < lo { lo } else if c > b.len { b.len } else { c };
    return b[lo..hi];
}
inline fn append_escaped(dst: u8[>..]&, s: const u8[:]) {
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

inline fn count_hashes(line: const u8[:]) -> i64 {
    var n: i64 = 0;
    while n < line.len && line[n] == 35 {
        n += 1;
    }
    return n;
}
