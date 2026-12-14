__device__ int read(int *p) {
  // ERROR: match
  int a = ({ load(p); });
  int b = (load(p));
  return a + b;
}
