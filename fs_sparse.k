namespace fs_sparse;
import std;
import .internal.fs_sparse_core;

struct Extent {
    offset: i64 = 0,
    length: i64 = 0,
}

struct SparseFile {
    size:      i64      = 16,
    allocated: bool[64] = [false; 64],
}

inline fn sparse_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    return "range out of sparse file bounds";
}

inline fn write_extent(sf: SparseFile&, start: i64, len: i64) -> i64 {
    if sf.size < 0 || sf.size > 64 || start < 0 || len < 0 || start + len > sf.size {
        return 1;
    }
    for i in start..start + len { sf.allocated[(i) & 63] = true; }
    return 0;
}

inline fn punch_hole(sf: SparseFile&, start: i64, len: i64) -> i64 {
    if sf.size < 0 || sf.size > 64 || start < 0 || len < 0 || start + len > sf.size {
        return 1;
    }
    for i in start..start + len { sf.allocated[(i) & 63] = false; }
    return 0;
}

inline fn is_allocated(sf: SparseFile&, offset: i64) -> bool {
    if sf.size < 0 || sf.size > 64 || offset < 0 || offset >= sf.size { return false; }
    return sf.allocated[offset & 63];
}

inline fn seek_data(sf: SparseFile&, offset: i64) -> i64 {
    if sf.size < 0 || sf.size > 64 || offset < 0 || offset >= sf.size { return -1; }
    var i = offset;
    while i < sf.size {
        if sf.allocated[i & 63] { return i; }
        i += 1;
    }
    return -1;
}

inline fn seek_hole(sf: SparseFile&, offset: i64) -> i64 {
    if sf.size < 0 || sf.size > 64 || offset < 0 || offset >= sf.size { return -1; }
    var i = offset;
    while i < sf.size {
        if !sf.allocated[i & 63] { return i; }
        i += 1;
    }
    return sf.size;
}

inline fn hole_bytes(sf: SparseFile&, start: i64, end_pos: i64) -> i64 {
    if sf.size < 0 || sf.size > 64 || start < 0 || end_pos < start || end_pos > sf.size {
        return -1;
    }
    return (end_pos - start) - fs_sparse_core::count_allocated(sf.allocated, start, end_pos);
}

inline fn truncate_sparse(sf: SparseFile&, new_size: i64) -> i64 {
    if new_size < 0 || new_size > 64 { return 1; }
    if new_size < sf.size {
        for i in new_size..sf.size { sf.allocated[i & 63] = false; }
    }
    sf.size = new_size;
    return 0;
}

inline fn data_extents(sf: SparseFile&, start: i64, end_pos: i64, extents: Extent[>..]&, data_bytes: i64&) -> i64 {
    data_bytes = 0;
    if sf.size < 0 || sf.size > 64 { return 1; }
    if start < 0 || end_pos < start || end_pos > sf.size {
        return 1;
    }
    var i = start;
    while i < end_pos {
        if sf.allocated[i & 63] {
            let run_start = i;
            while i < end_pos && sf.allocated[i & 63] { i += 1; }
            let run_len = i - run_start;
            extents.push(Extent { offset: run_start, length: run_len });
            data_bytes += run_len;
        } else {
            i += 1;
        }
    }
    return 0;
}

inline fn verify_bytes(sf: SparseFile&, s: i64, e: i64, got: i64) -> bool {
    return fs_sparse_core::count_allocated(sf.allocated, s, e) == got;
}
