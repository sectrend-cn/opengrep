struct Item {
  int x;
  __device__ Item(int n) : x(n) {}
  __device__ Item() { x = 0; }
};
