__global__ void kernel(int first, int second) {
  // ok: cuda-launch-parameters
  consume(first);
  // ruleid: cuda-launch-parameters
  consume(second);
}

void launch(int clean) {
  kernel<<<source(), 32, 0, source()>>>(clean, source());
}
