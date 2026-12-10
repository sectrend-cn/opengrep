void ordinary_call(int value) {
  // ok: cuda-launch-negative
  ordinary_call(value);
}

int shifts(int left, int right) {
  return left << right >> right;
}
