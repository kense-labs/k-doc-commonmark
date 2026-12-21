namespace doc_commonmark;

import std;
import .internal.doc_commonmark_core;

struct RenderOut {
    html:        u8[..511] = "",
    headings:    i64       = 0,
    code_blocks: i64       = 0,
}

inline fn commonmark_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 {
        return "ok";
    }
    if rc == 1 {
        return "unclosed_code_fence";
    }
    if rc == 2 {
        return "invalid_heading_level";
    }
    return "output_overflow";
}

fn render_markup(md: const u8[:], out: RenderOut&) -> i64 {
    var buf = str("");
    var headings:    i64 = 0;
    var code_blocks: i64 = 0;
    var in_fence = false;

    for raw in split(md, '\n') {
        var line = raw;
        if line.len > 0 && line[line.len - 1] == 13 {
            line = doc_commonmark_core::_k_sub(line[..], 0, line.len - 1);
        }
        if starts_with(line, "```") {
            if !in_fence {
                in_fence = true;
                buf.append("<pre><code>");
            } else {
                in_fence = false;
                buf.append("</code></pre>");
                code_blocks += 1;
            }
            continue;
        }
        if in_fence {
            doc_commonmark_core::append_escaped(buf, line);
            buf.push(10);
            continue;
        }
        if line.len == 0 {
            continue;
        }
        let h = doc_commonmark_core::count_hashes(line);
        if h > 0 && h < line.len && line[h] == 32 {
            if h > 6 {
                return 2;
            }
            let lvl = (48 + h) as! u8;
            buf.append("<h");
            buf.push(lvl);
            buf.push(62);
            doc_commonmark_core::append_escaped(buf, doc_commonmark_core::_k_sub(line[..], h + 1, line.len));
            buf.append("</h");
            buf.push(lvl);
            buf.push(62);
            headings += 1;
        } else if starts_with(line, "- ") {
            buf.append("<li>");
            doc_commonmark_core::append_escaped(buf, doc_commonmark_core::_k_sub(line[..], 2, line.len));
            buf.append("</li>");
        } else {
            buf.append("<p>");
            doc_commonmark_core::append_escaped(buf, line);
            buf.append("</p>");
        }
    }
    let unclosed = in_fence;
    if unclosed {
        return 1;
    }
    if buf.len > 511 {
        return 3;
    }
    out = RenderOut { html: buf[..], headings: headings, code_blocks: code_blocks };
    return 0;
}

inline fn escape_html(src: const u8[:], out: u8[>..]&) {
    out.clear();
    doc_commonmark_core::append_escaped(out, src);
}

fn count_headings(md: const u8[:]) -> i64 {
    var count: i64 = 0;
    var in_fence = false;
    for raw in split(md, '\n') {
        var line = raw;
        if line.len > 0 && line[line.len - 1] == 13 {
            line = doc_commonmark_core::_k_sub(line[..], 0, line.len - 1);
        }
        if starts_with(line, "```") {
            in_fence = !in_fence;
            continue;
        }
        if in_fence || line.len == 0 { continue; }
        let h = doc_commonmark_core::count_hashes(line);
        if h >= 1 && h <= 6 && h < line.len && line[h] == 32 {
            count += 1;
        }
    }
    return count;
}

fn count_code_blocks(md: const u8[:]) -> i64 {
    var count: i64 = 0;
    var in_fence = false;
    for raw in split(md, '\n') {
        var line = raw;
        if line.len > 0 && line[line.len - 1] == 13 {
            line = doc_commonmark_core::_k_sub(line[..], 0, line.len - 1);
        }
        if starts_with(line, "```") {
            if in_fence { count += 1; }
            in_fence = !in_fence;
        }
    }
    return count;
}

fn is_valid_commonmark(md: const u8[:]) -> bool {
    var in_fence = false;
    for raw in split(md, '\n') {
        var line = raw;
        if line.len > 0 && line[line.len - 1] == 13 {
            line = doc_commonmark_core::_k_sub(line[..], 0, line.len - 1);
        }
        if starts_with(line, "```") {
            in_fence = !in_fence;
            continue;
        }
        if in_fence || line.len == 0 { continue; }
        let h = doc_commonmark_core::count_hashes(line);
        if h > 6 && h < line.len && line[h] == 32 {
            return false;
        }
    }
    return !in_fence;
}

fn strip_markup(md: const u8[:], out: u8[>..]&) {
    out.clear();
    var in_fence = false;
    var first = true;
    for raw in split(md, '\n') {
        var line = raw;
        if line.len > 0 && line[line.len - 1] == 13 {
            line = doc_commonmark_core::_k_sub(line[..], 0, line.len - 1);
        }
        if starts_with(line, "```") {
            in_fence = !in_fence;
            continue;
        }
        if !in_fence && line.len == 0 { continue; }
        if !first { out.push(10); }
        first = false;
        if in_fence {
            out.append(line);
            continue;
        }
        let h = doc_commonmark_core::count_hashes(line);
        if h >= 1 && h <= 6 && h < line.len && line[h] == 32 {
            out.append(doc_commonmark_core::_k_sub(line[..], h + 1, line.len));
        } else if starts_with(line, "- ") {
            out.append(doc_commonmark_core::_k_sub(line[..], 2, line.len));
        } else {
            out.append(line);
        }
    }
}
