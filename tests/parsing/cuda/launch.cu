template <typename... Args>
void launch(int n, cudaStream_t stream, Args... args) {
    kernel<<<1, 32>>>(args...);
    ns::reduce<float><<<{1, 2, 3}, {16, 4}, sizeof(float) * n>>>(dst, src);
    ns::copy<Pair<int, float>><<<dim3((n + 31) >> 5), dim3(32), 0, stream>>>(dst, src);
    cudaMemcpy(dst, src, n, cudaMemcpyDeviceToHost);
    cudaDeviceSynchronize();
}
