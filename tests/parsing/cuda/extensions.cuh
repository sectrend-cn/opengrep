#pragma once
__device__ int value;
__device__ int compute(int x);
__global__ void kernel(const __grid_constant__ int n);
__device__ __constant__ float weights[16];
__device__ __managed__ int counter;
struct __align__(16) Vector {
    __align__(8) int lanes[2];
};

__host__ __device__ __forceinline__ int twice(int x) { return x * 2; }
__device__ __noinline__ int compute(int x) { return twice(x); }
__device__ __inline_hint__ int next(int x) { return x + 1; }

template <class T>
__global__ void __launch_bounds__(256, 2, 1) reduce(T *__restrict__ dst, const T *src) {
    extern __shared__ __align__(16) unsigned char scratch[];
    __local__ T local;
    int i = blockIdx.x * blockDim.x + threadIdx.x;
    int stride = blockDim.x * gridDim.x;
    auto lane = [] __device__ (int x) { return x % warpSize; };
    auto inc = [=] __host__ __device__ (int x) { return x + 1; };
    atomicAdd(dst + lane(i), src[i]);
    __syncthreads();
}

__global__ void __cluster_dims__(2, 1, 1) clustered() {}
__global__ void __maxnreg__(32) limited() {}
