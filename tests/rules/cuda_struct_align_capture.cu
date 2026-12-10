// ruleid: cuda-struct-align-capture
struct __align__(16) Aligned { int x; };
// ok: cuda-struct-align-capture
struct __align__(8) Other { int x; };
// ok: cuda-struct-align-capture
struct Bare { int x; };
