// ruleid: cuda-aligned-struct
struct __align__(16) Aligned { int *data; };
// ruleid: cuda-aligned-field
struct Field { __align__(16) int *data; };
// ok: cuda-aligned-struct, cuda-aligned-field
struct __align__(8) Smaller { int *data; };
// ok: cuda-aligned-struct, cuda-aligned-field
struct Plain { int *data; };
// ok: cuda-aligned-struct, cuda-aligned-field
__align__(16) struct Element { int *data; } element;
