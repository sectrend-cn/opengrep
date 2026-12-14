// ruleid: cuda-constant-table
__constant__ float weights[16];
// ok: cuda-constant-table
__device__ float values[16];

// ruleid: cuda-managed-counter
__device__ __managed__ int count;
// ok: cuda-managed-counter
__device__ int total;

__global__ void reduce() {
  // ruleid: cuda-dynamic-shared
  extern __shared__ int scratch[];
  // ok: cuda-dynamic-shared
  __shared__ int local_scratch[32];
}
