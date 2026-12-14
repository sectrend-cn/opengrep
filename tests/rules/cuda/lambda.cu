void run() {
  // ruleid: cuda-device-lambda
  auto device = [] __device__ (int x) { return x; };
  // ruleid: cuda-device-lambda
  auto both = [] __host__ __device__ (int x) { return x; };
  // ok: cuda-device-lambda
  auto host = [] __host__ (int x) { return x; };
}

__device__ void outer() {
  // ok: cuda-device-lambda
  auto plain = [] (int x) { return x; };
}
