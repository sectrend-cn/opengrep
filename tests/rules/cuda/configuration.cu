void run(int n, cudaStream_t stream) {
    // ruleid: cuda-grid-block, cuda-dimensions-only
    compute<<<1, 64>>>(n);
    // ruleid: cuda-grid-block
    compute<<<2, 64, 0>>>(n);
    // ruleid: cuda-grid-block, cuda-explicit-zero
    compute<<<3, 64, 0, stream>>>(n);
    // ruleid: cuda-grid-block
    compute<<<4, 64, 8, stream>>>(n);
    // ok: cuda-grid-block, cuda-dimensions-only, cuda-explicit-zero
    compute(n);
}
