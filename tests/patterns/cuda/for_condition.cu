__global__ void run(int n) {
  // ERROR: match
  for (int i = 0; bool keep = i < n; ++i) {}
  bool keep;
  for (int i = 0; keep = i < n; ++i) {}
}
