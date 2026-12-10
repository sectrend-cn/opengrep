// ruleid: cuda-struct-align-eight
struct __align__(8) Eight { int x; };
// ok: cuda-struct-align-eight
struct __align__(16) Sixteen { int x; };
// ok: cuda-struct-align-eight
struct Bare { int x; };
// ruleid: cuda-struct-align-eight
typedef struct __align__(8) Tagged { int x; } Alias;
// ok: cuda-struct-align-eight
__align__(8) struct Object { int x; } object;
