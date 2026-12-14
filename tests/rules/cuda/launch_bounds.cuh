// ruleid: cuda-large-launch-bound
__global__ void __launch_bounds__(1024) fill() {}
// ruleid: cuda-large-launch-bound
__global__ void __launch_bounds__(768, 2) copy(int *data) {}
// ruleid: cuda-large-launch-bound
__global__ void __launch_bounds__(1024, 1, 2) reduce(int *data, int n) {}
// ok: cuda-large-launch-bound
__global__ void __launch_bounds__(512, 2) small() {}
// ok: cuda-large-launch-bound
__global__ void unbounded() {}
