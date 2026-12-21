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

inline fn is_sevenzip(buf: const u8[:]) -> bool {
    return archive_sevenzip_core::has_7z_sig(buf);
}

inline fn is_safe_path(path: const u8[:]) -> bool {
    return archive_sevenzip_core::is_safe_rel_path(path);
}

inline fn encode_header(major: i64, minor: i64, data_size: i64, out: u8[:]) -> i64 {
    if out.len < 12 || data_size < 0 {
        return 3;
    }
    out[0] = 0x37;
    out[1] = 0x7a;
    out[2] = 0xbc;
    out[3] = 0xaf;
    out[4] = 0x27;
    out[5] = 0x1c;
    out[6] = (major & 0xff) as! u8;
    out[7] = (minor & 0xff) as! u8;
    out[8] = (data_size & 0xff) as! u8;
    out[9] = ((data_size >> 8) & 0xff) as! u8;
    out[10] = ((data_size >> 16) & 0xff) as! u8;
    out[11] = ((data_size >> 24) & 0xff) as! u8;
    return 0;
}

inline fn extract_entry(header: const u8[:], entry_path: const u8[:], max_bytes: i64, out: EntryMeta&) -> i64 {
    out.major = 0;
    out.minor = 0;
    out.path = "";
    out.data_size = 0;
    if !archive_sevenzip_core::has_7z_sig(header) {
        return 1;
    }
    if !archive_sevenzip_core::is_safe_rel_path(entry_path) {
        return 2;
    }
    let maj = header[6] as i64;
    let min_v = header[7] as i64;
    let dsz = header[8] | ((header[9] as i64) << 8) | ((header[10] as i64) << 16) | ((header[11] as i64) << 24);
    if dsz < 0 || dsz > max_bytes || 12 + dsz > header.len {
        return 3;
    }
    out.major = maj;
    out.minor = min_v;
    out.path = entry_path;
    out.data_size = dsz;
    return 0;
}

inline fn extract_payload(header: const u8[:], entry_path: const u8[:], max_bytes: i64, out: EntryMeta&, payload: u8[:], out_len: i64&) -> i64 {
    out_len = 0;
    let rc = extract_entry(header, entry_path, max_bytes, out);
    if rc != 0 {
        return rc;
    }
    if out.data_size > payload.len {
        out.data_size = 0;
        return 3;
    }
    for i in out.data_size {
        payload[i] = header[12 + i];
    }
    out_len = out.data_size;
    return 0;
}
