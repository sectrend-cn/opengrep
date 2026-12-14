void run(cudaStream_t stream) {
  copy<<<1, 32, 0,
         // ruleid: cuda-explicit-stream
         stream>>>(data);
  // ruleid: cuda-explicit-stream
  copy<<<1, 32, 0, 0>>>(data);
  // ok: cuda-explicit-stream
  copy<<<1, 32, 0>>>(stream);
  // ok: cuda-explicit-stream
  copy<<<1, 32>>>(data);
  // ok: cuda-explicit-stream
  copy(1, 32, 0, stream);
}
