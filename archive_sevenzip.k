namespace archive_sevenzip;

import std;
import .internal.archive_sevenzip_core;

struct EntryMeta {
    major:     i64      = 0,
    minor:     i64      = 0,
    path:      u8[..63] = "",
    data_size: i64      = 0,
}

inline fn sevenzip_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid_7z_signature"; }
    if rc == 2 { return "unsafe_entry_path"; }
    return "bounds_or_budget_exceeded";
}

inline fn extract_entry(header: const u8[:], entry_path: const u8[:], max_bytes: i64, out: EntryMeta&) -> i64 {
    out = EntryMeta { .. };
    if !archive_sevenzip_core::has_7z_sig(header) {
        return 1;
    }
    if !archive_sevenzip_core::is_safe_rel_path(entry_path) {
        return 2;
    }
    let maj = archive_sevenzip_core::_k_at(header[..], 6) as i64;
    let min_v = archive_sevenzip_core::_k_at(header[..], 7) as i64;
    let dsz = archive_sevenzip_core::_k_at(header[..], 8) | ((archive_sevenzip_core::_k_at(header[..], 9) as i64) << 8) | ((archive_sevenzip_core::_k_at(header[..], 10) as i64) << 16) | ((archive_sevenzip_core::_k_at(header[..], 11) as i64) << 24);
    if dsz < 0 || dsz > max_bytes || 12 + dsz > header.len {
        return 3;
    }
    out = EntryMeta { major: maj, minor: min_v, path: entry_path, data_size: dsz };
    return 0;
}
