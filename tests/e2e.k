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

    // CRLF, blank line, paragraph, output overflow & diagnostics
    assert(doc_commonmark::render_markup("# H\r\n\nplain text\r\n", r2) == 0 && r2.html[..] == "<h1>H</h1><p>plain text</p>");
    var big: u8[>..] = [];
    for i in 520 { big.push(97); }
    assert(doc_commonmark::render_markup(big[..], r2) == 3);
    assert(doc_commonmark::commonmark_diagnostic(0) == "ok");
    assert(doc_commonmark::commonmark_diagnostic(2) == "invalid_heading_level");
    assert(doc_commonmark::commonmark_diagnostic(3) == "output_overflow");
    var esc = str("");
    doc_commonmark::escape_html("a < b & c > d", esc);
    assert(esc == "a &lt; b &amp; c &gt; d");
    let sample = "# Title\n- item\n```\ncode\n```";
    assert(doc_commonmark::count_headings(sample) == 1);
    assert(doc_commonmark::count_code_blocks(sample) == 1);
    assert(doc_commonmark::is_valid_commonmark(sample));
    assert(!doc_commonmark::is_valid_commonmark("```\nunclosed"));
    assert(!doc_commonmark::is_valid_commonmark("####### bad"));
    var plain = str("");
    doc_commonmark::strip_markup(sample, plain);
    assert(plain == "Title\nitem\ncode");
    print("E2E OK");
}
