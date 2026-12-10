void launch(int clean) {
  int value = source();
  // ruleid: cuda-launch-config
  kernel<<<value, 32>>>();
  // ruleid: cuda-launch-config
  kernel<<<1, value>>>();
  // ruleid: cuda-launch-config
  kernel<<<1, 32, value>>>();
  // ruleid: cuda-launch-config
  kernel<<<1, 32, 0, value>>>();
  // ruleid: cuda-launch-config
  kernel<<<source(), 32>>>();
  // ruleid: cuda-launch-config
  kernel<<<1, source()>>>();
  // ruleid: cuda-launch-config
  kernel<<<1, 32, source()>>>();
  // ruleid: cuda-launch-config
  kernel<<<1, 32, 0, source()>>>();
  // ok: cuda-launch-config
  kernel<<<clean, 32>>>(value);
  // ok: cuda-launch-config
  kernel<<<1, clean>>>(value);
  // ok: cuda-launch-config
  kernel<<<1, 32, clean>>>(value);
  // ok: cuda-launch-config
  kernel<<<1, 32, 0, clean>>>(value);
}
