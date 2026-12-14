void launch(int n, int m) {
    (kernel<int>)<<<(n + 31) / 32, (8 * 4)>>>((n + m) * 32, m / (n + 1));
}
