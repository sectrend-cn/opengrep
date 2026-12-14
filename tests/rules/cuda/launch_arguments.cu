void run(int n, cudaStream_t stream) {
  // ruleid: cuda-launch-arguments
  clear<<<1, 32>>>();
  // ruleid: cuda-launch-arguments
  scale<<<{2, 3}, {16, 8}, 64>>>(data);
  // ruleid: cuda-launch-arguments
  ops::reduce<float, 2><<<dim3(n), 128, 0, stream>>>(data, n);
  // ok: cuda-launch-arguments
  ops::reduce<float, 2>(data, n);
  // ok: cuda-launch-arguments
  const char *example = "clear<<<1, 32>>>()";
}
