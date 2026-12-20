import std;
import doc_commonmark from "..";

fn main() {
    var res = doc_commonmark::RenderOut { .. };
    let rc = doc_commonmark::render_markup("# Title\n- a & b\n```\nx < y\n```", res);
    assert(rc == 0 && res.headings == 1 && res.code_blocks == 1);
    assert(res.html[..] == "<h1>Title</h1><li>a &amp; b</li><pre><code>x &lt; y\n</code></pre>");

    let rc_u = doc_commonmark::render_markup("```\nunclosed", res);
    assert(rc_u == 1 && doc_commonmark::commonmark_diagnostic(rc_u) == "unclosed_code_fence");
    assert(res.headings == 1);

    var r2 = doc_commonmark::RenderOut { .. };
    assert(doc_commonmark::render_markup("####### too deep", r2) == 2);
    print("E2E OK");
}
