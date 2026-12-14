void run(int n) {
  // ruleid: cuda-width-call
  fill<<<width(n), 32>>>(data);
  // ruleid: cuda-width-call
  fill<<<1, 32>>>(width(n));
  // ruleid: cuda-width-call
  int columns = width(n);
  // ok: cuda-width-call
  width<<<1, 32>>>(n);
}
