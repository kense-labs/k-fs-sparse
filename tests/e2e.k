import std;
import fs_sparse from "..";

fn main() {
    var sf = fs_sparse::SparseFile { size: 16, .. };
    // 01: write [2,10), punch hole [5,7) -> two extents [2,5) and [7,10)
    assert(fs_sparse::write_extent(sf, 2, 8) == 0);
    assert(fs_sparse::punch_hole(sf, 5, 2) == 0);
    var exts: fs_sparse::Extent[>..] = [];
    var tot:  i64                    = 0;
    assert(fs_sparse::data_extents(sf, 0, 16, exts, tot) == 0);
    assert(exts.len == 2 && exts[0].offset == 2 && exts[0].length == 3 && exts[1].offset == 7 && exts[1].length == 3 && tot == 6);

    // 02: seek_data, seek_hole, is_allocated, hole_bytes, truncate_sparse
    assert(!fs_sparse::is_allocated(sf, 0) && fs_sparse::is_allocated(sf, 2) && !fs_sparse::is_allocated(sf, 5));
    assert(fs_sparse::seek_data(sf, 0) == 2 && fs_sparse::seek_data(sf, 5) == 7 && fs_sparse::seek_data(sf, 10) == -1);
    assert(fs_sparse::seek_hole(sf, 2) == 5 && fs_sparse::seek_hole(sf, 7) == 10);
    assert(fs_sparse::hole_bytes(sf, 0, 16) == 10 && fs_sparse::hole_bytes(sf, 2, 10) == 2);
    assert(fs_sparse::truncate_sparse(sf, 8) == 0 && sf.size == 8 && fs_sparse::seek_data(sf, 7) == 7 && fs_sparse::seek_hole(sf, 7) == 8);

    // 03: out of bounds diagnostic
    var ex2: fs_sparse::Extent[>..] = [];
    let rc_oob = fs_sparse::data_extents(sf, 0, 20, ex2, tot);
    assert(rc_oob == 1 && fs_sparse::sparse_diagnostic(rc_oob) == "range out of sparse file bounds");

    // 04: empty window [4,4) returns 0 extents
    assert(fs_sparse::data_extents(sf, 4, 4, ex2, tot) == 0 && ex2.len == 0 && tot == 0);

    // 05: invalid write_extent / punch_hole bounds & ok diagnostic
    assert(fs_sparse::write_extent(sf, -1, 2) == 1);
    assert(fs_sparse::punch_hole(sf, 0, 99) == 1);
    assert(fs_sparse::sparse_diagnostic(0) == "ok");
    print("E2E OK");
}
