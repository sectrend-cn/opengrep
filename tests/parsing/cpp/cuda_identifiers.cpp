int __device__;
void __global__();
template <class T> T __shared__(T x) { return x >> 2; }
int use(int n) {
    __global__();
    return __shared__<int>(n << 1) + __device__;
}
