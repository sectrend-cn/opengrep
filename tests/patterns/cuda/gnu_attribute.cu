__global__ void buffer(int *a) {
  // ERROR: match
  int *p __attribute__((cleanup(drop))) = a;
  int *q __attribute__((cleanup(keep))) = a;
  int *r = a;
}
