int __device__;
int __global__(int x) { return __device__ + (x << 1); }
