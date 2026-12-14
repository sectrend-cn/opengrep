// ruleid: cuda-device-pointer
__device__ int *buffer;
// ok: cuda-device-pointer
int *host_buffer;

// ruleid: cuda-device-pointer-result
__device__ int *get_buffer() { return buffer; }
// ok: cuda-device-pointer-result
int *get_host_buffer() { return host_buffer; }

// ruleid: cuda-device-function-pointer
__device__ int (*transform)(int);
// ok: cuda-device-function-pointer
int (*host_transform)(int);
