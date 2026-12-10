// ruleid: cuda-launch-bounds-three
__global__ void __launch_bounds__(128, 2, 4) kernel_a() {}
// ok: cuda-launch-bounds-three
__global__ void __launch_bounds__(128, 2, 8) kernel_b() {}
// ok: cuda-launch-bounds-three
__global__ void __launch_bounds__(128, 2) kernel_c() {}
// ok: cuda-launch-bounds-three
__global__ void __launch_bounds__(128) kernel_d() {}
