__global__ void render(int pixel) {}

void caller(int pixel) {
  render<<<1, 32>>>(pixel);
}
