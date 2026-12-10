__global__ void kernel(int *out) {
  out[threadIdx.x] = 0;
}

template <typename T>
__global__ void template_kernel(T *out) {
}

void launch(int *out, int grid, int block, int shared, int stream) {
  // ruleid: cuda-launch
  kernel<<<grid, block>>>(out);
  // ruleid: cuda-launch
  kernel<<<grid, block, shared>>>(out);
  // ruleid: cuda-launch
  kernel<<<grid, block, shared, stream>>>(out);
  // ruleid: cuda-launch
  template_kernel<float><<<grid, block>>>(out);
  // ok: cuda-launch
  kernel(out);
}
