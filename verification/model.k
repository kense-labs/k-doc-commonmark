import std;
import doc_commonmark from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    for h_lvl in 1..8 {
        for has_fence in 2 {
            for close_fence in 2 {
                var md = str("");
                for j in h_lvl {
                    md.push(35);
                }
                md.append(" Heading\n");
                if has_fence == 1 {
                    md.append("```\ncode\n");
                    if close_fence == 1 {
                        md.append("```");
                    }
                }
                let expected = h_lvl <= 6 && (has_fence == 0 || close_fence == 1);
                var out = doc_commonmark::RenderOut { .. };
                let rc = doc_commonmark::render_markup(md[..], out);
                let actual = rc == 0;
                let post = if expected {
                    out.headings == 1 && out.code_blocks == has_fence
                } else {
                    out.headings == 0 && rc != 0
                };
                law(idx, expected, actual, post);
                idx += 1;
            }
        }
    }
    let sample = "# H\n- a\n```\nc\n```";
    var esc = str(""); doc_commonmark::escape_html("x<y", esc);
    var plain = str(""); doc_commonmark::strip_markup(sample, plain);
    let ok_api = esc == "x&lt;y"
        && doc_commonmark::count_headings(sample) == 1
        && doc_commonmark::count_code_blocks(sample) == 1
        && doc_commonmark::is_valid_commonmark(sample)
        && !doc_commonmark::is_valid_commonmark("```\nx")
        && plain == "H\na\nc";
    law(idx, true, ok_api, ok_api);
}
