import std;
import fs_sparse from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var sf = fs_sparse::SparseFile { size: 8, .. };
    let _ = fs_sparse::write_extent(sf, 1, 3);
    let _ = fs_sparse::write_extent(sf, 6, 2);
    var k: i64 = 0;
    for s in -1..9 {
        for e in 0..10 {
            if (s + e) % 3 != 0 && s != e { continue; }
            let want = s >= 0 && e >= s && e <= 8;
            var exts: fs_sparse::Extent[>..] = [];
            var tot:  i64                    = -1;
            let rc = fs_sparse::data_extents(sf, s, e, exts, tot);
            var ok = true;
            if want {
                if rc != 0 || !fs_sparse::verify_bytes(sf, s, e, tot) { ok = false; }
            } else {
                if rc == 0 || exts.len != 0 || tot != 0 { ok = false; }
            }
            law(k, want, rc == 0, ok);
            k += 1;
        }
    }
    let sd = fs_sparse::seek_data(sf, 0);
    let sh = fs_sparse::seek_hole(sf, 1);
    let hb = fs_sparse::hole_bytes(sf, 0, 8);
    let al = fs_sparse::is_allocated(sf, 2);
    let tr = fs_sparse::truncate_sparse(sf, 5);
    law(k, true, tr == 0, sd == 1 && sh == 4 && hb == 3 && al && sf.size == 5);
}
