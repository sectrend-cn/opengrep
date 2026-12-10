__constant__ int table[4];
__managed__ int managed_value;
__device__ int device_value;

typedef struct __align__(16) aligned_float {
  float value;
} aligned_float;

__global__ void __launch_bounds__(256, 2) kernel(const __grid_constant__ int value) {
  __shared__ __align__(16) float red[32];
  __local__ int local_value;
  red[threadIdx.x] = value + local_value;
  // ruleid: cuda-syncthreads
  __syncthreads();
}

__host__ __device__ __noinline__ int helper(int value) {
  return value;
}

__host__ __device__ __forceinline__ int inline_helper(int value) {
  return value;
}
