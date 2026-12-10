void run() {
  // ruleid: cuda-device-lambda
  auto device = [] __device__ (int x) { return x; };
  // ruleid: cuda-device-lambda, cuda-host-device-lambda
  auto both = [] __host__ __device__ (int x) { return x; };
  // ok: cuda-device-lambda, cuda-host-device-lambda
  auto host = [] __host__ (int x) { return x; };
  // ok: cuda-device-lambda, cuda-host-device-lambda
  auto plain = [] (int x) { return x; };
}
