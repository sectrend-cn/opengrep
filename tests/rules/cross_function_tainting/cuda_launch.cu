__global__ void kernel(int value) {
}

void launch(int stream) {
  // ruleid: cuda-launch-argument-taint
  kernel<<<1, 32, 0, stream>>>(source());
  // ok: cuda-launch-argument-taint
  kernel<<<1, 32, 0, stream>>>(safe());
  // ruleid: cuda-launch-stream-taint
  kernel<<<1, 32, 0, source()>>>(safe());
  // ok: cuda-launch-stream-taint
  kernel<<<1, 32, 0, stream>>>(safe());
}
