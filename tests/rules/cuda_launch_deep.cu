void launch() {
  // ruleid: cuda-launch-deep
  observe((kernel<<<nested(), 32>>>(), 1));
  // ruleid: cuda-launch-deep
  observe((kernel<<<1, 32>>>(nested()), 1));
  // ok: cuda-launch-deep
  observe((kernel<<<1, 32>>>(), 1));
}
