void launch(int value) {
  // ok: cuda-plain-call
  kernel<<<1, 32>>>(value);
  // ok: cuda-plain-call
  kernel<<<1, 32, 0>>>(value);
  // ok: cuda-plain-call
  kernel<<<1, 32, 0, stream>>>(value);
  // ruleid: cuda-plain-call
  kernel(value);
  // ruleid: cuda-plain-call
  other<<<kernel(value), 32>>>();
  // ruleid: cuda-plain-call
  other<<<1, 32>>>(kernel(value));
  // ruleid: cuda-nullary-launch
  idle<<<1, 32>>>();
  // ok: cuda-nullary-launch
  idle();
  // ruleid: cuda-launch-args
  sequence<<<1, 32>>>(1, 2);
  // ok: cuda-launch-args
  sequence(1, 2);
}
