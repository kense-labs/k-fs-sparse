namespace fs_sparse_core;
import std;

fn count_allocated(alloc: bool[64], s: i64, e: i64) -> i64 {
    var c: i64 = 0;
    for i in s..e {
        if alloc[i] { c += 1; }
    }
    return c;
}
