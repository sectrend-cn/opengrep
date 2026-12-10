void run() {
  // ruleid: cuda-braced-launch
  kernel<<<{2, 3}, {4, 5}>>>();
  // ok: cuda-braced-launch
  kernel<<<{2, 3}, {4, 6}>>>();
  // ok: cuda-braced-launch
  kernel<<<3, 5>>>();
}
