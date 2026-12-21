import std;
import archive_sevenzip from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    for sig_ok in 2 {
        for p_kind in 4 {
            for sz_ok in 2 {
                for bud_ok in 2 {
                    let path = if p_kind == 0 { "dir/file.txt" } else if p_kind == 1 { "../evil" } else if p_kind == 2 { "/abs/path" } else { "" };
                    let decl: u8 = if sz_ok == 1 { 4 } else { 9 };
                    let bud = if bud_ok == 1 { 8 } else { 2 };
                    let buf: u8[16] = [if sig_ok == 1 { 0x37 } else { 0x00 }, 0x7a, 0xbc, 0xaf, 0x27, 0x1c, 0, 4, decl, 0, 0, 0, 1, 2, 3, 4];
                    let expected = sig_ok == 1 && p_kind == 0 && sz_ok == 1 && bud_ok == 1;
                    var out = archive_sevenzip::EntryMeta { .. };
                    let rc = archive_sevenzip::extract_entry(buf, path, bud, out);
                    let actual = rc == 0;
                    let post = if expected { out.data_size == 4 && out.path[..] == "dir/file.txt" } else { out.data_size == 0 && rc != 0 };
                    law(idx, expected, actual, post);
                    idx += 1;
                }
            }
        }
    }
    var enc: u8[16] = [0; 16];
    let erc = archive_sevenzip::encode_header(0, 4, 4, enc);
    enc[12] = 10; enc[13] = 20; enc[14] = 30; enc[15] = 40;
    var meta = archive_sevenzip::EntryMeta { .. };
    var pay: u8[8] = [0; 8];
    var plen: i64 = 0;
    let prc = archive_sevenzip::extract_payload(enc, "ok.bin", 16, meta, pay, plen);
    let rt_ok = erc == 0 && prc == 0 && archive_sevenzip::is_sevenzip(enc) &&
                archive_sevenzip::is_safe_path("ok.bin") && !archive_sevenzip::is_safe_path("../x") &&
                plen == 4 && pay[0] == 10 && pay[3] == 40;
    law(idx, true, erc == 0 && prc == 0, rt_ok);
}
