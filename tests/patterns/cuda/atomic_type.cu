// ERROR: match
__global__ void update(_Atomic(int) *p) {}
__global__ void plain(int *p) {}
__global__ void other(_Atomic(float) *p) {}
