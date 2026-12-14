// ruleid: cuda-device-constructor
struct Vector { __host__ __device__ Vector() {} };
// ok: cuda-device-constructor
struct Plain { __host__ Plain() {} };
