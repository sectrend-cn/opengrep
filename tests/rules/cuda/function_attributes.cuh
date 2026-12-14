// ruleid: cuda-register-limit
__global__ void __maxnreg__(64) limited() {}
// ok: cuda-register-limit
__global__ void __launch_bounds__(64) bounded() {}

// ruleid: cuda-inline-hint
__host__ __device__ __inline_hint__ int twice(int x) { return x * 2; }
// ok: cuda-inline-hint
__device__ __forceinline__ int increment(int x) { return x + 1; }
// ok: cuda-inline-hint
__host__ __inline_hint__ int previous(int x) { return x - 1; }

// ruleid: cuda-grid-constant
__global__ void uniform(const __grid_constant__ int n) {}
// ok: cuda-grid-constant
__global__ void ordinary(const int n) {}
