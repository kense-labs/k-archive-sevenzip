namespace archive_sevenzip_core;

import std;

fn has_7z_sig(buf: const u8[:]) -> bool {
    return buf.len >= 12
        && buf[0] == 0x37
        && buf[1] == 0x7a
        && buf[2] == 0xbc
        && buf[3] == 0xaf
        && buf[4] == 0x27
        && buf[5] == 0x1c;
}

fn is_safe_rel_path(path: const u8[:]) -> bool {
    if path.len == 0 || path.len > 63 || path[0] == 47 || path[0] == 92 {
        return false;
    }
    if find(path, "..") >= 0 {
        return false;
    }
    return true;
}
