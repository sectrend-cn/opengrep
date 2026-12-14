// ruleid: cuda-restrict
__global__ void write(float *__restrict__ dst) {}
// ok: cuda-restrict
__global__ void ordinary(float *dst) {}
// ok: cuda-restrict
void host(float *__restrict__ dst) {}
// ruleid: cuda-restrict
__global__ void short_form(float *__restrict dst) {}
