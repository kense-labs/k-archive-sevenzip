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

    // is_sevenzip, is_safe_path, encode_header, extract_payload
    assert(archive_sevenzip::is_sevenzip(hdr) && !archive_sevenzip::is_sevenzip("bad"));
    assert(archive_sevenzip::is_safe_path("dir/a.k") && !archive_sevenzip::is_safe_path("../a.k"));
    var enc: u8[16] = [0; 16];
    assert(archive_sevenzip::encode_header(0, 4, 4, enc) == 0);
    enc[12] = 10; enc[13] = 20; enc[14] = 30; enc[15] = 40;
    var pay: u8[8] = [0; 8];
    var plen: i64 = 0;
    assert(archive_sevenzip::extract_payload(enc, "ok.bin", 16, meta, pay, plen) == 0);
    assert(plen == 4 && pay[0] == 10 && pay[3] == 40);
    print("E2E OK");
}
