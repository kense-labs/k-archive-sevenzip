namespace archive_sevenzip_core;

import std;

inline fn _k_at(b: const u8[:], i: i64) -> u8 {
    return if i >= 0 && i < b.len { b[i] } else { 0 };
}

inline fn _k_find2(s: const u8[:], c0: u8, c1: u8) -> i64 {
    var i: i64 = 0;
    while i + 1 < s.len { if s[i] == c0 && s[i + 1] == c1 { return i; } i += 1; }
    return -1;
}
inline fn has_7z_sig(buf: const u8[:]) -> bool {
    return buf.len >= 12
        && buf[0] == 0x37
        && buf[1] == 0x7a
        && buf[2] == 0xbc
        && buf[3] == 0xaf
        && buf[4] == 0x27
        && buf[5] == 0x1c;
}

inline fn is_safe_rel_path(path: const u8[:]) -> bool {
    if path.len == 0 || path.len > 63 || path[0] == 47 || path[0] == 92 {
        return false;
    }
    if _k_find2(path, 46, 46) >= 0 {
        return false;
    }
    return true;
}
