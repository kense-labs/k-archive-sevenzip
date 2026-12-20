import std;
import archive_sevenzip from "..";

fn main() {
    var meta = archive_sevenzip::EntryMeta { .. };
    let hdr: u8[16] = [0x37, 0x7a, 0xbc, 0xaf, 0x27, 0x1c, 0, 4, 4, 0, 0, 0, 1, 2, 3, 4];
    assert(archive_sevenzip::extract_entry(hdr, "src/main.k", 64, meta) == 0);
    assert(meta.minor == 4 && meta.data_size == 4 && meta.path[..] == "src/main.k");

    // Path traversal blocked
    let rc_t = archive_sevenzip::extract_entry(hdr, "../etc/passwd", 64, meta);
    assert(rc_t == 2 && archive_sevenzip::sevenzip_diagnostic(rc_t) == "unsafe_entry_path" && meta.data_size == 0);

    // Budget cap enforced
    assert(archive_sevenzip::extract_entry(hdr, "a.txt", 2, meta) == 3);

    // Invalid signature, absolute path & diagnostic
    assert(archive_sevenzip::extract_entry("bad", "a.txt", 64, meta) == 1);
    assert(archive_sevenzip::extract_entry(hdr, "/etc/passwd", 64, meta) == 2);
    assert(archive_sevenzip::sevenzip_diagnostic(3) == "bounds_or_budget_exceeded");
    print("E2E OK");
}
