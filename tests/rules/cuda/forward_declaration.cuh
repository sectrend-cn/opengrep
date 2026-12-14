// ruleid: cuda-aligned-forward-declaration
struct __align__(16) Vector;
// ok: cuda-aligned-forward-declaration
struct Ordinary;
// ok: cuda-aligned-forward-declaration
struct __align__(8) Smaller;
// ok: cuda-aligned-forward-declaration
struct __align__(16) Defined {};
// ok: cuda-aligned-forward-declaration
__device__ int value;
