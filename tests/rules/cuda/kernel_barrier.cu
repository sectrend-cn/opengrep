__global__ void count(int n) {
  // ruleid: cuda-kernel-barrier
  __syncthreads();
  // ruleid: cuda-kernel-barrier
  int active = __syncthreads_count(threadIdx.x < n);
  // ok: cuda-kernel-barrier
  __syncwarp();
}

__device__ void helper() {
  // ok: cuda-kernel-barrier
  __syncthreads();
}
