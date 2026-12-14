void run(int n, cudaStream_t stream) {
  // ruleid: cuda-implicit-stream
  clear<<<1, 32>>>();
  // ruleid: cuda-implicit-stream
  reduce<float><<<dim3(n), 128, n * sizeof(float)>>>(data);
  // ok: cuda-implicit-stream
  clear<<<1, 32, 0, 0>>>();
  // ok: cuda-implicit-stream
  reduce<float><<<dim3(n), 128, 0, stream>>>(data);
  // ok: cuda-implicit-stream
  clear();
}
